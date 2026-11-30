import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidnb/app/app.dart';
import 'package:tidnb/core/services/home_widget_service.dart';
import 'package:tidnb/core/services/notification_schedule_service.dart';
import 'package:tidnb/core/services/pro_licensing_service.dart';
import 'package:tidnb/state/tidnb_controller.dart';

import 'mocks/mock_tidnb_repository.dart';

void main() {
  testWidgets('Onboarding -> Home -> Log Urge -> Vault & Trends flow', (
    WidgetTester tester,
  ) async {
    final controller = TidnbController(
      repository: MockTidnbRepository(),
      licensingService: MockProLicensingService(),
      notificationService: MockNotificationScheduleService(),
      widgetService: const MockHomeWidgetService(),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(TidnbApp(controller: controller));
    await tester.pumpAndSettle();

    // 1. Onboarding: 3-Number Baseline
    expect(find.text('QUIET SURFACE.\nHEAVY ENGINE.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('onboarding_income_field')),
      '110000',
    );
    await tester.enterText(
      find.byKey(const Key('onboarding_commitments_field')),
      '50000',
    );
    await tester.enterText(
      find.byKey(const Key('onboarding_hours_field')),
      '6',
    );
    await tester.tap(find.byKey(const Key('onboarding_submit_button')));
    await tester.pumpAndSettle();

    // 2. Surface 1: Home Screen (3 core elements)
    expect(find.text('TOTAL SAVED THIS MONTH'), findsOneWidget);
    expect(find.byKey(const Key('log_urge_button')), findsOneWidget);

    // Toggle Hero Metric to Freedom Days
    await tester.tap(find.byKey(const Key('hero_metric_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('FREEDOM DAYS EARNED'), findsOneWidget);

    // 3. Surface 3: 15-Second Logging Modal
    await tester.tap(find.byKey(const Key('log_urge_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('urge_title_field')),
      'Leica Q3 Camera',
    );
    await tester.enterText(find.byKey(const Key('urge_price_field')), '240000');
    await tester.tap(find.byKey(const Key('payment_emi')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('submit_urge_button')));
    await tester.pumpAndSettle();

    // Instant Verdict Stamp (appears in modal and on underlying active vault card)
    expect(find.text('EMI TRAP'), findsWidgets);
    await tester.tap(find.byKey(const Key('verdict_done_button')));
    await tester.pumpAndSettle();

    // Active Vault shows item
    expect(find.text('Leica Q3 Camera'), findsOneWidget);
    expect(find.text('ACTIVE COOLING-OFF VAULTS (1)'), findsOneWidget);

    // Test Craving Resistance Counter button
    expect(find.text('⚡ RESISTED 0x +'), findsOneWidget);
    await tester.tap(find.text('⚡ RESISTED 0x +'));
    await tester.pumpAndSettle();
    expect(find.text('⚡ RESISTED 1x +'), findsOneWidget);

    // 4. Surface 2: Vault & Trends Drawer
    await tester.tap(find.byKey(const Key('open_vault_drawer_button')));
    await tester.pumpAndSettle();
    expect(find.text('VAULT & TRENDS'), findsOneWidget);
    expect(find.text('PRIVATE IMPULSE INSIGHTS'), findsOneWidget);
  });
}
