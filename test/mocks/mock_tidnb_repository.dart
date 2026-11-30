import 'package:intl/intl.dart';
import 'package:tidnb/data/repositories/tidnb_repository.dart';
import 'package:tidnb/domain/models/ghost_portfolio.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/domain/models/user_baseline.dart';

/// Reusable In-Memory Mock Repository for unit, state, and widget testing.
/// Completely decouples tests from native SQLite C-libraries and disk I/O.
class MockTidnbRepository extends TidnbRepository {
  UserBaseline? mockBaseline;
  final List<UrgeItem> mockUrges = [];
  final Set<String> mockCleanDays = {};
  int processDecayCallCount = 0;

  MockTidnbRepository({this.mockBaseline});

  @override
  Future<UserBaseline?> getBaseline() async => mockBaseline;

  @override
  Future<void> saveBaseline(UserBaseline baseline) async {
    mockBaseline = baseline;
  }

  @override
  Future<List<UrgeItem>> getAllUrges() async =>
      List<UrgeItem>.from(mockUrges.reversed);

  @override
  Future<List<UrgeItem>> getActiveVaultUrges() async =>
      mockUrges.where((u) => u.status == UrgeStatus.activeVault).toList();

  @override
  Future<void> insertUrge(UrgeItem item) async {
    mockUrges.removeWhere((u) => u.id == item.id);
    mockUrges.add(item);
  }

  @override
  Future<void> resolveUrge({
    required String id,
    required UrgeStatus status,
    DateTime? resolvedAt,
  }) async {
    final idx = mockUrges.indexWhere((u) => u.id == id);
    if (idx != -1) {
      mockUrges[idx] = mockUrges[idx].copyWith(
        status: status,
        resolvedAt: resolvedAt ?? DateTime.now(),
      );
    }
  }

  @override
  Future<void> incrementCravingCount(String id) async {
    final idx = mockUrges.indexWhere((u) => u.id == id);
    if (idx != -1) {
      mockUrges[idx] = mockUrges[idx].copyWith(
        cravingsResistedCount: mockUrges[idx].cravingsResistedCount + 1,
      );
    }
  }

  @override
  Future<void> incrementIgnoredCheckin(String id) async {
    final idx = mockUrges.indexWhere((u) => u.id == id);
    if (idx != -1) {
      mockUrges[idx] = mockUrges[idx].copyWith(
        ignoredCheckins: mockUrges[idx].ignoredCheckins + 1,
      );
    }
  }

  @override
  Future<int> processBehavioralDecay({DateTime? now}) async {
    processDecayCallCount++;
    final current = now ?? DateTime.now();
    var count = 0;
    for (var i = 0; i < mockUrges.length; i++) {
      final item = mockUrges[i];
      if (item.status == UrgeStatus.activeVault &&
          item.isLockExpired(current) &&
          item.ignoredCheckins >= 2) {
        mockUrges[i] = item.copyWith(
          status: UrgeStatus.survivedWithoutAction,
          resolvedAt: current,
        );
        count++;
      }
    }
    return count;
  }

  @override
  Future<void> recordCleanDay({DateTime? date}) async {
    final target = date ?? DateTime.now();
    mockCleanDays.add(DateFormat('yyyy-MM-dd').format(target));
  }

  @override
  Future<int> getRestraintStreak({DateTime? now}) async {
    if (mockCleanDays.isEmpty) return 0;
    final today = now ?? DateTime.now();
    var cursor = DateTime(today.year, today.month, today.day);

    if (!mockCleanDays.contains(DateFormat('yyyy-MM-dd').format(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (mockCleanDays.contains(DateFormat('yyyy-MM-dd').format(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  @override
  Future<double> getSavedThisMonth({DateTime? now}) async {
    final current = now ?? DateTime.now();
    return mockUrges
        .where((item) {
          if (!item.isResisted) return false;
          final resolved = item.resolvedAt ?? item.createdAt;
          return resolved.year == current.year &&
              resolved.month == current.month;
        })
        .fold<double>(0.0, (sum, item) => sum + item.price);
  }

  @override
  Future<DateTime?> getLatestRecordedTimestamp() async {
    DateTime? latest;
    for (final urge in mockUrges) {
      if (latest == null || urge.createdAt.isAfter(latest)) {
        latest = urge.createdAt;
      }
    }
    for (final key in mockCleanDays) {
      final dt = DateTime.tryParse(key);
      if (dt != null && (latest == null || dt.isAfter(latest))) {
        latest = dt;
      }
    }
    return latest;
  }

  @override
  Future<GhostPortfolioSummary> buildMonthlyGhostPortfolio({
    required UserBaseline baseline,
    DateTime? month,
  }) async {
    final targetMonth = month ?? DateTime.now();
    final resisted = mockUrges.where((item) {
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

    return GhostPortfolioSummary(
      monthLabel: DateFormat('MMMM yyyy').format(targetMonth).toUpperCase(),
      totalUnspentPrincipal: principal,
      avoidedMonthlyEmi: avoidedEmi,
      freedomDaysEarned: freedomDays,
      projectedOneYearValue: principal * 1.12,
      projectedFiveYearValue: principal * 1.7623,
      resistedItems: resisted,
    );
  }

  @override
  Future<ImpulseInsights> buildImpulseInsights({DateTime? now}) async {
    final streak = await getRestraintStreak(now: now);
    if (mockUrges.isEmpty) {
      return ImpulseInsights(
        lateNightSharePercent: 0,
        topCategory: null,
        topCategoryAmount: 0,
        restraintStreakDays: streak,
        totalSurvivedCount: 0,
      );
    }

    final lateNightCount = mockUrges.where((i) => i.lateNightDampened).length;
    final lateNightPct = ((lateNightCount / mockUrges.length) * 100).round();
    final resisted = mockUrges.where((i) => i.isResisted).toList();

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

  @override
  Future<List<String>> getCleanDayKeys() async =>
      mockCleanDays.toList()..sort();

  @override
  Future<bool> importJsonBackup(String jsonStr) async {
    final parsed = TidnbRepository.parseJsonBackup(jsonStr);
    if (parsed == null) return false;

    if (parsed.baseline case final UserBaseline restoredBaseline) {
      mockBaseline = restoredBaseline;
    }
    if (parsed.hasUrgesKey) {
      mockUrges
        ..clear()
        ..addAll(parsed.urges);
    }
    if (parsed.hasCleanDaysKey) {
      mockCleanDays.clear();
      for (final dt in parsed.cleanDays) {
        mockCleanDays.add(DateFormat('yyyy-MM-dd').format(dt));
      }
    }
    return true;
  }
}
