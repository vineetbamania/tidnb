import 'package:flutter_test/flutter_test.dart';
import 'package:tidnb/core/utils/currency_formatter.dart';
import 'package:tidnb/domain/models/user_baseline.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('UserBaseline Model & Financial Math', () {
    test(
      'computes disposable cash flow, hourly rate, and daily rate accurately',
      () {
        final baseline = TestFixtures.standardBaseline();

        // Income = 110,000, Commitments = 50,000
        expect(baseline.disposableCashFlow, 60000.0);

        // Hourly life-energy rate = 110,000 / 176 = 625.0
        expect(baseline.hourlyLifeEnergyRate, 625.0);

        // Daily walk-away rate = 110,000 / 22 = 5,000.0
        expect(baseline.dailyWalkAwayRate, 5000.0);

        // Freedom days for ₹50,000 saved = 50,000 / 5,000 = 10.0 days
        expect(baseline.freedomDaysFor(50000), 10.0);
      },
    );

    test('handles zero income and zero saved safely without division-by-zero crashes', () {
      final zeroBaseline = UserBaseline(
        monthlyTakeHome: 0,
        fixedCommitments: 20000,
        freeHoursPerWeek: 0,
        updatedAt: DateTime(2026, 1, 1),
      );

      expect(zeroBaseline.disposableCashFlow, 0.0);
      expect(zeroBaseline.hourlyLifeEnergyRate, 0.0);
      expect(zeroBaseline.dailyWalkAwayRate, 0.0);
      expect(zeroBaseline.freedomDaysFor(50000), 0.0);
      expect(zeroBaseline.freedomDaysFor(0), 0.0);
    });

    test('handles NaN and Infinity fields safely without propagating non-finite values', () {
      final brokenBaseline = UserBaseline(
        monthlyTakeHome: double.nan,
        fixedCommitments: double.infinity,
        freeHoursPerWeek: double.nan,
        updatedAt: DateTime(2026, 1, 1),
      );

      expect(brokenBaseline.disposableCashFlow, 0.0);
      expect(brokenBaseline.hourlyLifeEnergyRate, 0.0);
      expect(brokenBaseline.dailyWalkAwayRate, 0.0);
      expect(brokenBaseline.freedomDaysFor(50000), 0.0);

      final validBaseline = TestFixtures.standardBaseline();
      expect(validBaseline.freedomDaysFor(double.nan), 0.0);
      expect(validBaseline.freedomDaysFor(double.infinity), 0.0);
    });

    test('serializes toMap and deserializes fromMap correctly', () {
      final baseline = TestFixtures.standardBaseline();
      final map = baseline.toMap();

      expect(map['id'], 1);
      expect(map['monthly_take_home'], 110000.0);
      expect(map['fixed_commitments'], 50000.0);
      expect(map['free_hours_per_week'], 6.0);
      expect(map['updated_at'], isA<String>());

      final restored = UserBaseline.fromMap(map);
      expect(restored.monthlyTakeHome, baseline.monthlyTakeHome);
      expect(restored.fixedCommitments, baseline.fixedCommitments);
      expect(restored.freeHoursPerWeek, baseline.freeHoursPerWeek);
      expect(restored.updatedAt, baseline.updatedAt);
    });

    test(
      'CurrencyFormatter handles non-finite values and compact scales safely',
      () {
        expect(CurrencyFormatter.formatExact(double.nan), '₹0');
        expect(CurrencyFormatter.formatExact(double.infinity), '₹0');
        expect(CurrencyFormatter.formatCompact(double.nan), '₹0');
        expect(CurrencyFormatter.formatCompact(double.infinity), '₹0');
        expect(CurrencyFormatter.formatCompact(double.negativeInfinity), '₹0');
        expect(CurrencyFormatter.formatCompact(15000000), '₹1.5Cr');
        expect(CurrencyFormatter.formatCompact(20000000), '₹2Cr');
        expect(CurrencyFormatter.formatCompact(250000), '₹2.5L');
        expect(CurrencyFormatter.formatCompact(5500), '₹5,500');
        expect(CurrencyFormatter.formatCompact(-5500), '-₹5,500');
      },
    );
  });
}
