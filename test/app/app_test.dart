import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidnb/app/app.dart';
import 'package:tidnb/core/services/home_widget_service.dart';
import 'package:tidnb/core/services/notification_schedule_service.dart';
import 'package:tidnb/core/services/pro_licensing_service.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/presentation/home/home_screen.dart';
import 'package:tidnb/presentation/home/widgets/hero_metric_header.dart';
import 'package:tidnb/state/tidnb_controller.dart';

import '../helpers/test_fixtures.dart';
import '../mocks/mock_tidnb_repository.dart';

class _ThrowingResolveRepository extends MockTidnbRepository {
  _ThrowingResolveRepository({super.mockBaseline});

  @override
  Future<void> resolveUrge({
    required String id,
    required UrgeStatus status,
    DateTime? resolvedAt,
  }) async {
    throw Exception('Disk write failed');
  }
}

void main() {
  group('TidnbApp Deep Links & Share Intent Tests', () {
    const shareChannel = MethodChannel('com.tidnb.tidnb/share_intent');
    const homeWidgetChannel = MethodChannel('home_widget');

    late MockTidnbRepository mockRepo;
    late TidnbController controller;

    setUp(() async {
      mockRepo = MockTidnbRepository(
        mockBaseline: TestFixtures.standardBaseline(),
      );
      controller = TidnbController(
        repository: mockRepo,
        licensingService: MockProLicensingService(),
        notificationService: MockNotificationScheduleService(),
        widgetService: const MockHomeWidgetService(),
      );
      await controller.initialize();
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(shareChannel, null);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(homeWidgetChannel, null);
      controller.dispose();
    });

    testWidgets(
      'handles initial shared link and replaces modal on subsequent share without stacking',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          shareChannel,
          (call) async {
            if (call.method == 'consumeInitialSharedText') {
              return 'Check out Sony WH-1000XM5: https://amazon.in/dp/B09XS7JWHH?tag=aff-21';
            }
            return null;
          },
        );
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          homeWidgetChannel,
          (call) async => null,
        );

        await tester.pumpWidget(
          TidnbApp(controller: controller, enableWidgetDeepLinks: true),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('sanitized_share_badge')), findsOneWidget);
        expect(find.text('Sony WH-1000XM5'), findsOneWidget);
        expect(find.text('https://amazon.in/dp/B09XS7JWHH'), findsOneWidget);

        // Warm share intent replaces existing modal rather than stacking two
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          shareChannel.name,
          shareChannel.codec.encodeMethodCall(
            const MethodCall(
              'onSharedText',
              'https://example.com/keychron-q1-pro?utm_source=ig',
            ),
          ),
          (_) {},
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('sanitized_share_badge')), findsOneWidget);
        expect(find.text('keychron q1 pro'), findsOneWidget);
        expect(
          find.text('https://example.com/keychron-q1-pro'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'opens LogUrgeSheet on initial HomeWidget deep link and handles resume',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          shareChannel,
          (call) async => null,
        );
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          homeWidgetChannel,
          (call) async {
            if (call.method == 'initiallyLaunchedFromHomeWidget') {
              return 'tidnb://log_urge?homeWidget';
            }
            return null;
          },
        );

        await tester.pumpWidget(
          TidnbApp(controller: controller, enableWidgetDeepLinks: true),
        );
        await tester.pumpAndSettle();

        expect(find.text('15-SECOND URGE LOG'), findsOneWidget);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'tidnb://share deep link consumes pending shared URL from iOS App Group bridge',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        int consumeCalls = 0;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          shareChannel,
          (call) async {
            if (call.method == 'consumeInitialSharedText') {
              consumeCalls++;
              // Only present when tidnb://share fires on second check
              if (consumeCalls == 2) {
                return 'https://shop.example.com/ipad-pro-m4?utm_source=safari';
              }
            }
            return null;
          },
        );
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          homeWidgetChannel,
          (call) async {
            if (call.method == 'initiallyLaunchedFromHomeWidget') {
              return 'tidnb://share';
            }
            return null;
          },
        );

        await tester.pumpWidget(
          TidnbApp(controller: controller, enableWidgetDeepLinks: true),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('sanitized_share_badge')), findsOneWidget);
        expect(find.text('ipad pro m4'), findsOneWidget);
        expect(
          find.text('https://shop.example.com/ipad-pro-m4'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'HomeScreen + Log an Urge button coordinates with warm share without stacking modals',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 2000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          shareChannel,
          (call) async => null,
        );
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          homeWidgetChannel,
          (call) async => null,
        );

        await tester.pumpWidget(
          TidnbApp(controller: controller, enableWidgetDeepLinks: true),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('log_urge_button')));
        await tester.pumpAndSettle();
        expect(find.text('15-SECOND URGE LOG'), findsOneWidget);

        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'com.tidnb.tidnb/share_intent',
          const StandardMethodCodec().encodeMethodCall(
            const MethodCall('onSharedText', 'https://example.com/item-two'),
          ),
          (_) {},
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('sanitized_share_badge')), findsOneWidget);
        expect(find.text('15-SECOND URGE LOG'), findsOneWidget);
      },
    );

    testWidgets('HeroMetricHeader guards NaN freedomDays cleanly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HeroMetricHeader(
              savedThisMonth: double.nan,
              freedomDays: double.nan,
              showFreedomDays: true,
              onToggle: () {},
            ),
          ),
        ),
      );
      expect(find.text('+0.0 Days'), findsOneWidget);
    });

    testWidgets(
      'HomeScreen shows error SnackBar when markBought fails (AUD-018)',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final baseNow = DateTime(2026, 6, 1, 12);
        final throwingRepo = _ThrowingResolveRepository(
          mockBaseline: TestFixtures.standardBaseline(),
        );
        await throwingRepo.insertUrge(
          UrgeItem(
            id: 'urge_err_1',
            title: 'Mechanical Keyboard',
            price: 15000,
            usageFrequency: UsageFrequency.daily,
            paymentMode: PaymentMode.cashUpi,
            category: UrgeCategory.gadgetsElectronics,
            verdict: VerdictStamp.legitNeed,
            status: UrgeStatus.activeVault,
            createdAt: baseNow.subtract(const Duration(days: 5)),
            unlockAt: baseNow.subtract(const Duration(hours: 2)),
          ),
        );

        final ctrl = TidnbController(
          repository: throwingRepo,
          licensingService: MockProLicensingService(),
          notificationService: MockNotificationScheduleService(),
          widgetService: const MockHomeWidgetService(),
        );
        await ctrl.initialize(now: baseNow);
        addTearDown(ctrl.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: HomeScreen(controller: ctrl, now: baseNow),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Mechanical Keyboard'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('bought_anyway_action_button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.text('Unable to mark urge as bought right now.'),
          findsOneWidget,
        );
      },
    );
  });
}
