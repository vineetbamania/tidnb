import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/presentation/home/widgets/vault_item_card.dart';

void main() {
  group('VaultItemCard Widget Tests', () {
    final now = DateTime(2026, 11, 20, 12, 0);

    testWidgets('renders active urge details and formatted price', (
      WidgetTester tester,
    ) async {
      var killCalled = false;
      var cravingCalled = false;

      final item = UrgeItem(
        id: 'urge_1',
        title: 'Sony A7 IV Camera',
        price: 249990.0,
        usageFrequency: UsageFrequency.weekends,
        paymentMode: PaymentMode.emi,
        category: UrgeCategory.gadgetsElectronics,
        verdict: VerdictStamp.emiTrap,
        status: UrgeStatus.activeVault,
        createdAt: now.subtract(const Duration(days: 2)),
        unlockAt: now.add(const Duration(days: 28, hours: 14)),
        cravingsResistedCount: 3,
        estimatedMonthlyEmi: 20832.5,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VaultItemCard(
              item: item,
              now: now,
              onKillUrge: () => killCalled = true,
              onMarkBought: () {},
              onIncrementCraving: () => cravingCalled = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sony A7 IV Camera'), findsOneWidget);
      expect(find.text('₹2,49,990'), findsOneWidget);
      expect(find.text('28D 14H LEFT'), findsOneWidget);
      expect(find.text('⚡ RESISTED 3x +'), findsOneWidget);

      // Tap craving pulse button
      await tester.tap(find.byKey(const Key('craving_button_urge_1')));
      await tester.pumpAndSettle();
      expect(cravingCalled, isTrue);

      // Tap card to open modal sheet
      await tester.tap(find.text('Sony A7 IV Camera'));
      await tester.pumpAndSettle();

      expect(find.text('⚡ TEMPTATION RESISTED 3 TIMES'), findsOneWidget);
      expect(find.byKey(const Key('kill_urge_action_button')), findsOneWidget);
      expect(
        find.byKey(const Key('bought_anyway_action_button')),
        findsOneWidget,
      );

      // Kill the urge
      await tester.tap(find.byKey(const Key('kill_urge_action_button')));
      await tester.pumpAndSettle();
      expect(killCalled, isTrue);
    });

    testWidgets('allows BOUGHT ANYWAY only after lock has expired', (
      WidgetTester tester,
    ) async {
      var markBoughtCalled = false;

      final expiredItem = UrgeItem(
        id: 'urge_2',
        title: 'AirPods Max',
        price: 59900.0,
        usageFrequency: UsageFrequency.daily,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.gadgetsElectronics,
        verdict: VerdictStamp.legitNeed,
        status: UrgeStatus.activeVault,
        createdAt: now.subtract(const Duration(days: 3)),
        unlockAt: now.subtract(const Duration(hours: 1)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VaultItemCard(
              item: expiredItem,
              now: now,
              onKillUrge: () {},
              onMarkBought: () => markBoughtCalled = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CLEARED'), findsOneWidget);

      // Tap card
      await tester.tap(find.text('AirPods Max'));
      await tester.pumpAndSettle();

      expect(find.text('BOUGHT ANYWAY'), findsOneWidget);
      await tester.tap(find.byKey(const Key('bought_anyway_action_button')));
      await tester.pumpAndSettle();

      expect(markBoughtCalled, isTrue);
    });

    testWidgets('locks purchase action when clock is tampered', (
      WidgetTester tester,
    ) async {
      var markBoughtCalled = false;

      final expiredItem = UrgeItem(
        id: 'urge_3',
        title: 'Tampered Watch',
        price: 80000.0,
        usageFrequency: UsageFrequency.daily,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.fashionLifestyle,
        verdict: VerdictStamp.dustCollector,
        status: UrgeStatus.activeVault,
        createdAt: now.subtract(const Duration(days: 30)),
        unlockAt: now.subtract(const Duration(days: 1)),
        estimatedCostPerUse: 16000.0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VaultItemCard(
              item: expiredItem,
              now: now,
              isClockTampered: true,
              onKillUrge: () {},
              onMarkBought: () => markBoughtCalled = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('⚠️ CLOCK TAMPERED'), findsOneWidget);

      // Open sheet
      await tester.tap(find.text('Tampered Watch'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('EST. COST PER USE: ₹16,000 / OUTING'),
        findsOneWidget,
      );
      expect(find.text('⚠️ CLOCK DISCREPANCY (LOCKED)'), findsOneWidget);

      // Tap the disabled button
      await tester.tap(find.byKey(const Key('bought_anyway_action_button')));
      await tester.pumpAndSettle();

      expect(markBoughtCalled, isFalse);
    });
  });
}
