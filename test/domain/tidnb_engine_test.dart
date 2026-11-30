import 'package:flutter_test/flutter_test.dart';
import 'package:tidnb/domain/engine/tidnb_engine.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/domain/models/user_baseline.dart';

void main() {
  const engine = TidnbEngine();

  final baseline = UserBaseline(
    monthlyTakeHome: 110000,
    fixedCommitments: 60000,
    freeHoursPerWeek: 6,
    updatedAt: DateTime(2026, 11, 1, 12),
  );

  // Daytime reference timestamp (not in 22:00-05:00 dampener window)
  final daytime = DateTime(2026, 11, 15, 14, 0);

  group('UserBaseline derived metrics', () {
    test('calculates C_free, R_hour, and R_day accurately', () {
      expect(baseline.disposableCashFlow, 50000);
      expect(baseline.hourlyLifeEnergyRate, closeTo(110000 / 176.0, 0.01));
      expect(baseline.dailyWalkAwayRate, 5000);
      expect(baseline.freedomDaysFor(25000), 5.0);
    });
  });

  group('TidnbEngine verdict rules', () {
    test('flags EMI TRAP and locks for 45 days when EMI > 25% of C_free', () {
      final result = engine.evaluate(
        baseline: baseline,
        title: 'Flagship Phone',
        price: 180000, // 15,000/mo EMI > 25% of 50,000 (12,500)
        usageFrequency: UsageFrequency.daily,
        paymentMode: PaymentMode.emi,
        category: UrgeCategory.gadgetsElectronics,
        recentHistory: const [],
        now: daytime,
      );

      expect(result.verdict, VerdictStamp.emiTrap);
      expect(result.lockDuration, const Duration(days: 45));
      expect(result.estimatedMonthlyEmi, 15000);
    });

    test('flags DUST COLLECTOR on hobby asset with high cost-per-use', () {
      final result = engine.evaluate(
        baseline: baseline,
        title: 'Mirrorless Camera',
        price: 25000, // 5 uses/yr at 6 free hrs/wk -> 5000/use (20% > 15%)
        usageFrequency: UsageFrequency.weekends,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.hobbyRecreational,
        recentHistory: const [],
        now: daytime,
      );

      expect(result.verdict, VerdictStamp.dustCollector);
      expect(result.lockDuration, const Duration(days: 30));
      expect(result.estimatedCostPerUse, 5000);
    });

    test(
      'flags FANTASY SELF when > 80h work with 2+ prior aspirational urges',
      () {
        final prior = [
          UrgeItem(
            id: '1',
            title: 'Designer Jacket',
            price: 18000,
            usageFrequency: UsageFrequency.weekends,
            paymentMode: PaymentMode.cashUpi,
            category: UrgeCategory.fashionLifestyle,
            verdict: VerdictStamp.dustCollector,
            status: UrgeStatus.killed,
            createdAt: daytime.subtract(const Duration(days: 10)),
            unlockAt: daytime,
          ),
          UrgeItem(
            id: '2',
            title: 'Smart Glasses',
            price: 35000,
            usageFrequency: UsageFrequency.rarely,
            paymentMode: PaymentMode.cashUpi,
            category: UrgeCategory.gadgetsElectronics,
            verdict: VerdictStamp.dustCollector,
            status: UrgeStatus.killed,
            createdAt: daytime.subtract(const Duration(days: 20)),
            unlockAt: daytime,
          ),
        ];

        // 80 * R_hour = 80 * (110000/176) = 50,000. Price 60,000 > 50,000.
        final result = engine.evaluate(
          baseline: baseline,
          title: 'OLED Monitor',
          price: 60000,
          usageFrequency: UsageFrequency.weekends,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.other,
          recentHistory: prior,
          now: daytime,
        );

        expect(result.verdict, VerdictStamp.fantasySelf);
        expect(result.lockDuration, const Duration(days: 21));
      },
    );

    test('flags LEGIT NEED for affordable daily essential with 48h lock', () {
      final result = engine.evaluate(
        baseline: baseline,
        title: 'Ergonomic Keyboard',
        price: 4500, // < 15% of 50,000 (7,500)
        usageFrequency: UsageFrequency.daily,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.essentialTool,
        recentHistory: const [],
        now: daytime,
      );

      expect(result.verdict, VerdictStamp.legitNeed);
      expect(result.lockDuration, const Duration(hours: 48));
    });
  });

  group('Adaptive behavioral mechanics', () {
    test('applies +48h late-night dampener between 10 PM and 5 AM', () {
      final lateNight = DateTime(2026, 11, 15, 23, 30);
      final result = engine.evaluate(
        baseline: baseline,
        title: 'Work Mouse',
        price: 3000,
        usageFrequency: UsageFrequency.daily,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.essentialTool,
        recentHistory: const [],
        now: lateNight,
      );

      expect(result.lateNightDampened, isTrue);
      expect(result.lockDuration, const Duration(hours: 96));
    });

    test(
      'doubles cooling-off timer on 3rd item in same category within 30 days',
      () {
        final prior = List.generate(
          2,
          (i) => UrgeItem(
            id: 'p$i',
            title: 'Gadget $i',
            price: 4000,
            usageFrequency: UsageFrequency.daily,
            paymentMode: PaymentMode.cashUpi,
            category: UrgeCategory.gadgetsElectronics,
            verdict: VerdictStamp.legitNeed,
            status: UrgeStatus.killed,
            createdAt: daytime.subtract(Duration(days: i + 1)),
            unlockAt: daytime,
          ),
        );

        final result = engine.evaluate(
          baseline: baseline,
          title: 'Another Gadget',
          price: 4000,
          usageFrequency: UsageFrequency.daily,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.gadgetsElectronics,
          recentHistory: prior,
          now: daytime,
        );

        expect(result.repeatPenaltyApplied, isTrue);
        expect(result.lockDuration, const Duration(hours: 96));
      },
    );

    test('auto-archives expired vault item after 2 ignored check-ins', () {
      final item = UrgeItem(
        id: 'decay_1',
        title: 'Coffee Grinder',
        price: 15000,
        usageFrequency: UsageFrequency.weekends,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.hobbyRecreational,
        verdict: VerdictStamp.dustCollector,
        status: UrgeStatus.activeVault,
        createdAt: daytime.subtract(const Duration(days: 35)),
        unlockAt: daytime.subtract(const Duration(days: 5)),
        ignoredCheckins: 2,
      );

      expect(engine.shouldAutoArchive(item: item, now: daytime), isTrue);
    });

    test('detects clock tampering when now is earlier than last recorded timestamp', () {
      final lastRecorded = DateTime(2026, 11, 20, 15, 0);
      final normalNow = DateTime(2026, 11, 20, 15, 30);
      final tamperedPast = DateTime(2026, 11, 20, 14, 0);

      expect(
        engine.isClockTampered(
          now: normalNow,
          lastRecordedTimestamp: lastRecorded,
        ),
        isFalse,
      );
      expect(
        engine.isClockTampered(
          now: tamperedPast,
          lastRecordedTimestamp: lastRecorded,
        ),
        isTrue,
      );
    });

    test('covers zero disposable cash flow, high free hours hobby, rarely usage, and default now', () {
      final zeroCfree = UserBaseline(
        monthlyTakeHome: 50000,
        fixedCommitments: 60000,
        freeHoursPerWeek: 16,
        updatedAt: daytime,
      );

      // Zero C_free + EMI -> EMI TRAP
      final emiZero = engine.evaluate(
        baseline: zeroCfree,
        title: 'Monitor',
        price: 12000,
        usageFrequency: UsageFrequency.daily,
        paymentMode: PaymentMode.emi,
        category: UrgeCategory.essentialTool,
        recentHistory: const [],
        now: daytime,
      );
      expect(emiZero.verdict, VerdictStamp.emiTrap);

      // High freeHoursPerWeek (>10) on weekend hobby asset + low price (< 2 days) -> hits lines 219 & 159
      final highFreeBaseline = UserBaseline(
        monthlyTakeHome: 110000,
        fixedCommitments: 50000,
        freeHoursPerWeek: 16,
        updatedAt: daytime,
      );
      final hobbyEval = engine.evaluate(
        baseline: highFreeBaseline,
        title: 'Camp Lantern',
        price: 4000, // < 2 days (10,000), rarely -> non-legitNeed dustCollector
        usageFrequency: UsageFrequency.rarely,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.hobbyRecreational,
        recentHistory: const [],
        now: daytime,
      );
      expect(hobbyEval.verdict, VerdictStamp.dustCollector);
      expect(hobbyEval.estimatedCostPerUse, 1000);

      final weekendHobby = engine.evaluate(
        baseline: highFreeBaseline,
        title: 'Climbing Shoes',
        price: 12000,
        usageFrequency: UsageFrequency.weekends,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.hobbyRecreational,
        recentHistory: const [],
        now: daytime,
      );
      expect(weekendHobby.estimatedCostPerUse, closeTo(12000 / 32.0, 0.01));

      // Omit `now` to verify default DateTime.now() path
      final defaultNowEval = engine.evaluate(
        baseline: highFreeBaseline,
        title: 'Stand',
        price: 2000,
        usageFrequency: UsageFrequency.daily,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.essentialTool,
        recentHistory: const [],
      );
      expect(
        defaultNowEval.unlockAt.isAfter(
          DateTime.now().subtract(const Duration(minutes: 1)),
        ),
        isTrue,
      );

      // Hits EMI > 25% of disposable cash flow branch while total fixed + EMI <= 45% take-home
      final lowCommitBaseline = UserBaseline(
        monthlyTakeHome: 100000,
        fixedCommitments: 20000,
        freeHoursPerWeek: 10,
        updatedAt: DateTime(2026, 11, 1, 12),
      );
      final disposableBranchEmi = engine.evaluate(
        baseline: lowCommitBaseline,
        title: 'Studio Display',
        price: 264000, // EMI = 22,000 (> 25% of 80,000 = 20,000; 20,000 + 22,000 = 42,000 <= 45,000)
        usageFrequency: UsageFrequency.daily,
        paymentMode: PaymentMode.emi,
        category: UrgeCategory.gadgetsElectronics,
        recentHistory: const [],
        now: daytime,
      );
      expect(disposableBranchEmi.verdict, VerdictStamp.emiTrap);
    });

    test('handles NaN and Infinity price or baseline values gracefully', () {
      final corruptedBaseline = UserBaseline(
        monthlyTakeHome: double.infinity,
        fixedCommitments: double.nan,
        freeHoursPerWeek: double.infinity,
        updatedAt: daytime,
      );

      final result = engine.evaluate(
        baseline: corruptedBaseline,
        title: 'Corrupted Input',
        price: double.nan,
        usageFrequency: UsageFrequency.weekends,
        paymentMode: PaymentMode.emi,
        category: UrgeCategory.hobbyRecreational,
        recentHistory: const [],
        now: daytime,
      );

      expect(result.estimatedCostPerUse.isFinite, isTrue);
      expect(result.estimatedCostPerUse, 0.0);
      expect(result.workHoursCost.isFinite, isTrue);
      expect(result.workHoursCost, 0.0);
      expect(result.estimatedMonthlyEmi, 0.0);
    });
  });
}
