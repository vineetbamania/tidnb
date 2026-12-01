import 'package:flutter_test/flutter_test.dart';
import 'package:tidnb/core/services/home_widget_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tidnb/core/services/notification_schedule_service.dart';
import 'package:tidnb/core/services/pro_licensing_service.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/domain/models/user_baseline.dart';
import 'package:tidnb/state/tidnb_controller.dart';

import '../mocks/mock_tidnb_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TidnbController State Management', () {
    late MockTidnbRepository mockRepo;
    late MockProLicensingService mockLicensing;
    late TidnbController controller;

    setUp(() {
      mockRepo = MockTidnbRepository();
      mockLicensing = MockProLicensingService();
      controller = TidnbController(
        repository: mockRepo,
        licensingService: mockLicensing,
        notificationService: MockNotificationScheduleService(),
      );
    });

    tearDown(() {
      controller.dispose();
    });

    test('initializes and triggers decay check', () async {
      expect(controller.isLoading, isTrue);
      await controller.initialize();
      expect(controller.isLoading, isFalse);
      expect(controller.baseline, isNull);
      expect(controller.activeVaults, isEmpty);
      expect(mockRepo.processDecayCallCount, 1);
    });

    test('saves baseline and updates state', () async {
      await controller.initialize();

      await controller.saveBaseline(
        monthlyTakeHome: 110000,
        fixedCommitments: 50000,
        freeHoursPerWeek: 6,
      );

      expect(controller.baseline, isNotNull);
      expect(controller.baseline!.monthlyTakeHome, 110000.0);
      expect(controller.baseline!.disposableCashFlow, 60000.0);
    });

    test('rejects invalid or non-finite baseline and urge arguments', () async {
      await controller.initialize();

      expect(
        () => controller.saveBaseline(
          monthlyTakeHome: double.nan,
          fixedCommitments: 10000,
          freeHoursPerWeek: 6,
        ),
        throwsArgumentError,
      );
      expect(
        () => controller.saveBaseline(
          monthlyTakeHome: 100000,
          fixedCommitments: -1,
          freeHoursPerWeek: 6,
        ),
        throwsArgumentError,
      );
      expect(
        () => controller.saveBaseline(
          monthlyTakeHome: 100000,
          fixedCommitments: 10000,
          freeHoursPerWeek: 169,
        ),
        throwsArgumentError,
      );

      await controller.saveBaseline(
        monthlyTakeHome: 110000,
        fixedCommitments: 50000,
        freeHoursPerWeek: 6,
      );

      expect(
        () => controller.logUrge(
          title: '   ',
          price: 10000,
          usageFrequency: UsageFrequency.daily,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.essentialTool,
        ),
        throwsArgumentError,
      );
      expect(
        () => controller.logUrge(
          title: 'Keyboard',
          price: double.infinity,
          usageFrequency: UsageFrequency.daily,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.essentialTool,
        ),
        throwsArgumentError,
      );
    });

    test('toggles hero metric between Total Saved and Freedom Days', () {
      expect(controller.showFreedomDays, isFalse);
      controller.toggleHeroMetric();
      expect(controller.showFreedomDays, isTrue);
      controller.toggleHeroMetric();
      expect(controller.showFreedomDays, isFalse);
    });

    test('logging an urge requires baseline, or throws StateError', () async {
      await controller.initialize();

      expect(
        () => controller.logUrge(
          title: 'Mechanical Keyboard',
          price: 15000,
          usageFrequency: UsageFrequency.daily,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.gadgetsElectronics,
        ),
        throwsStateError,
      );
    });

    test('logs an urge and drops it into active cooling-off vault', () async {
      await controller.initialize();
      await controller.saveBaseline(
        monthlyTakeHome: 110000,
        fixedCommitments: 50000,
        freeHoursPerWeek: 6,
      );

      final urge = await controller.logUrge(
        title: 'Sony A7IV Camera',
        price: 240000,
        usageFrequency: UsageFrequency.weekends,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.hobbyRecreational,
      );

      expect(urge.verdict, VerdictStamp.dustCollector);
      expect(controller.activeVaults.length, 1);
      expect(controller.activeVaults.first.title, 'Sony A7IV Camera');
    });

    test(
      'killing an urge records clean day and updates savings & freedom days',
      () async {
        await controller.initialize();
        await controller.saveBaseline(
          monthlyTakeHome: 110000,
          fixedCommitments: 50000,
          freeHoursPerWeek: 6,
        );

        final urge = await controller.logUrge(
          title: 'Gaming Laptop',
          price: 120000,
          usageFrequency: UsageFrequency.weekends,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.gadgetsElectronics,
        );

        expect(controller.activeVaults.length, 1);
        expect(controller.savedThisMonth, 0.0);

        await controller.killUrge(urge.id);

        expect(controller.activeVaults.length, 0);
        expect(controller.savedThisMonth, 120000.0);
        expect(controller.freedomDaysThisMonth, 24.0);
        expect(mockRepo.mockCleanDays.isNotEmpty, isTrue);
      },
    );

    test('marking an urge as bought updates status to bought', () async {
      await controller.initialize();
      await controller.saveBaseline(
        monthlyTakeHome: 110000,
        fixedCommitments: 50000,
        freeHoursPerWeek: 6,
      );

      final urge = await controller.logUrge(
        title: 'Ergonomic Desk Chair',
        price: 12000,
        usageFrequency: UsageFrequency.daily,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.essentialTool,
      );

      await controller.markBought(urge.id);

      expect(controller.activeVaults.length, 0);
      final item = controller.allUrges.firstWhere((u) => u.id == urge.id);
      expect(item.status, UrgeStatus.bought);
    });

    test(
      'incrementCraving increments cravingsResistedCount on vault item',
      () async {
        await controller.initialize();
        await controller.saveBaseline(
          monthlyTakeHome: 110000,
          fixedCommitments: 50000,
          freeHoursPerWeek: 6,
        );

        final urge = await controller.logUrge(
          title: 'Sony A7IV Camera',
          price: 240000,
          usageFrequency: UsageFrequency.weekends,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.hobbyRecreational,
        );

        expect(controller.activeVaults.first.cravingsResistedCount, 0);

        await controller.incrementCraving(urge.id);
        expect(controller.activeVaults.first.cravingsResistedCount, 1);

        await controller.incrementCraving(urge.id);
        expect(controller.activeVaults.first.cravingsResistedCount, 2);
      },
    );

    test('logging clean day records date and updates streak', () async {
      await controller.initialize();
      final now = DateTime(2026, 6, 15);
      await controller.logCleanDay(now: now);
      expect(controller.insights?.restraintStreakDays, 1);
    });

    test(
      'clock tampering guard flags discrepancy and prevents premature release',
      () async {
        await controller.initialize();
        await controller.saveBaseline(
          monthlyTakeHome: 110000,
          fixedCommitments: 50000,
          freeHoursPerWeek: 6,
        );

        final loggedTime = DateTime(2026, 6, 15, 12, 0);
        final urge = await controller.logUrge(
          title: 'Tampered Item',
          price: 50000,
          usageFrequency: UsageFrequency.daily,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.essentialTool,
          now: loggedTime,
        );

        expect(controller.isClockTampered, isFalse);

        // Simulate clock tampering: backwards time jump
        final tamperedTime = DateTime(2026, 6, 15, 10, 0);
        await controller.initialize(now: tamperedTime);

        expect(controller.isClockTampered, isTrue);
        expect(
          () => controller.markBought(urge.id, now: tamperedTime),
          throwsA(isA<StateError>()),
        );
      },
    );

    test('updates daily check-in notification preferences and reverts on OS denial', () async {
      expect(controller.dailyCheckInEnabled, isTrue);
      expect(controller.checkInHour, 21);
      expect(controller.checkInMinute, 30);

      await controller.toggleDailyCheckIn(false);
      expect(controller.dailyCheckInEnabled, isFalse);

      expect(await controller.setCheckInTime(hour: 22, minute: 0), isTrue);
      expect(controller.checkInHour, 22);
      expect(controller.checkInMinute, 0);

      final deniedCtrl = TidnbController(
        repository: mockRepo,
        licensingService: mockLicensing,
        notificationService: MockNotificationScheduleService(
          enabled: true,
          permissionGranted: false,
        ),
      );
      await deniedCtrl.initialize();
      expect(deniedCtrl.dailyCheckInEnabled, isTrue);

      final granted = await deniedCtrl.setCheckInTime(hour: 20, minute: 15);
      expect(granted, isFalse);
      expect(deniedCtrl.dailyCheckInEnabled, isFalse);
      deniedCtrl.dispose();
    });

    test(
      'generateMonthlyPdfSlip generates non-empty PDF bytes for current month',
      () async {
        await controller.initialize();
        await controller.saveBaseline(
          monthlyTakeHome: 120000,
          fixedCommitments: 50000,
          freeHoursPerWeek: 10,
        );

        final pdfBytes = await controller.generateMonthlyPdfSlip(
          month: DateTime(2026, 11, 1),
        );

        expect(pdfBytes, isNotEmpty);
        expect(pdfBytes.lengthInBytes, greaterThan(1000));
      },
    );

    test(
      'buildWidgetSnapshot computes and syncs real-time OS widget state',
      () async {
        await controller.initialize();
        await controller.saveBaseline(
          monthlyTakeHome: 120000,
          fixedCommitments: 50000,
          freeHoursPerWeek: 10,
        );

        final loggedTime = DateTime(2026, 6, 1, 12, 0);
        await controller.logUrge(
          title: 'Sony A7 IV Camera',
          price: 240000,
          usageFrequency: UsageFrequency.weekends,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.hobbyRecreational,
          now: loggedTime,
        );

        final snapshot = await controller.syncHomeWidget(now: loggedTime);
        expect(snapshot.nearestUrgeTitle, 'Sony A7 IV Camera');
        expect(snapshot.nearestUrgeVerdict, 'FANTASY SELF');
        expect(snapshot.nearestUrgePrice, 240000.0);
        expect(snapshot.nearestUrgeLockTimeRemaining, isNotNull);
        expect(snapshot.lockScreenSummary, contains('Freedom Days Won'));
        expect(snapshot.activeVaultCount, 1);
        expect(snapshot.activeUrgeCounters.length, 1);
        expect(snapshot.activeUrgeCounters.first.title, 'Sony A7 IV Camera');
        expect(snapshot.activeUrgeCounters.first.count, 0);
        expect(controller.lastWidgetSnapshot, isNotNull);

        await controller.incrementCraving(snapshot.activeUrgeCounters.first.id);
        await controller.refreshFromStorage(now: loggedTime);
        expect(
          controller.lastWidgetSnapshot?.activeUrgeCounters.first.count,
          1,
        );
      },
    );

    test(
      'Pro licensing: starts as Free Pilot with activeVaultLimit = 5',
      () async {
        await controller.initialize();
        expect(controller.isPro, isFalse);
        expect(controller.activeVaultLimit, 5);
        expect(controller.isVaultLimitReached, isFalse);
      },
    );

    test(
      'Pro licensing: unlockProLifetime unlocks Pro status and lifts limit',
      () async {
        await controller.initialize();
        expect(controller.isPro, isFalse);

        final success = await controller.unlockProLifetime();
        expect(success, isTrue);
        expect(controller.isPro, isTrue);
        expect(controller.activeVaultLimit, greaterThan(1000));
        expect(controller.proReceiptToken, isNotNull);
      },
    );

    test(
      'Pro licensing: restoreProPurchases updates Pro state when found',
      () async {
        await controller.initialize();
        expect(controller.isPro, isFalse);

        mockLicensing.restoreShouldSucceed = true;
        final result = await controller.restoreProPurchases();
        expect(result.isRestored, isTrue);
        expect(controller.isPro, isTrue);
        expect(controller.proReceiptToken, contains('MOCK-RESTORED-RECEIPT'));
      },
    );

    test(
      'Pro licensing: Free Pilot limits active vaults to 5; Pro removes limit',
      () async {
        await controller.initialize();
        await controller.saveBaseline(
          monthlyTakeHome: 120000,
          fixedCommitments: 50000,
          freeHoursPerWeek: 10,
        );

        // Log 5 urges
        for (int i = 1; i <= 5; i++) {
          await controller.logUrge(
            title: 'Urge Item $i',
            price: 5000.0 * i,
            usageFrequency: UsageFrequency.weekends,
            paymentMode: PaymentMode.cashUpi,
            category: UrgeCategory.gadgetsElectronics,
          );
        }

        expect(controller.activeVaults.length, 5);
        expect(controller.isVaultLimitReached, isTrue);

        // 6th urge fails on Free Pilot
        expect(
          () => controller.logUrge(
            title: 'Urge Item 6',
            price: 25000,
            usageFrequency: UsageFrequency.weekends,
            paymentMode: PaymentMode.cashUpi,
            category: UrgeCategory.gadgetsElectronics,
          ),
          throwsStateError,
        );

        // Upgrade to Pro
        await controller.unlockProLifetime();
        expect(controller.isPro, isTrue);
        expect(controller.isVaultLimitReached, isFalse);

        // 6th urge now succeeds on Pro
        final urge6 = await controller.logUrge(
          title: 'Urge Item 6',
          price: 25000,
          usageFrequency: UsageFrequency.weekends,
          paymentMode: PaymentMode.cashUpi,
          category: UrgeCategory.gadgetsElectronics,
        );
        expect(urge6.title, 'Urge Item 6');
        expect(controller.activeVaults.length, 6);
      },
    );

    test(
      'persists daily check-in preferences across controller re-init',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final notifService = LocalNotificationScheduleService(
          preferences: prefs,
        );

        final ctrl1 = TidnbController(
          repository: mockRepo,
          licensingService: mockLicensing,
          notificationService: notifService,
        );
        await ctrl1.initialize();
        await ctrl1.toggleDailyCheckIn(false);
        await ctrl1.setCheckInTime(hour: 20, minute: 45);
        ctrl1.dispose();

        final ctrl2 = TidnbController(
          repository: mockRepo,
          licensingService: mockLicensing,
          notificationService: LocalNotificationScheduleService(
            preferences: prefs,
          ),
        );
        await ctrl2.initialize();
        expect(ctrl2.dailyCheckInEnabled, isFalse);
        expect(ctrl2.checkInHour, 20);
        expect(ctrl2.checkInMinute, 45);
        ctrl2.dispose();
      },
    );

    test('defers OS notification sync until onboarding baseline completes and loads localized Pro price', () async {
      final mockNotif = MockNotificationScheduleService();
      mockLicensing.localizedPrice = 'USD 19.99';
      final ctrl = TidnbController(
        repository: mockRepo,
        licensingService: mockLicensing,
        notificationService: mockNotif,
      );

      await ctrl.initialize();
      await Future<void>.delayed(Duration.zero);
      expect(mockNotif.syncCalls, 0);
      expect(ctrl.proPriceLabel, 'USD 19.99');

      await ctrl.saveBaseline(
        monthlyTakeHome: 120000,
        fixedCommitments: 40000,
        freeHoursPerWeek: 10,
      );
      expect(mockNotif.syncCalls, 1);
      expect(mockNotif.lastRequestPermissionIfNeeded, isTrue);
      ctrl.dispose();
    });

    test('cold-start initialize syncs passively without prompting and reconciles denied OS permission', () async {
      await mockRepo.saveBaseline(
        UserBaseline(
          monthlyTakeHome: 120000,
          fixedCommitments: 40000,
          freeHoursPerWeek: 10,
          updatedAt: DateTime(2026, 6, 1),
        ),
      );
      final deniedNotif = MockNotificationScheduleService(
        enabled: true,
        permissionGranted: false,
      );
      final ctrl = TidnbController(
        repository: mockRepo,
        licensingService: mockLicensing,
        notificationService: deniedNotif,
      );

      await ctrl.initialize();
      await Future<void>.delayed(Duration.zero);

      expect(deniedNotif.lastRequestPermissionIfNeeded, isFalse);
      expect(ctrl.dailyCheckInEnabled, isFalse);
      expect(deniedNotif.enabled, isFalse);
      ctrl.dispose();
    });

    test('toggleDailyCheckIn and setCheckInTime revert state and return false on service error', () async {
      final ctrl = TidnbController(
        repository: mockRepo,
        licensingService: mockLicensing,
        notificationService: _ThrowingNotificationScheduleService(),
      );
      await ctrl.initialize();

      expect(ctrl.dailyCheckInEnabled, isTrue);
      final toggled = await ctrl.toggleDailyCheckIn(false);
      expect(toggled, isFalse);
      expect(ctrl.dailyCheckInEnabled, isTrue);

      final timeUpdated = await ctrl.setCheckInTime(hour: 19, minute: 15);
      expect(timeUpdated, isFalse);
      expect(ctrl.checkInHour, 21);
      expect(ctrl.checkInMinute, 30);
      ctrl.dispose();
    });

    test(
      'drains queued widget increments during cold-start initialize()',
      () async {
        await mockRepo.saveBaseline(
          UserBaseline(
            monthlyTakeHome: 120000,
            fixedCommitments: 40000,
            freeHoursPerWeek: 10,
            updatedAt: DateTime(2026, 6, 1),
          ),
        );
        await mockRepo.insertUrge(
          UrgeItem(
            id: 'urge_cold_1',
            title: 'Camera Lens',
            price: 45000,
            usageFrequency: UsageFrequency.weekends,
            paymentMode: PaymentMode.cashUpi,
            category: UrgeCategory.hobbyRecreational,
            verdict: VerdictStamp.dustCollector,
            status: UrgeStatus.activeVault,
            createdAt: DateTime(2026, 6, 1, 12),
            unlockAt: DateTime(2026, 7, 1, 12),
          ),
        );

        final fakeWidget = _QueuedIncrementHomeWidgetService(['urge_cold_1']);
        final ctrl = TidnbController(
          repository: mockRepo,
          licensingService: mockLicensing,
          notificationService: MockNotificationScheduleService(),
          widgetService: fakeWidget,
        );

        await ctrl.initialize(now: DateTime(2026, 6, 2, 12));
        expect(ctrl.activeVaults.first.cravingsResistedCount, 1);
        expect(ctrl.lastWidgetSnapshot?.activeUrgeCounters.first.count, 1);
        ctrl.dispose();
      },
    );
  });
}

class _ThrowingNotificationScheduleService
    implements NotificationScheduleService {
  @override
  Future<NotificationScheduleConfig> loadSchedule() async =>
      const NotificationScheduleConfig(enabled: true, hour: 21, minute: 30);

  @override
  Future<bool> saveAndSyncSchedule({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    throw StateError('Notification storage unavailable');
  }

  @override
  Future<bool> syncOsSchedule({
    required bool enabled,
    required int hour,
    required int minute,
    bool requestPermissionIfNeeded = true,
  }) async {
    throw StateError('Notification channel unavailable');
  }
}

class _QueuedIncrementHomeWidgetService extends HomeWidgetService {
  _QueuedIncrementHomeWidgetService(this._queuedIds);

  final List<String> _queuedIds;
  bool _drained = false;

  @override
  Future<List<String>> consumePendingIncrements() async {
    if (_drained) return const [];
    _drained = true;
    return _queuedIds;
  }

  @override
  Future<void> syncSnapshot(WidgetSnapshot snapshot) async {}
}
