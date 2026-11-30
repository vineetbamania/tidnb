import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidnb/app/app.dart';
import 'package:tidnb/presentation/settings/settings_screen.dart';
import 'package:tidnb/state/tidnb_controller.dart';

import '../helpers/test_fixtures.dart';
import '../mocks/mock_tidnb_repository.dart';

void main() {
  group('SettingsScreen Widget Tests', () {
    late MockTidnbRepository mockRepo;
    late TidnbController controller;

    setUp(() async {
      mockRepo = MockTidnbRepository(
        mockBaseline: TestFixtures.standardBaseline(),
      );
      controller = TidnbController(repository: mockRepo);
      await controller.initialize();
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets('renders all 5 configuration sections cleanly', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      // Check App bar
      expect(find.text('MACHINE CONFIG'), findsOneWidget);

      // Section 1: Financial Engine Baseline
      expect(find.text('01 // FINANCIAL ENGINE BASELINE'), findsOneWidget);
      expect(find.text('Discretionary Cash Flow (C_free)'), findsOneWidget);
      expect(
        find.byKey(const Key('recalibrate_baseline_button')),
        findsOneWidget,
      );

      // Section 2: Membership & Licensing
      expect(find.text('02 // MEMBERSHIP & LICENSING'), findsOneWidget);
      expect(find.text('FREE PILOT'), findsOneWidget);
      expect(find.byKey(const Key('unlock_pro_button')), findsOneWidget);
      expect(find.byKey(const Key('restore_purchases_button')), findsOneWidget);

      // Section 3: Data Sovereignty
      expect(find.text('03 // DATA SOVEREIGNTY'), findsOneWidget);
      expect(find.byKey(const Key('export_json_button')), findsOneWidget);
      expect(find.byKey(const Key('export_csv_button')), findsOneWidget);

      // Section 4: Notification Schedule
      expect(find.text('04 // NOTIFICATION SCHEDULE'), findsOneWidget);
      expect(find.byKey(const Key('daily_checkin_switch')), findsOneWidget);
      expect(
        find.byKey(const Key('pick_notification_time_button')),
        findsOneWidget,
      );

      // Section 5: Philosophy & Privacy
      expect(find.text('05 // PHILOSOPHY & PRIVACY'), findsOneWidget);
      expect(find.byKey(const Key('open_privacy_button')), findsOneWidget);

      // Section 6: System Specs
      expect(find.text('06 // SYSTEM SPECIFICATIONS'), findsOneWidget);
      expect(find.text('1.0.0 (BUILD 1)'), findsOneWidget);
      expect(find.text('SQLITE SCHEMA V2'), findsOneWidget);
    });

    testWidgets('toggles notification schedule and updates controller', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(controller.dailyCheckInEnabled, isTrue);
      await tester.tap(find.byKey(const Key('daily_checkin_switch')));
      await tester.pumpAndSettle();

      expect(controller.dailyCheckInEnabled, isFalse);
    });

    testWidgets('recalibrates baseline and updates reactive metrics', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      // Open recalibration sheet
      await tester.tap(find.byKey(const Key('recalibrate_baseline_button')));
      await tester.pumpAndSettle();

      expect(find.text('RECALIBRATE BASELINE'), findsOneWidget);

      // Enter new numbers
      await tester.enterText(
        find.byKey(const Key('recalibrate_income_field')),
        '200000',
      );
      await tester.enterText(
        find.byKey(const Key('recalibrate_commitments_field')),
        '80000',
      );
      await tester.enterText(
        find.byKey(const Key('recalibrate_free_hours_field')),
        '12',
      );

      // Submit
      await tester.tap(find.byKey(const Key('save_recalibration_button')));
      await tester.pumpAndSettle();

      // Verify controller and screen reflect the new baseline values
      expect(controller.baseline?.monthlyTakeHome, 200000.0);
      expect(controller.baseline?.fixedCommitments, 80000.0);
      expect(controller.baseline?.freeHoursPerWeek, 12.0);
      expect(controller.baseline?.disposableCashFlow, 120000.0);
    });

    testWidgets('shows privacy dialog and closes when acknowledged', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('open_privacy_button')));
      await tester.pumpAndSettle();

      expect(find.text('ZERO-CLOUD PRIVACY'), findsOneWidget);
      expect(find.textContaining('ZERO SERVERS'), findsOneWidget);

      await tester.tap(find.text('ACKNOWLEDGED'));
      await tester.pumpAndSettle();

      expect(find.text('ZERO-CLOUD PRIVACY'), findsNothing);
    });

    testWidgets('shows pro licensing dialog and restores purchases', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      // Tap Pro dialog
      await tester.tap(find.byKey(const Key('unlock_pro_button')));
      await tester.pumpAndSettle();

      expect(find.text('TIDNB PRO LIFETIME'), findsOneWidget);
      await tester.tap(find.text('CLOSE'));
      await tester.pumpAndSettle();

      // Tap restore purchases
      await tester.tap(find.byKey(const Key('restore_purchases_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Checking on-device store receipt cache...'),
        findsOneWidget,
      );
    });

    testWidgets(
      'navigates from HomeScreen to SettingsScreen via AppBar action',
      (WidgetTester tester) async {
        await tester.pumpWidget(TidnbApp(controller: controller));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('open_settings_button')), findsOneWidget);
        await tester.tap(find.byKey(const Key('open_settings_button')));
        await tester.pumpAndSettle();

        expect(find.text('MACHINE CONFIG'), findsOneWidget);
        expect(find.text('01 // FINANCIAL ENGINE BASELINE'), findsOneWidget);
      },
    );

    testWidgets('exports JSON backup to clipboard with user feedback', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('export_json_button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Vault backup JSON copied to clipboard.'),
        findsOneWidget,
      );
    });

    testWidgets('exports CSV decision ledger to clipboard with user feedback', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('export_csv_button')));
      await tester.pumpAndSettle();
      expect(
        find.text('CSV decision ledger copied to clipboard.'),
        findsOneWidget,
      );
    });

    testWidgets('imports JSON vault backup and updates state', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      // Open import sheet
      await tester.tap(find.byKey(const Key('import_json_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('submit_import_button')), findsOneWidget);

      const sampleBackup = """{
  "version": "1.0.0",
  "baseline": {
    "monthly_take_home": 175000,
    "fixed_commitments": 70000,
    "free_hours_per_week": 9,
    "updated_at": "2026-11-30T12:00:00.000"
  },
  "urges": [],
  "clean_days": []
}""";
      await tester.enterText(
        find.byKey(const Key('import_json_field')),
        sampleBackup,
      );
      await tester.tap(find.byKey(const Key('submit_import_button')));
      await tester.pumpAndSettle();

      expect(find.text('Vault backup restored successfully.'), findsOneWidget);
      expect(controller.baseline?.monthlyTakeHome, 175000.0);
    });
  });
}
