import 'dart:convert';
import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/engine/tidnb_engine.dart';
import '../../domain/models/ghost_portfolio.dart';
import '../../domain/models/urge_item.dart';
import '../../domain/models/user_baseline.dart';
import '../database/tidnb_database.dart';

/// Local-first persistence and analytics repository for TIDNB.
class TidnbRepository {
  TidnbRepository({TidnbDatabase? database, TidnbEngine? engine})
    : _database = database ?? TidnbDatabase(),
      _engine = engine ?? const TidnbEngine();

  final TidnbDatabase _database;
  final TidnbEngine _engine;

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
      'version': '1.0.0',
      'schema_version': 2,
      'exported_at': DateTime.now().toIso8601String(),
      'app': 'TIDNB',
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
      final safeTitle = '"${u.title.replaceAll('"', '""')}"';
      final safeCreated = u.createdAt.toIso8601String();
      final safeUnlock = u.unlockAt.toIso8601String();
      final safeResolved = u.resolvedAt?.toIso8601String() ?? '';
      buffer.writeln(
        '${u.id},$safeTitle,${u.price},${u.category.label},${u.paymentMode.label},${u.usageFrequency.label},${u.verdict.stampLabel},${u.status.dbValue},${u.cravingsResistedCount},$safeCreated,$safeUnlock,$safeResolved',
      );
    }

    return buffer.toString();
  }

  /// Restores vault state from an offline JSON backup dump.
  Future<bool> importJsonBackup(String jsonStr) async {
    try {
      final dynamic decoded = jsonDecode(jsonStr);
      if (decoded is! Map<String, dynamic>) return false;

      // 1. Restore Baseline if present
      final baselineData = decoded['baseline'];
      if (baselineData is Map<String, dynamic>) {
        final b = UserBaseline.fromMap(baselineData);
        await saveBaseline(b);
      }

      // 2. Restore Urges
      final urgesData = decoded['urges'];
      if (urgesData is List) {
        for (final item in urgesData) {
          if (item is Map<String, dynamic>) {
            final urge = UrgeItem.fromMap(item);
            await insertUrge(urge);
          }
        }
      }

      // 3. Restore Clean Days
      final cleanDays = decoded['clean_days'];
      if (cleanDays is List) {
        for (final day in cleanDays) {
          if (day is String) {
            final dt = DateTime.tryParse(day);
            if (dt != null) {
              await recordCleanDay(date: dt);
            }
          }
        }
      }

      return true;
    } catch (_) {
      return false;
    }
  }
}
