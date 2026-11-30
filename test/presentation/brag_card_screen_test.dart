import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/presentation/brag_card/brag_card_screen.dart';
import 'package:tidnb/presentation/vault_drawer/vault_trends_screen.dart';
import 'package:tidnb/state/tidnb_controller.dart';

import '../helpers/test_fixtures.dart';
import '../mocks/mock_tidnb_repository.dart';

void main() {
  group('BragCardScreen Widget Tests', () {
    late UrgeItem testItem;

    setUp(() {
      testItem = UrgeItem(
        id: 'test-urge-1',
        title: 'Leica Q3 Camera',
        price: 240000,
        usageFrequency: UsageFrequency.weekends,
        paymentMode: PaymentMode.emi,
        category: UrgeCategory.gadgetsElectronics,
        verdict: VerdictStamp.emiTrap,
        status: UrgeStatus.killed,
        cravingsResistedCount: 3,
        createdAt: DateTime(2026, 6, 1),
        unlockAt: DateTime(2026, 7, 16),
        resolvedAt: DateTime(2026, 7, 16),
      );
    });

    testWidgets('renders all card preview elements in 9:16 story mode', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final baseline = TestFixtures.standardBaseline();

      await tester.pumpWidget(
        MaterialApp(
          home: BragCardScreen(item: testItem, baseline: baseline),
        ),
      );
      await tester.pumpAndSettle();

      // App bar
      expect(find.text('TROPHY BRAG CARD'), findsOneWidget);

      // Card Header
      expect(find.text('THINGS I DID NOT BUY'), findsOneWidget);
      expect(find.text('TROPHY RECEIPT'), findsOneWidget);
      expect(find.textContaining('LEICA Q3 CAMERA TODAY.'), findsOneWidget);

      // Central Impact
      expect(find.text('FREEDOM WON'), findsOneWidget);
      expect(find.text('+48.0 DAYS'), findsOneWidget);
      expect(
        find.text('Independence from toxic jobs or client desperation.'),
        findsOneWidget,
      );
      expect(find.text('⚡ TEMPTATION RESISTED 3 TIMES'), findsOneWidget);

      // Verdict Stamp and Footer
      expect(find.text('/// AVOIDED EMI TRAP ///'), findsOneWidget);
      expect(find.text('TIDNB • LOCAL-FIRST RESTRAINT'), findsOneWidget);
      expect(find.text('tidnb.app'), findsOneWidget);
      expect(find.byKey(const Key('share_brag_card_button')), findsOneWidget);
      expect(find.byKey(const Key('save_png_button')), findsOneWidget);
    });

    testWidgets('toggles metric between Freedom Days and Hours of Life', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final baseline = TestFixtures.standardBaseline();

      await tester.pumpWidget(
        MaterialApp(
          home: BragCardScreen(item: testItem, baseline: baseline),
        ),
      );
      await tester.pumpAndSettle();

      // Default is Freedom Days
      expect(find.text('FREEDOM WON'), findsOneWidget);

      // Tap Hours of Life button
      await tester.tap(find.byKey(const Key('mode_life_energy_button')));
      await tester.pumpAndSettle();

      expect(find.text('LIFE ENERGY SAVED'), findsOneWidget);
      expect(find.text('+384 HOURS'), findsOneWidget);
      expect(
        find.text('Honest life energy reclaimed from desk meetings.'),
        findsOneWidget,
      );

      // Switch back
      await tester.tap(find.byKey(const Key('mode_freedom_button')));
      await tester.pumpAndSettle();

      expect(find.text('FREEDOM WON'), findsOneWidget);
      expect(find.text('+48.0 DAYS'), findsOneWidget);
    });

    testWidgets('toggles aspect ratio between 9:16 story and 1:1 square', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(home: BragCardScreen(item: testItem)),
      );
      await tester.pumpAndSettle();

      // Tap Square format button
      await tester.tap(find.byKey(const Key('format_square_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('brag_card_preview_box')), findsOneWidget);

      // Tap Story format button
      await tester.tap(find.byKey(const Key('format_story_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('brag_card_preview_box')), findsOneWidget);
    });

    testWidgets('shares trophy card text to clipboard with feedback snackbar', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(home: BragCardScreen(item: testItem)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('share_brag_card_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Trophy text copied to clipboard for sharing!'),
        findsOneWidget,
      );
    });

    testWidgets(
      'navigates from VaultTrendsScreen graveyard card to BragCardScreen',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final mockRepo = MockTidnbRepository(
          mockBaseline: TestFixtures.standardBaseline(),
        );
        mockRepo.mockUrges.add(testItem);
        final controller = TidnbController(repository: mockRepo);
        addTearDown(controller.dispose);
        await controller.initialize();

        await tester.pumpWidget(
          MaterialApp(home: VaultTrendsScreen(controller: controller)),
        );
        await tester.pumpAndSettle();

        // Find the graveyard item
        expect(
          find.byKey(Key('graveyard_card_${testItem.id}')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(Key('graveyard_card_${testItem.id}')));
        await tester.pumpAndSettle();

        expect(find.text('TROPHY BRAG CARD'), findsOneWidget);
        expect(find.text('/// AVOIDED EMI TRAP ///'), findsOneWidget);
      },
    );

    testWidgets('triggers SAVE PNG action and displays feedback', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final baseline = TestFixtures.standardBaseline();

      await tester.pumpWidget(
        MaterialApp(
          home: BragCardScreen(item: testItem, baseline: baseline),
        ),
      );
      await tester.pumpAndSettle();

      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('save_png_button')));
        await Future.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();

      expect(find.textContaining('Trophy PNG'), findsOneWidget);
    });
  });
}
