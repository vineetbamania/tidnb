import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/presentation/vault_drawer/vault_trends_screen.dart';
import 'package:tidnb/core/services/home_widget_service.dart';
import 'package:tidnb/core/services/notification_schedule_service.dart';
import 'package:tidnb/core/services/pro_licensing_service.dart';
import 'package:tidnb/state/tidnb_controller.dart';

import '../helpers/test_fixtures.dart';
import '../mocks/mock_tidnb_repository.dart';

void main() {
  group('VaultTrendsScreen Widget Tests', () {
    late MockTidnbRepository mockRepo;
    late TidnbController controller;

    setUp(() {
      mockRepo = MockTidnbRepository();
      controller = TidnbController(
        repository: mockRepo,
        licensingService: MockProLicensingService(),
        notificationService: MockNotificationScheduleService(),
        widgetService: const MockHomeWidgetService(),
      );

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('net.nfet.printing'), (
            MethodCall methodCall,
          ) async {
            if (methodCall.method == 'sharePdf') {
              return 1;
            }
            return null;
          });
    });

    tearDown(() {
      controller.dispose();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('net.nfet.printing'),
            null,
          );
    });

    testWidgets(
      'renders Monthly Ghost Portfolio, Insights, and PDF export button',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final baseline = TestFixtures.standardBaseline();
        await mockRepo.saveBaseline(baseline);

        final testUrge = UrgeItem(
          id: 'resisted_1',
          title: 'Sony WH-1000XM5',
          price: 29990,
          usageFrequency: UsageFrequency.daily,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.gadgetsElectronics,
          verdict: VerdictStamp.legitNeed,
          status: UrgeStatus.killed,
          createdAt: DateTime(2026, 11, 5),
          unlockAt: DateTime(2026, 11, 7),
          resolvedAt: DateTime(2026, 11, 7),
          cravingsResistedCount: 2,
        );
        mockRepo.mockUrges.add(testUrge);

        await controller.initialize(now: DateTime(2026, 11, 20));

        await tester.pumpWidget(
          MaterialApp(
            home: VaultTrendsScreen(
              controller: controller,
              now: DateTime(2026, 11, 20),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('VAULT & TRENDS'), findsOneWidget);
        expect(find.textContaining('MONTHLY GHOST PORTFOLIO'), findsOneWidget);
        expect(find.text('PRIVATE IMPULSE INSIGHTS'), findsOneWidget);
        expect(
          find.textContaining('GRAVEYARD OF BAD DECISIONS'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('export_pdf_slip_button')), findsOneWidget);
        expect(find.text('EXPORT PDF SLIP ➔'), findsOneWidget);
      },
    );

    testWidgets(
      'tapping EXPORT PDF SLIP triggers share action and shows confirmation',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final baseline = TestFixtures.standardBaseline();
        await mockRepo.saveBaseline(baseline);

        final testUrge = UrgeItem(
          id: 'resisted_1',
          title: 'Sony WH-1000XM5',
          price: 29990,
          usageFrequency: UsageFrequency.daily,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.gadgetsElectronics,
          verdict: VerdictStamp.legitNeed,
          status: UrgeStatus.killed,
          createdAt: DateTime(2026, 11, 5),
          unlockAt: DateTime(2026, 11, 7),
          resolvedAt: DateTime(2026, 11, 7),
          cravingsResistedCount: 2,
        );
        mockRepo.mockUrges.add(testUrge);

        await controller.initialize(now: DateTime(2026, 11, 20));

        await tester.pumpWidget(
          MaterialApp(
            home: VaultTrendsScreen(
              controller: controller,
              now: DateTime(2026, 11, 20),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final exportButton = find.byKey(const Key('export_pdf_slip_button'));
        expect(exportButton, findsOneWidget);

        await tester.tap(exportButton);
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Ghost Portfolio PDF slip generated'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'tapping CLEAN DAY reactively updates RESTRAINT STREAK on screen',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await mockRepo.saveBaseline(TestFixtures.standardBaseline());
        await controller.initialize();

        await tester.pumpWidget(
          MaterialApp(home: VaultTrendsScreen(controller: controller)),
        );
        await tester.pumpAndSettle();

        expect(find.text('0 Days'), findsOneWidget);

        await tester.tap(find.text('CLEAN DAY ✓'));
        await tester.pumpAndSettle();

        expect(find.text('1 Days'), findsOneWidget);
      },
    );
  });
}
