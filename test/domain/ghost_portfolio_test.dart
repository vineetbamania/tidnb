import 'package:flutter_test/flutter_test.dart';
import 'package:tidnb/domain/models/ghost_portfolio.dart';
import 'package:tidnb/domain/models/urge_item.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('GhostPortfolio Models', () {
    test('GhostPortfolioSummary retains properties accurately', () {
      final item = TestFixtures.killedUrge();
      final summary = GhostPortfolioSummary(
        monthLabel: 'JUNE 2026',
        totalUnspentPrincipal: 150000,
        avoidedMonthlyEmi: 12500,
        freedomDaysEarned: 30.0,
        projectedOneYearValue: 168000,
        projectedFiveYearValue: 264351,
        resistedItems: [item],
      );

      expect(summary.monthLabel, 'JUNE 2026');
      expect(summary.totalUnspentPrincipal, 150000.0);
      expect(summary.avoidedMonthlyEmi, 12500.0);
      expect(summary.freedomDaysEarned, 30.0);
      expect(summary.projectedOneYearValue, 168000.0);
      expect(summary.projectedFiveYearValue, 264351.0);
      expect(summary.resistedItems, isNotEmpty);
    });

    test('ImpulseInsights computes and stores metrics cleanly', () {
      const insights = ImpulseInsights(
        lateNightSharePercent: 65,
        topCategory: UrgeCategory.gadgetsElectronics,
        topCategoryAmount: 180000,
        restraintStreakDays: 14,
        totalSurvivedCount: 7,
      );

      expect(insights.lateNightSharePercent, 65);
      expect(insights.topCategory, UrgeCategory.gadgetsElectronics);
      expect(insights.topCategoryAmount, 180000.0);
      expect(insights.restraintStreakDays, 14);
      expect(insights.totalSurvivedCount, 7);
    });
  });
}
