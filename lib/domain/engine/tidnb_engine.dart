import 'dart:math' as math;

import '../models/urge_item.dart';
import '../models/user_baseline.dart';

/// Output of evaluating a candidate urge with the deterministic engine.
class EngineEvaluation {
  const EngineEvaluation({
    required this.verdict,
    required this.lockDuration,
    required this.unlockAt,
    required this.estimatedCostPerUse,
    required this.estimatedMonthlyEmi,
    required this.lateNightDampened,
    required this.repeatPenaltyApplied,
    required this.workHoursCost,
    required this.rationale,
  });

  final VerdictStamp verdict;
  final Duration lockDuration;
  final DateTime unlockAt;
  final double estimatedCostPerUse;
  final double? estimatedMonthlyEmi;
  final bool lateNightDampened;
  final bool repeatPenaltyApplied;
  final double workHoursCost;
  final String rationale;
}

/// "95% Hidden Brains" — 100% offline, deterministic categorization & adaptive
/// cooling-off engine (§5). Zero LLM calls, zero server latency.
class TidnbEngine {
  const TidnbEngine();

  /// Evaluates an urge against the user's 3-Number Baseline and recent urge history.
  EngineEvaluation evaluate({
    required UserBaseline baseline,
    required String title,
    required double price,
    required UsageFrequency usageFrequency,
    required PaymentMode paymentMode,
    required UrgeCategory category,
    required List<UrgeItem> recentHistory,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final safePrice = price.isFinite ? math.max(0.0, price) : 0.0;
    final safeFreeHours = baseline.freeHoursPerWeek.isFinite
        ? math.max(0.0, baseline.freeHoursPerWeek)
        : 0.0;
    final safeTakeHome = baseline.monthlyTakeHome.isFinite
        ? math.max(0.0, baseline.monthlyTakeHome)
        : 0.0;
    final safeFixedCommitments = baseline.fixedCommitments.isFinite
        ? math.max(0.0, baseline.fixedCommitments)
        : 0.0;

    // 1. Estimated 12-month EMI (0% or baseline principal / 12)
    final double? monthlyEmi = paymentMode == PaymentMode.emi
        ? safePrice / 12.0
        : null;

    // 2. Realistic annual uses calibrated by free leisure hours & usage frequency
    final annualUses = _estimateAnnualUses(
      usageFrequency: usageFrequency,
      freeHoursPerWeek: safeFreeHours,
      isHobbyAsset: category.isHobbyAsset,
    );
    final costPerUse = annualUses > 0 ? safePrice / annualUses : safePrice;

    // 3. Work hours cost (Price / R_hour)
    final workHours = baseline.hourlyLifeEnergyRate > 0
        ? safePrice / baseline.hourlyLifeEnergyRate
        : 0.0;

    // History lookbacks
    final sixtyDaysAgo = timestamp.subtract(const Duration(days: 60));
    final thirtyDaysAgo = timestamp.subtract(const Duration(days: 30));

    final recentAspirationalCount = recentHistory.where((item) {
      return !item.createdAt.isBefore(sixtyDaysAgo) &&
          item.usageFrequency != UsageFrequency.daily;
    }).length;

    final sameCategoryLast30Days = recentHistory.where((item) {
      return !item.createdAt.isBefore(thirtyDaysAgo) &&
          item.category == category;
    }).length;

    // 4. Smart Categorization Rules (§5.C)
    late VerdictStamp verdict;
    late Duration baseLock;
    late String rationale;

    final isEmiTrap =
        monthlyEmi != null &&
        safeTakeHome > 0 &&
        ((safeFixedCommitments + monthlyEmi) > 0.45 * safeTakeHome ||
            (baseline.disposableCashFlow <= 0 ||
                monthlyEmi > 0.25 * baseline.disposableCashFlow));

    final isDustCollector =
        category.isHobbyAsset && safePrice > 0 && costPerUse > 0.15 * safePrice;

    final isFantasySelf =
        baseline.hourlyLifeEnergyRate > 0 &&
        safePrice > 80.0 * baseline.hourlyLifeEnergyRate &&
        (usageFrequency == UsageFrequency.rarely ||
            usageFrequency == UsageFrequency.weekends) &&
        recentAspirationalCount >= 2;

    final isLegitNeed =
        usageFrequency == UsageFrequency.daily &&
        !isEmiTrap &&
        (category == UrgeCategory.essentialTool ||
            (baseline.disposableCashFlow > 0 &&
                safePrice < 0.15 * baseline.disposableCashFlow));

    if (isEmiTrap) {
      verdict = VerdictStamp.emiTrap;
      baseLock = const Duration(days: 45);
      rationale =
          '12-month EMI pushes obligations beyond safe cash-flow limits.';
    } else if (isDustCollector) {
      verdict = VerdictStamp.dustCollector;
      baseLock = const Duration(days: 30);
      rationale =
          'Estimated ~${annualUses.round()} uses/yr puts cost-per-use above 15% of price.';
    } else if (isFantasySelf) {
      verdict = VerdictStamp.fantasySelf;
      baseLock = const Duration(days: 21);
      rationale =
          'Costs ${workHours.round()} work hours with low realistic frequency and repeat urges.';
    } else if (isLegitNeed) {
      verdict = VerdictStamp.legitNeed;
      baseLock = const Duration(hours: 48);
      rationale =
          'Daily utility within disposable cash flow; 48h sanity check.';
    } else {
      // Fallback classification using dynamic income scaling & usage signals
      if (usageFrequency == UsageFrequency.rarely) {
        verdict = VerdictStamp.dustCollector;
        baseLock = const Duration(days: 14);
        rationale = 'Low expected usage suggests waiting before committing.';
      } else if (baseline.hourlyLifeEnergyRate > 0 &&
          safePrice > 80.0 * baseline.hourlyLifeEnergyRate) {
        verdict = VerdictStamp.fantasySelf;
        baseLock = const Duration(days: 21);
        rationale = 'Exceeds 80 hours of your net life-energy.';
      } else {
        verdict = VerdictStamp.legitNeed;
        baseLock = const Duration(hours: 72);
        rationale = 'Cooling-off check before purchase.';
      }
    }

    // 5. Adaptive Behavioral Mechanics (§5.D)
    // Dynamic Cooling-Off Scaling based on Daily Walk-Away Rate (R_day)
    if (verdict != VerdictStamp.legitNeed && baseline.dailyWalkAwayRate > 0) {
      final daysOfIncome = safePrice / baseline.dailyWalkAwayRate;
      if (daysOfIncome > 22.0) {
        baseLock = _maxDuration(baseLock, const Duration(days: 45));
      } else if (daysOfIncome >= 5.5) {
        baseLock = _maxDuration(baseLock, const Duration(days: 14));
      } else if (daysOfIncome < 2.0) {
        baseLock = _maxDuration(baseLock, const Duration(hours: 72));
      }
    }

    // Repeat Category Penalty: 3+ items in same category within 30 days doubles timer
    final repeatPenaltyApplied = sameCategoryLast30Days >= 2;
    if (repeatPenaltyApplied) {
      baseLock = Duration(hours: baseLock.inHours * 2);
    }

    // Late-Night Dampener: 10:00 PM (22) to 5:00 AM (05) adds +48 hours silently
    final lateNightDampened = timestamp.hour >= 22 || timestamp.hour < 5;
    if (lateNightDampened) {
      baseLock += const Duration(hours: 48);
    }

    return EngineEvaluation(
      verdict: verdict,
      lockDuration: baseLock,
      unlockAt: timestamp.add(baseLock),
      estimatedCostPerUse: costPerUse,
      estimatedMonthlyEmi: monthlyEmi,
      lateNightDampened: lateNightDampened,
      repeatPenaltyApplied: repeatPenaltyApplied,
      workHoursCost: workHours,
      rationale: rationale,
    );
  }

  /// Checks whether an expired vault item should auto-archive under
  /// Behavioral Decay (§5.D): past lock period + 2 ignored check-ins.
  bool shouldAutoArchive({required UrgeItem item, required DateTime now}) {
    if (item.status != UrgeStatus.activeVault) return false;
    return item.isLockExpired(now) && item.ignoredCheckins >= 2;
  }

  /// Monotonicity check against clock tampering (§10):
  /// Returns true if [now] is earlier than [lastRecordedTimestamp] beyond a grace period.
  bool isClockTampered({
    required DateTime now,
    required DateTime lastRecordedTimestamp,
    Duration gracePeriod = const Duration(minutes: 5),
  }) {
    return now.isBefore(lastRecordedTimestamp.subtract(gracePeriod));
  }

  double _estimateAnnualUses({
    required UsageFrequency usageFrequency,
    required double freeHoursPerWeek,
    required bool isHobbyAsset,
  }) {
    switch (usageFrequency) {
      case UsageFrequency.daily:
        return 300.0;
      case UsageFrequency.weekends:
        if (!isHobbyAsset) return 40.0;
        // Hobby gear on weekends depends on realistic free hours per week.
        // <= 6 hrs/week realistically yields ~5 outings/yr -> >15% price per use.
        if (freeHoursPerWeek <= 6.0) return 5.0;
        if (freeHoursPerWeek <= 10.0) return 12.0;
        return math.min(48.0, freeHoursPerWeek * 2.0);
      case UsageFrequency.rarely:
        return 4.0;
    }
  }

  Duration _maxDuration(Duration a, Duration b) => a >= b ? a : b;
}
