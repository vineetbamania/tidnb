import 'dart:convert';
import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_metadata.dart';
import '../../domain/engine/tidnb_engine.dart';
import '../../domain/models/ghost_portfolio.dart';
import '../../domain/models/urge_item.dart';
import '../../domain/models/user_baseline.dart';
import '../database/tidnb_database.dart';

class ParsedVaultBackup {
  const ParsedVaultBackup({
    this.baseline,
    required this.hasUrgesKey,
    required this.urges,
    required this.hasCleanDaysKey,
    required this.cleanDays,
  });

  final UserBaseline? baseline;
  final bool hasUrgesKey;
  final List<UrgeItem> urges;
  final bool hasCleanDaysKey;
  final List<DateTime> cleanDays;
}

/// Local-first persistence and analytics repository for TIDNB.
class TidnbRepository {
  TidnbRepository({TidnbDatabase? database, TidnbEngine? engine})
    : _database = database ?? TidnbDatabase(),
      _engine = engine ?? const TidnbEngine();

  final TidnbDatabase _database;
  final TidnbEngine _engine;

  static final RegExp _csvFormulaTrigger = RegExp(r'^[\s]*[=+\-@\t\r]');

  /// Neutralizes spreadsheet formula injection (CWE-1236) and wraps the cell
  /// in RFC 4180 double quotes with doubled internal quotes.
  static String sanitizeCsvCell(String raw) {
    final safe = _csvFormulaTrigger.hasMatch(raw) ? "'$raw" : raw;
    return '"${safe.replaceAll('"', '""')}"';
  }

