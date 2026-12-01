import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidnb/core/services/home_widget_service.dart';
import 'package:tidnb/core/services/notification_schedule_service.dart';
import 'package:tidnb/core/services/pro_licensing_service.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/presentation/brag_card/brag_card_screen.dart';
import 'package:tidnb/presentation/vault_drawer/vault_trends_screen.dart';
import 'package:tidnb/state/tidnb_controller.dart';

import '../helpers/test_fixtures.dart';
import '../mocks/mock_tidnb_repository.dart';

Future<void> _tapAndWaitForSnackBar(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  for (int i = 0; i < 40; i++) {
    if (find.byType(SnackBar).evaluate().isNotEmpty) {
      break;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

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

    testWidgets(
      'shares trophy PNG bytes and caption via onShareImage handler',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        Uint8List? capturedBytes;
        String? capturedText;
        String? capturedName;
        Rect? capturedOrigin;

        await tester.pumpWidget(
          MaterialApp(
            home: BragCardScreen(
              item: testItem,
              baseline: TestFixtures.standardBaseline(),
              onShareImage: (bytes, text, fileBaseName, origin) async {
                capturedBytes = bytes;
                capturedText = text;
                capturedName = fileBaseName;
                capturedOrigin = origin;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await _tapAndWaitForSnackBar(
          tester,
          find.byKey(const Key('share_brag_card_button')),
        );

        expect(capturedBytes, isNotNull);
        expect(capturedBytes!.lengthInBytes, greaterThan(100));
        // Valid PNG magic header: 0x89 0x50 0x4E 0x47
        expect(capturedBytes!.sublist(0, 4), [137, 80, 78, 71]);
        expect(capturedText, contains('Leica Q3 Camera'));
        expect(capturedText, contains('#ThingsIDidNotBuy #TIDNB'));
        expect(capturedName, 'tidnb_trophy_leica_q3_camera_test-urge-1');
        expect(capturedOrigin, isNotNull);
        expect(capturedOrigin!.width, greaterThan(0));
        expect(
          find.text('Trophy PNG ready to share! Caption copied to clipboard.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'default SHARE STORY writes PNG file and calls share_plus channel',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1.0;
        final tempDir = Directory.systemTemp.createTempSync('tidnb_share_');
        final staleFile = File('${tempDir.path}/tidnb_trophy_old_item.png')
          ..writeAsBytesSync([1, 2, 3]);
        const shareChannel = MethodChannel('dev.fluttercommunity.plus/share');
        Map<Object?, Object?>? shareArgs;

        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          shareChannel,
          (call) async {
            if (call.method == 'share') {
              shareArgs = call.arguments as Map<Object?, Object?>?;
              return 'dev.fluttercommunity.plus/share/success';
            }
            return null;
          },
        );

        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            shareChannel,
            null,
          );
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: BragCardScreen(
              item: testItem,
              baseline: TestFixtures.standardBaseline(),
              tempDirectoryProvider: () async => tempDir,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await _tapAndWaitForSnackBar(
          tester,
          find.byKey(const Key('share_brag_card_button')),
        );

        expect(shareArgs, isNotNull);
        final paths = (shareArgs!['paths'] as List<Object?>).cast<String>();
        final mimeTypes = (shareArgs!['mimeTypes'] as List<Object?>)
            .cast<String>();
        expect(paths, hasLength(1));
        expect(paths.first, endsWith('.png'));
        expect(mimeTypes, ['image/png']);
        final exportedFile = File(paths.first);
        expect(exportedFile.existsSync(), isTrue);
        expect(exportedFile.readAsBytesSync().sublist(0, 4), [137, 80, 78, 71]);
        expect(staleFile.existsSync(), isFalse);
        expect(shareArgs!['text'], contains('#ThingsIDidNotBuy'));
      },
    );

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
        final controller = TidnbController(
          repository: mockRepo,
          licensingService: MockProLicensingService(),
          notificationService: MockNotificationScheduleService(),
          widgetService: const MockHomeWidgetService(),
        );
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

    testWidgets(
      'default SAVE PNG captures valid PNG and saves via gal channel',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1.0;
        const galChannel = MethodChannel('gal');
        Map<Object?, Object?>? putArgs;

        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          galChannel,
          (call) async {
            if (call.method == 'requestPermission') {
              return true;
            }
            if (call.method == 'putImageBytes') {
              putArgs = call.arguments as Map<Object?, Object?>?;
              return null;
            }
            return null;
          },
        );

        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            galChannel,
            null,
          );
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

        await _tapAndWaitForSnackBar(
          tester,
          find.byKey(const Key('save_png_button')),
        );

        expect(putArgs, isNotNull);
        final savedBytes = putArgs!['bytes'] as Uint8List;
        expect(savedBytes.lengthInBytes, greaterThan(100));
        expect(savedBytes.sublist(0, 4), [137, 80, 78, 71]);
        expect(putArgs!['name'], 'tidnb_trophy_leica_q3_camera_test-urge-1');
        expect(
          find.textContaining('Trophy PNG saved to Photos/Gallery!'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'shows honest error feedback when Photos permission is denied',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: BragCardScreen(
              item: testItem,
              onSaveImage: (_, _) async {
                throw GalException.fromPlatformException(
                  PlatformException(code: 'PERMISSION_DENIED'),
                  StackTrace.current,
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await _tapAndWaitForSnackBar(
          tester,
          find.byKey(const Key('save_png_button')),
        );

        expect(
          find.textContaining('Photo library permission denied'),
          findsOneWidget,
        );
      },
    );

    testWidgets('shows honest error feedback when share sheet fails', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: BragCardScreen(
            item: testItem,
            onShareImage: (_, _, _, _) async {
              throw Exception('Share sheet unavailable');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _tapAndWaitForSnackBar(
        tester,
        find.byKey(const Key('share_brag_card_button')),
      );

      expect(
        find.text('Unable to open share sheet for Trophy PNG.'),
        findsOneWidget,
      );
    });

    testWidgets('sanitizes non-finite and negative prices cleanly', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final nanItem = UrgeItem(
        id: 'nan-urge',
        title: 'Corrupt Price Item',
        price: double.nan,
        usageFrequency: UsageFrequency.rarely,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.other,
        verdict: VerdictStamp.legitNeed,
        status: UrgeStatus.killed,
        createdAt: DateTime(2026, 6, 1),
        unlockAt: DateTime(2026, 6, 3),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BragCardScreen(
            item: nanItem,
            baseline: TestFixtures.standardBaseline(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('+0.0 DAYS'), findsOneWidget);
      expect(find.textContaining('NaN'), findsNothing);
    });
  });
}
