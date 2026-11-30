import 'package:tidnb/domain/models/ghost_portfolio.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/domain/models/user_baseline.dart';

/// Test fixtures providing pre-configured models for unit & widget tests.
abstract class TestFixtures {
  static final DateTime fixedDate = DateTime(2026, 6, 15, 14, 0, 0);

  /// Standard balanced user baseline:
  /// Income: ₹1,10,000 | Commitments: ₹50,000 | Free leisure hours: 6 hrs/week
  /// Disposable cash flow = ₹60,000
  /// Hourly rate = ₹625/hr
  /// Daily walk-away rate = ₹5,000/day
  static UserBaseline standardBaseline({DateTime? updatedAt}) {
    return UserBaseline(
      monthlyTakeHome: 110000,
      fixedCommitments: 50000,
      freeHoursPerWeek: 6,
      updatedAt: updatedAt ?? fixedDate,
    );
  }

  /// High earner baseline: ₹3,00,000 income, ₹80,000 commitments, 15 hrs leisure.
  static UserBaseline highEarnerBaseline({DateTime? updatedAt}) {
    return UserBaseline(
      monthlyTakeHome: 300000,
      fixedCommitments: 80000,
      freeHoursPerWeek: 15,
      updatedAt: updatedAt ?? fixedDate,
    );
  }

  /// Strained cashflow baseline: ₹60,000 income, ₹50,000 commitments, 4 hrs leisure.
  /// Disposable cash flow = ₹10,000.
  static UserBaseline strainedBaseline({DateTime? updatedAt}) {
    return UserBaseline(
      monthlyTakeHome: 60000,
      fixedCommitments: 50000,
      freeHoursPerWeek: 4,
      updatedAt: updatedAt ?? fixedDate,
    );
  }

  /// Active Vault Urge Item (EMI TRAP)
  static UrgeItem emiTrapUrge({
    String id = 'urge-emi-1',
    DateTime? createdAt,
    DateTime? unlockAt,
  }) {
    final created = createdAt ?? fixedDate;
    return UrgeItem(
      id: id,
      title: 'Flagship OLED TV',
      price: 180000,
      category: UrgeCategory.gadgetsElectronics,
      usageFrequency: UsageFrequency.weekends,
      paymentMode: PaymentMode.emi,
      verdict: VerdictStamp.emiTrap,
      status: UrgeStatus.activeVault,
      createdAt: created,
      unlockAt: unlockAt ?? created.add(const Duration(days: 45)),
      estimatedCostPerUse: 4500,
      estimatedMonthlyEmi: 15000,
    );
  }

  /// Active Vault Urge Item (DUST COLLECTOR)
  static UrgeItem dustCollectorUrge({
    String id = 'urge-dust-1',
    DateTime? createdAt,
    DateTime? unlockAt,
  }) {
    final created = createdAt ?? fixedDate;
    return UrgeItem(
      id: id,
      title: 'Leica Q3 Camera',
      price: 240000,
      category: UrgeCategory.hobbyRecreational,
      usageFrequency: UsageFrequency.weekends,
      paymentMode: PaymentMode.cashUpi,
      verdict: VerdictStamp.dustCollector,
      status: UrgeStatus.activeVault,
      createdAt: created,
      unlockAt: unlockAt ?? created.add(const Duration(days: 30)),
      estimatedCostPerUse: 48000,
      estimatedMonthlyEmi: null,
    );
  }

  /// Survived / Killed Urge (Archived Trophy)
  static UrgeItem killedUrge({
    String id = 'urge-killed-1',
    DateTime? createdAt,
    DateTime? resolvedAt,
  }) {
    final created = createdAt ?? fixedDate.subtract(const Duration(days: 35));
    return UrgeItem(
      id: id,
      title: 'High-End Carbon Road Bike',
      price: 150000,
      category: UrgeCategory.vehicleUpgrade,
      usageFrequency: UsageFrequency.rarely,
      paymentMode: PaymentMode.cashUpi,
      verdict: VerdictStamp.dustCollector,
      status: UrgeStatus.killed,
      createdAt: created,
      unlockAt: created.add(const Duration(days: 30)),
      resolvedAt: resolvedAt ?? fixedDate,
      estimatedCostPerUse: 37500,
      estimatedMonthlyEmi: null,
    );
  }

  /// Sample Ghost Portfolio Summary
  static GhostPortfolioSummary sampleGhostPortfolioSummary({
    DateTime? month,
    UserBaseline? baseline,
  }) {
    final b = baseline ?? standardBaseline();
    return GhostPortfolioSummary(
      monthLabel: 'JUNE 2026',
      totalUnspentPrincipal: 150000,
      avoidedMonthlyEmi: 0,
      freedomDaysEarned: b.freedomDaysFor(150000),
      projectedOneYearValue: 150000 * 1.12,
      projectedFiveYearValue: 150000 * 1.7623,
      resistedItems: [killedUrge()],
    );
  }
}
