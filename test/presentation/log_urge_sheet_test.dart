import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidnb/core/services/home_widget_service.dart';
import 'package:tidnb/core/services/notification_schedule_service.dart';
import 'package:tidnb/core/services/pro_licensing_service.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/presentation/logging/log_urge_sheet.dart';
import 'package:tidnb/state/tidnb_controller.dart';

import '../helpers/test_fixtures.dart';
import '../mocks/mock_tidnb_repository.dart';

void main() {
  group('LogUrgeSheet Pro Vault Limit Tests', () {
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

      // Seed 5 active vaults to hit the Free Pilot limit
      for (var i = 1; i <= 5; i++) {
        await controller.logUrge(
          title: 'Active Urge $i',
          price: 10000.0 * i,
          usageFrequency: UsageFrequency.weekends,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.gadgetsElectronics,
        );
      }
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets(
      'displays 5/5 Free Pilot limit wall and unlocks logging form after Pro purchase',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: LogUrgeSheet(controller: controller)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('⚠️ ACTIVE VAULT LIMIT (5/5)'), findsOneWidget);
        expect(find.text('FREE PILOT VAULT CAPACITY FULL'), findsOneWidget);
        expect(
          find.byKey(const Key('limit_unlock_pro_button')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('urge_title_field')), findsNothing);

        // Unlock Pro directly from the capacity wall
        await tester.tap(find.byKey(const Key('limit_unlock_pro_button')));
        await tester.pumpAndSettle();

        expect(controller.isPro, isTrue);
        expect(
          find.text(
            'TIDNB Pro Lifetime Unlocked! Vault capacity is now unlimited.',
          ),
          findsOneWidget,
        );
        // Form is now accessible immediately for the 6th urge
        expect(find.byKey(const Key('urge_title_field')), findsOneWidget);
      },
    );

    testWidgets('dismisses sheet when VIEW ACTIVE VAULTS IN DECK is tapped', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => LogUrgeSheet(controller: controller),
                  );
                },
                child: const Text('OPEN SHEET'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN SHEET'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('limit_view_vaults_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('limit_view_vaults_button')));
      await tester.pumpAndSettle();

      expect(find.text('⚠️ ACTIVE VAULT LIMIT (5/5)'), findsNothing);
    });

    testWidgets(
      'prefills title, rejects non-finite prices, and saves sanitized sourceUrl from shared link',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await controller.unlockProLifetime();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LogUrgeSheet(
                controller: controller,
                initialTitle: 'Sony A7 IV Camera',
                initialSourceUrl: 'https://amazon.in/dp/B09JZT6YK5',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('sanitized_share_badge')), findsOneWidget);
        expect(find.text('Sony A7 IV Camera'), findsOneWidget);
        expect(find.text('https://amazon.in/dp/B09JZT6YK5'), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('urge_price_field')),
          '1e309',
        );
        await tester.tap(find.byKey(const Key('submit_urge_button')));
        await tester.pumpAndSettle();
        expect(find.text('Enter a valid price'), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('urge_price_field')),
          '185000',
        );
        await tester.tap(find.byKey(const Key('submit_urge_button')));
        await tester.pumpAndSettle();

        expect(
          controller.activeVaults.last.sourceUrl,
          'https://amazon.in/dp/B09JZT6YK5',
        );
      },
    );

    testWidgets('shows honest SnackBar feedback if logUrge throws during save', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final noBaselineCtrl = TidnbController(
        repository: MockTidnbRepository(),
        licensingService: MockProLicensingService(),
        notificationService: MockNotificationScheduleService(),
        widgetService: const MockHomeWidgetService(),
      );
      addTearDown(noBaselineCtrl.dispose);
      await noBaselineCtrl.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LogUrgeSheet(
              controller: noBaselineCtrl,
              initialTitle: 'Test Gadget',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('urge_price_field')),
        '25000',
      );
      await tester.tap(find.byKey(const Key('submit_urge_button')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Free Pilot limit reached (5 active vaults). Unlock Pro to log more.',
        ),
        findsOneWidget,
      );
    });
  });
}
