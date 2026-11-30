import 'package:flutter_test/flutter_test.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/state/tidnb_controller.dart';

import '../mocks/mock_tidnb_repository.dart';

void main() {
  group('TidnbController State Management', () {
    late MockTidnbRepository mockRepo;
    late TidnbController controller;

    setUp(() {
      mockRepo = MockTidnbRepository();
      controller = TidnbController(repository: mockRepo);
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

    test('updates daily check-in notification preferences', () async {
      expect(controller.dailyCheckInEnabled, isTrue);
      expect(controller.checkInHour, 21);
      expect(controller.checkInMinute, 30);

      controller.toggleDailyCheckIn(false);
      expect(controller.dailyCheckInEnabled, isFalse);

      controller.setCheckInTime(hour: 22, minute: 0);
      expect(controller.checkInHour, 22);
      expect(controller.checkInMinute, 0);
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
        expect(controller.lastWidgetSnapshot, isNotNull);
      },
    );
  });
}
