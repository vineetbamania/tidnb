import 'urge_item.dart';

/// Brokerage-style Monthly Ghost Portfolio statement (§3 Surface 2).
class GhostPortfolioSummary {
  const GhostPortfolioSummary({
    required this.monthLabel,
    required this.totalUnspentPrincipal,
    required this.avoidedMonthlyEmi,
    required this.freedomDaysEarned,
    required this.projectedOneYearValue,
    required this.projectedFiveYearValue,
    required this.resistedItems,
  });

  final String monthLabel;
  final double totalUnspentPrincipal;
  final double avoidedMonthlyEmi;
  final double freedomDaysEarned;
  final double projectedOneYearValue;
  final double projectedFiveYearValue;
  final List<UrgeItem> resistedItems;
}

/// Silent pattern analysis surfaced exclusively inside Vault & Trends (§3 Surface 2).
class ImpulseInsights {
  const ImpulseInsights({
    required this.lateNightSharePercent,
    required this.topCategory,
    required this.topCategoryAmount,
    required this.restraintStreakDays,
    required this.totalSurvivedCount,
  });

  final int lateNightSharePercent;
  final UrgeCategory? topCategory;
  final double topCategoryAmount;
  final int restraintStreakDays;
  final int totalSurvivedCount;
}
