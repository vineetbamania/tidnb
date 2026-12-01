import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidnb/app/app.dart';
import 'package:tidnb/core/services/home_widget_service.dart';
import 'package:tidnb/core/services/notification_schedule_service.dart';
import 'package:tidnb/core/services/pro_licensing_service.dart';
import 'package:tidnb/presentation/settings/settings_screen.dart';
import 'package:tidnb/state/tidnb_controller.dart';

import '../helpers/test_fixtures.dart';
import '../mocks/mock_tidnb_repository.dart';

void main() {
  group('SettingsScreen Widget Tests', () {
    late MockTidnbRepository mockRepo;
    late MockProLicensingService mockLicensing;
    late TidnbController controller;

    setUp(() async {
      mockRepo = MockTidnbRepository(
        mockBaseline: TestFixtures.standardBaseline(),
      );
      mockLicensing = MockProLicensingService();
      controller = TidnbController(
        repository: mockRepo,
        licensingService: mockLicensing,
        notificationService: MockNotificationScheduleService(),
        widgetService: const MockHomeWidgetService(),
      );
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

    testWidgets(
      'recalibrates baseline and rejects non-finite or >168h inputs',
      (WidgetTester tester) async {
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

        // Verify validation rejects 1e309 (Infinity) and freeHours > 168
        await tester.enterText(
          find.byKey(const Key('recalibrate_income_field')),
          '1e309',
        );
        await tester.enterText(
          find.byKey(const Key('recalibrate_free_hours_field')),
          '200',
        );
        await tester.tap(find.byKey(const Key('save_recalibration_button')));
        await tester.pumpAndSettle();

        expect(find.text('Enter valid income'), findsOneWidget);
        expect(find.text('Enter realistic free hours (0–168)'), findsOneWidget);

        // Enter valid numbers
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
      },
    );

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

      mockLicensing.localizedPrice = '\$19.99';
      await controller.initialize();
      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      // Tap Pro dialog & verify localized price appears in dialog button
      await tester.tap(find.byKey(const Key('unlock_pro_button')));
      await tester.pumpAndSettle();

      expect(find.text('TIDNB PRO LIFETIME'), findsOneWidget);
      expect(find.text('UNLOCK — \$19.99'), findsOneWidget);
      await tester.tap(find.text('CLOSE'));
      await tester.pumpAndSettle();

      // Tap restore purchases
      await tester.tap(find.byKey(const Key('restore_purchases_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Checking on-device store receipt cache...'),
        findsOneWidget,
      );
      expect(controller.isPro, isTrue);
      expect(find.text('PRO LIFETIME [ACTIVE]'), findsOneWidget);
    });

    testWidgets('unlocks Pro Lifetime via dialog and displays active receipt', (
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

      expect(controller.isPro, isFalse);
      expect(find.text('FREE PILOT'), findsOneWidget);

      // Open Pro dialog & tap confirm unlock
      await tester.tap(find.byKey(const Key('unlock_pro_button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('confirm_unlock_pro_button')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('confirm_unlock_pro_button')));
      await tester.pumpAndSettle();

      expect(controller.isPro, isTrue);
      expect(find.text('PRO LIFETIME [ACTIVE]'), findsOneWidget);
      expect(find.text('PRO STATUS VERIFIED ✓'), findsOneWidget);
      expect(
        find.text(
          'TIDNB Pro Lifetime Unlocked! Welcome to financial self-defense.',
        ),
        findsOneWidget,
      );

      // Re-opening dialog shows active Pro receipt details
      await tester.tap(find.byKey(const Key('unlock_pro_button')));
      await tester.pumpAndSettle();

      expect(find.textContaining('MOCK-RECEIPT-PRO-LIFETIME'), findsOneWidget);
      expect(find.byKey(const Key('confirm_unlock_pro_button')), findsNothing);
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

    testWidgets(
      'exports JSON backup via OS share sheet without clipboard exposure',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        String? capturedName;
        String? capturedMime;
        String? capturedContent;

        await tester.pumpWidget(
          MaterialApp(
            home: SettingsScreen(
              controller: controller,
              onShareExportFile: (content, fileName, mimeType, _, _) async {
                capturedContent = content;
                capturedName = fileName;
                capturedMime = mimeType;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('export_json_button')));
        await tester.pumpAndSettle();
        expect(capturedName, 'tidnb_vault_backup.json');
        expect(capturedMime, 'application/json');
        expect(capturedContent, contains('"app": "TIDNB"'));
        expect(
          find.text('Vault backup JSON file ready to save or share.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'exports CSV decision ledger via OS share sheet without clipboard exposure',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        String? capturedName;
        String? capturedMime;
        String? capturedContent;

        await tester.pumpWidget(
          MaterialApp(
            home: SettingsScreen(
              controller: controller,
              onShareExportFile: (content, fileName, mimeType, _, _) async {
                capturedContent = content;
                capturedName = fileName;
                capturedMime = mimeType;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('export_csv_button')));
        await tester.pumpAndSettle();
        expect(capturedName, 'tidnb_decision_ledger.csv');
        expect(capturedMime, 'text/csv');
        expect(capturedContent, contains('ID,Title,Price'));
        expect(
          find.text('CSV decision ledger file ready to save or share.'),
          findsOneWidget,
        );
      },
    );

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

    testWidgets(
      'reverts switch and warns when OS denies notification permission on toggle or time pick',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final deniedNotif = MockNotificationScheduleService(
          enabled: true,
          permissionGranted: true,
        );
        final ctrl = TidnbController(
          repository: mockRepo,
          licensingService: mockLicensing,
          notificationService: deniedNotif,
          widgetService: const MockHomeWidgetService(),
        );
        await ctrl.initialize();
        await ctrl.saveBaseline(
          monthlyTakeHome: 120000,
          fixedCommitments: 40000,
          freeHoursPerWeek: 10,
        );
        // Simulate OS notification permission being revoked after onboarding.
        deniedNotif.permissionGranted = false;
        addTearDown(ctrl.dispose);

        await tester.pumpWidget(
          MaterialApp(home: SettingsScreen(controller: ctrl)),
        );
        await tester.pumpAndSettle();

        // Pick new time while OS permission was revoked -> reverts switch and warns
        await tester.tap(
          find.byKey(const Key('pick_notification_time_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        expect(ctrl.dailyCheckInEnabled, isFalse);
        expect(
          find.textContaining('Notification permission denied'),
          findsOneWidget,
        );

        // Attempting to re-enable toggle also reverts & warns
        await tester.tap(find.byKey(const Key('daily_checkin_switch')));
        await tester.pumpAndSettle();

        expect(ctrl.dailyCheckInEnabled, isFalse);
        expect(
          find.textContaining('Notification permission denied'),
          findsOneWidget,
        );
      },
    );
  });
}