  Future<UserBaseline?> getBaseline() async {
    final db = await _database.database;
    final rows = await db.query('baseline', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    return UserBaseline.fromMap(rows.first);
  }

  Future<void> saveBaseline(UserBaseline baseline) async {
    final db = await _database.database;
    await db.insert(
      'baseline',
      baseline.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<UrgeItem>> getAllUrges() async {
    final db = await _database.database;
    final rows = await db.query('urges', orderBy: 'created_at DESC');
    return rows.map(UrgeItem.fromMap).toList();
  }

  Future<List<UrgeItem>> getActiveVaultUrges() async {
    final db = await _database.database;
    final rows = await db.query(
      'urges',
      where: 'status = ?',
      whereArgs: [UrgeStatus.activeVault.dbValue],
      orderBy: 'unlock_at ASC',
    );
    return rows.map(UrgeItem.fromMap).toList();
  }

  Future<void> insertUrge(UrgeItem item) async {
    final db = await _database.database;
    await db.insert(
      'urges',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> resolveUrge({
    required String id,
    required UrgeStatus status,
    DateTime? resolvedAt,
  }) async {
    final db = await _database.database;
    await db.update(
      'urges',
      {
        'status': status.dbValue,
        'resolved_at': (resolvedAt ?? DateTime.now()).toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> incrementCravingCount(String id) async {
    final db = await _database.database;
    await db.rawUpdate(
      'UPDATE urges SET cravings_resisted_count = cravings_resisted_count + 1 WHERE id = ?',
      [id],
    );
  }

  Future<void> incrementIgnoredCheckin(String id) async {
    final db = await _database.database;
    await db.rawUpdate(
      'UPDATE urges SET ignored_checkins = ignored_checkins + 1 WHERE id = ?',
      [id],
    );
  }

  /// Behavioral Decay & Auto-Archive (§5.D):
  /// Expired vault items with 2+ ignored check-ins move automatically to
  /// "Survived Without Action".
  Future<int> processBehavioralDecay({DateTime? now}) async {
    final current = now ?? DateTime.now();
    final active = await getActiveVaultUrges();
    var archivedCount = 0;

    for (final item in active) {
      if (_engine.shouldAutoArchive(item: item, now: current)) {
        await resolveUrge(
          id: item.id,
          status: UrgeStatus.survivedWithoutAction,
          resolvedAt: current,
        );
        archivedCount++;
      }
    }
    return archivedCount;
  }

  Future<void> recordCleanDay({DateTime? date}) async {
    final target = date ?? DateTime.now();
    final key = _dateKey(target);
    final db = await _database.database;
    await db.insert('daily_checkins', {
      'date_key': key,
      'outcome': 'clean_day',
      'created_at': target.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> getRestraintStreak({DateTime? now}) async {
    final db = await _database.database;
    final rows = await db.query('daily_checkins', orderBy: 'date_key DESC');
    if (rows.isEmpty) return 0;

    final recordedKeys = rows.map((r) => r['date_key'] as String).toSet();
    final today = now ?? DateTime.now();
    var cursor = DateTime(today.year, today.month, today.day);

    // If user hasn't checked in today yet, streak can still continue from yesterday.
    if (!recordedKeys.contains(_dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (recordedKeys.contains(_dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Returns the latest timestamp recorded in the local database across urges and clean days
  /// for clock monotonicity checks (§10).
  Future<DateTime?> getLatestRecordedTimestamp() async {
    final db = await _database.database;
    final urgeRows = await db.query(
      'urges',
      columns: ['created_at'],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    final checkinRows = await db.query(
      'daily_checkins',
      columns: ['date_key'],
      orderBy: 'date_key DESC',
      limit: 1,
    );

    DateTime? latest;
    if (urgeRows.isNotEmpty) {
      final dt = DateTime.tryParse(urgeRows.first['created_at'] as String);
      if (dt != null) latest = dt;
    }
    if (checkinRows.isNotEmpty) {
      final dt = DateTime.tryParse(checkinRows.first['date_key'] as String);
      if (dt != null && (latest == null || dt.isAfter(latest))) {
        latest = dt;
      }
    }
    return latest;
  }

  /// Aggregates total resisted savings for the given month.
  Future<double> getSavedThisMonth({DateTime? now}) async {
    final current = now ?? DateTime.now();
    final all = await getAllUrges();
    return all
        .where((item) {
          if (!item.isResisted) return false;
          final resolved = item.resolvedAt ?? item.createdAt;
          return resolved.year == current.year &&
              resolved.month == current.month;
        })
        .fold<double>(0.0, (sum, item) => sum + item.price);
  }

  /// Builds the brokerage-style Monthly Ghost Portfolio (§3 Surface 2).
  Future<GhostPortfolioSummary> buildMonthlyGhostPortfolio({
    required UserBaseline baseline,
    DateTime? month,
  }) async {
    final targetMonth = month ?? DateTime.now();
    final all = await getAllUrges();
    final resisted = all.where((item) {
      if (!item.isResisted) return false;
      final resolved = item.resolvedAt ?? item.createdAt;
      return resolved.year == targetMonth.year &&
          resolved.month == targetMonth.month;
    }).toList();

    final principal = resisted.fold<double>(0.0, (s, item) => s + item.price);
    final avoidedEmi = resisted.fold<double>(
      0.0,
      (s, item) => s + (item.estimatedMonthlyEmi ?? 0.0),
    );
    final freedomDays = baseline.freedomDaysFor(principal);

    // Alternate-reality investment compounding at 12% p.a. (index / flexi-cap benchmark)
    final oneYear = principal * 1.12;
    final fiveYear = principal * math.pow(1.12, 5);

    return GhostPortfolioSummary(
      monthLabel: DateFormat('MMMM yyyy').format(targetMonth).toUpperCase(),
      totalUnspentPrincipal: principal,
      avoidedMonthlyEmi: avoidedEmi,
      freedomDaysEarned: freedomDays,
      projectedOneYearValue: oneYear,
      projectedFiveYearValue: fiveYear,
      resistedItems: resisted,
    );
  }

  /// Silent pattern analysis surfaced only inside Vault & Trends (§3 Surface 2).
  Future<ImpulseInsights> buildImpulseInsights({DateTime? now}) async {
    final all = await getAllUrges();
    final streak = await getRestraintStreak(now: now);

    if (all.isEmpty) {
      return ImpulseInsights(
        lateNightSharePercent: 0,
        topCategory: null,
        topCategoryAmount: 0,
        restraintStreakDays: streak,
        totalSurvivedCount: 0,
      );
    }

    final lateNightCount = all.where((i) => i.lateNightDampened).length;
    final lateNightPct = ((lateNightCount / all.length) * 100).round();

    final resisted = all.where((i) => i.isResisted).toList();
    final categoryTotals = <UrgeCategory, double>{};
    for (final item in resisted) {
      categoryTotals[item.category] =
          (categoryTotals[item.category] ?? 0.0) + item.price;
    }

    UrgeCategory? topCategory;
    var topAmount = 0.0;
    categoryTotals.forEach((cat, total) {
      if (total > topAmount) {
        topAmount = total;
        topCategory = cat;
      }
    });

    return ImpulseInsights(
      lateNightSharePercent: lateNightPct,
      topCategory: topCategory,
      topCategoryAmount: topAmount,
      restraintStreakDays: streak,
      totalSurvivedCount: resisted.length,
    );
  }

  String _dateKey(DateTime dt) => DateFormat('yyyy-MM-dd').format(dt);

  Future<List<String>> getCleanDayKeys() async {
    final db = await _database.database;
    final rows = await db.query('daily_checkins', orderBy: 'date_key ASC');
    return rows.map((r) => r['date_key'] as String).toList();
  }

  /// Exports complete unencrypted JSON dump of the user's offline vault.
  Future<String> exportJsonBackup() async {
    final baseline = await getBaseline();
    final urges = await getAllUrges();
    final cleanDays = await getCleanDayKeys();

    final data = <String, Object?>{
      'version': AppMetadata.version,
      'schema_version': AppMetadata.schemaVersion,
      'exported_at': DateTime.now().toIso8601String(),
      'app': AppMetadata.appName,
      'baseline': baseline?.toMap(),
      'urges': urges.map((u) => u.toMap()).toList(),
      'clean_days': cleanDays,
    };

    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Exports all decision records as a spreadsheet-ready RFC 4180 CSV ledger.
  Future<String> exportCsvLedger() async {
    final urges = await getAllUrges();
    final buffer = StringBuffer();
    buffer.writeln(
      'ID,Title,Price,Category,Payment Mode,Frequency,Verdict,Status,Cravings Resisted,Created At,Unlock At,Resolved At',
    );

    for (final u in urges) {
      final safeId = sanitizeCsvCell(u.id);
      final safeTitle = sanitizeCsvCell(u.title);
      final safePrice = u.price.isFinite ? u.price : 0.0;
      final safeCategory = sanitizeCsvCell(u.category.label);
      final safePayment = sanitizeCsvCell(u.paymentMode.label);
      final safeFrequency = sanitizeCsvCell(u.usageFrequency.label);
      final safeVerdict = sanitizeCsvCell(u.verdict.stampLabel);
      final safeStatus = sanitizeCsvCell(u.status.dbValue);
      final safeCreated = sanitizeCsvCell(u.createdAt.toIso8601String());
      final safeUnlock = sanitizeCsvCell(u.unlockAt.toIso8601String());
      final safeResolved = sanitizeCsvCell(
        u.resolvedAt?.toIso8601String() ?? '',
      );
      buffer.writeln(
        '$safeId,$safeTitle,$safePrice,$safeCategory,$safePayment,$safeFrequency,$safeVerdict,$safeStatus,${u.cravingsResistedCount},$safeCreated,$safeUnlock,$safeResolved',
      );
    }

    return buffer.toString();
  }

  /// Parses and validates an offline JSON backup without mutating storage.
  static ParsedVaultBackup? parseJsonBackup(String jsonStr) {
    try {
      final dynamic decoded = jsonDecode(jsonStr);
      if (decoded is! Map<String, dynamic>) return null;

      if (decoded.containsKey('schema_version') &&
          decoded['schema_version'] != null) {
        final schemaVersion = decoded['schema_version'];
        if (schemaVersion is! int ||
            schemaVersion < 1 ||
            schemaVersion > AppMetadata.schemaVersion) {
          return null;
        }
      }

      final hasKnownKey =
          decoded.containsKey('baseline') ||
          decoded.containsKey('urges') ||
          decoded.containsKey('clean_days');
      if (!hasKnownKey) return null;

      UserBaseline? parsedBaseline;
      if (decoded.containsKey('baseline') && decoded['baseline'] != null) {
        final rawBaseline = decoded['baseline'];
        if (rawBaseline is! Map<String, dynamic>) return null;
        final candidate = UserBaseline.fromMap(rawBaseline);
        if (!candidate.monthlyTakeHome.isFinite ||
            !candidate.fixedCommitments.isFinite ||
            !candidate.freeHoursPerWeek.isFinite ||
            candidate.monthlyTakeHome <= 0 ||
            candidate.fixedCommitments < 0 ||
            candidate.freeHoursPerWeek < 0 ||
            candidate.freeHoursPerWeek > 168) {
          return null;
        }
        parsedBaseline = candidate;
      }

      final parsedUrges = <UrgeItem>[];
      final seenIds = <String>{};
      if (decoded.containsKey('urges') && decoded['urges'] != null) {
        final urgesData = decoded['urges'];
        if (urgesData is! List) return null;
        for (final item in urgesData) {
          if (item is! Map<String, dynamic>) return null;
          final urge = UrgeItem.fromMap(item);
          final resolvedAt = urge.resolvedAt;
          final costPerUse = urge.estimatedCostPerUse;
          final monthlyEmi = urge.estimatedMonthlyEmi;
          if (urge.id.trim().isEmpty ||
              !seenIds.add(urge.id) ||
              urge.title.trim().isEmpty ||
              !urge.price.isFinite ||
              urge.price <= 0 ||
              urge.unlockAt.isBefore(urge.createdAt) ||
              (resolvedAt != null && resolvedAt.isBefore(urge.createdAt)) ||
              (costPerUse != null &&
                  (!costPerUse.isFinite || costPerUse < 0)) ||
              (monthlyEmi != null &&
                  (!monthlyEmi.isFinite || monthlyEmi < 0)) ||
              urge.cravingsResistedCount < 0 ||
              urge.ignoredCheckins < 0) {
            return null;
          }
          parsedUrges.add(urge);
        }
      }

      final parsedCleanDays = <DateTime>[];
      if (decoded.containsKey('clean_days') && decoded['clean_days'] != null) {
        final cleanDays = decoded['clean_days'];
        if (cleanDays is! List) return null;
        for (final day in cleanDays) {
          if (day is! String) return null;
          final dt = DateTime.tryParse(day);
          if (dt == null) return null;
          parsedCleanDays.add(dt);
        }
      }

      return ParsedVaultBackup(
        baseline: parsedBaseline,
        hasUrgesKey: decoded.containsKey('urges'),
        urges: parsedUrges,
        hasCleanDaysKey: decoded.containsKey('clean_days'),
        cleanDays: parsedCleanDays,
      );
    } catch (_) {
      return null;
    }
  }

  /// Restores vault state atomically from an offline JSON backup dump.
  Future<bool> importJsonBackup(String jsonStr) async {
    final parsed = parseJsonBackup(jsonStr);
    if (parsed == null) return false;
    try {
      final db = await _database.database;
      await db.transaction((txn) async {
        if (parsed.baseline case final UserBaseline restoredBaseline) {
          await txn.insert(
            'baseline',
            restoredBaseline.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        if (parsed.hasUrgesKey) {
          await txn.delete('urges');
          for (final urge in parsed.urges) {
            await txn.insert(
              'urges',
              urge.toMap(),
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }

        if (parsed.hasCleanDaysKey) {
          await txn.delete('daily_checkins');
          for (final dt in parsed.cleanDays) {
            await txn.insert('daily_checkins', {
              'date_key': _dateKey(dt),
              'outcome': 'clean_day',
              'created_at': dt.toIso8601String(),
            }, conflictAlgorithm: ConflictAlgorithm.replace);
          }
        }
      });

      return true;
    } catch (_) {
      return false;
    }
  }
}
