import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidnb/presentation/manifesto/manifesto_screen.dart';
import 'package:tidnb/presentation/settings/settings_screen.dart';
import 'package:tidnb/core/services/home_widget_service.dart';
import 'package:tidnb/core/services/notification_schedule_service.dart';
import 'package:tidnb/core/services/pro_licensing_service.dart';
import 'package:tidnb/state/tidnb_controller.dart';

import '../helpers/test_fixtures.dart';
import '../mocks/mock_tidnb_repository.dart';

void main() {
  group('ManifestoScreen Widget Tests', () {
    testWidgets('renders all 5 core manifesto and FAQ sections', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: ManifestoScreen()));
      await tester.pumpAndSettle();

      // App bar
      expect(find.text('MANIFESTO & 21 RULES'), findsOneWidget);

      // Section 1: Philosophy
      expect(find.text('01 // THE CORE PHILOSOPHY'), findsOneWidget);
      expect(find.text('QUIET SURFACE, HEAVY ENGINE'), findsOneWidget);
      expect(
        find.textContaining('Dopamine replacement over financial shame'),
        findsOneWidget,
      );

      // Section 2: Formulas
      expect(find.text('02 // THE LIFE-ENERGY FORMULAS'), findsOneWidget);
      expect(find.text('Daily Walk-Away Rate'), findsOneWidget);
      expect(find.text('Net Hourly Life Energy'), findsOneWidget);
      expect(find.text('Discretionary Cash Flow'), findsOneWidget);
      expect(find.text('Escape Time Earned'), findsOneWidget);

      // Section 3: Verdict Stamps
      expect(find.text('03 // THE 4 VERDICT STAMPS'), findsOneWidget);
      expect(find.text('EMI TRAP'), findsOneWidget);
      expect(find.text('DUST COLLECTOR'), findsOneWidget);
      expect(find.text('FANTASY SELF'), findsOneWidget);
      expect(find.text('LEGIT NEED'), findsOneWidget);

      // Section 4: 21 Rules
      expect(find.text('04 // 21 RULES OF ENGAGEMENT'), findsOneWidget);
      expect(find.byKey(const Key('rule_tile_01')), findsOneWidget);
      expect(find.byKey(const Key('rule_tile_21')), findsOneWidget);

      // Section 5: Support & Diagnostics
      expect(find.text('05 // SUPPORT & DIAGNOSTICS'), findsOneWidget);
      expect(find.byKey(const Key('copy_diagnostics_button')), findsOneWidget);
      expect(find.byKey(const Key('support_email_button')), findsOneWidget);
    });

    testWidgets('expands rule accordion and shows rule description', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: ManifestoScreen()));
      await tester.pumpAndSettle();

      // Tap Rule 01
      await tester.tap(find.byKey(const Key('rule_tile_01')));
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          'No high-ticket purchase may bypass the 48-hour cooling-off lock.',
        ),
        findsOneWidget,
      );

      // Tap Rule 02
      await tester.tap(find.byKey(const Key('rule_tile_02')));
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          'Urges logged between 10 PM and 5 AM receive a mandatory +48 hour',
        ),
        findsOneWidget,
      );
    });

    testWidgets('copies diagnostics and support email with user feedback', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: ManifestoScreen()));
      await tester.pumpAndSettle();

      // Tap copy diagnostics
      await tester.tap(find.byKey(const Key('copy_diagnostics_button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Diagnostics copied to clipboard (sanitized).'),
        findsOneWidget,
      );

      // Tap support email
      await tester.tap(find.byKey(const Key('support_email_button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Support email copied: support@tidnb.app'),
        findsOneWidget,
      );
    });

    testWidgets(
      'navigates from SettingsScreen to ManifestoScreen via open_manifesto_button',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final mockRepo = MockTidnbRepository(
          mockBaseline: TestFixtures.standardBaseline(),
        );
        final controller = TidnbController(
          repository: mockRepo,
          licensingService: MockProLicensingService(),
          notificationService: MockNotificationScheduleService(),
          widgetService: const MockHomeWidgetService(),
        );
        addTearDown(controller.dispose);
        await controller.initialize();

        await tester.pumpWidget(
          MaterialApp(home: SettingsScreen(controller: controller)),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('open_manifesto_button')), findsOneWidget);
        await tester.tap(find.byKey(const Key('open_manifesto_button')));
        await tester.pumpAndSettle();

        expect(find.text('MANIFESTO & 21 RULES'), findsOneWidget);
        expect(find.text('01 // THE CORE PHILOSOPHY'), findsOneWidget);
      },
    );
  });
}
