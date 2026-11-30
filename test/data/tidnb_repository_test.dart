import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tidnb/data/database/tidnb_database.dart';
import 'package:tidnb/data/repositories/tidnb_repository.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/domain/models/user_baseline.dart';

void main() {
  sqfliteFfiInit();

  late TidnbDatabase db;
  late TidnbRepository repo;

  setUp(() {
    db = TidnbDatabase(
      factory: databaseFactoryFfi,
      dbPath: inMemoryDatabasePath,
    );
    repo = TidnbRepository(database: db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'persists baseline, processes decay, and builds Ghost Portfolio',
    () async {
      final now = DateTime(2026, 11, 30, 12, 0);
      final baseline = UserBaseline(
        monthlyTakeHome: 110000,
        fixedCommitments: 50000,
        freeHoursPerWeek: 8,
        updatedAt: now,
      );
      await repo.saveBaseline(baseline);

      final loadedBaseline = await repo.getBaseline();
      expect(loadedBaseline?.monthlyTakeHome, 110000);

      // Insert 1 expired urge with 2 ignored check-ins (should auto-archive)
      await repo.insertUrge(
        UrgeItem(
          id: 'u1',
          title: 'Carbon Road Bike',
          price: 120000,
          usageFrequency: UsageFrequency.weekends,
          paymentMode: PaymentMode.emi,
          category: UrgeCategory.vehicleUpgrade,
          verdict: VerdictStamp.emiTrap,
          status: UrgeStatus.activeVault,
          createdAt: now.subtract(const Duration(days: 50)),
          unlockAt: now.subtract(const Duration(days: 5)),
          estimatedMonthlyEmi: 10000,
          ignoredCheckins: 2,
        ),
      );

      final archived = await repo.processBehavioralDecay(now: now);
      expect(archived, 1);

      final active = await repo.getActiveVaultUrges();
      expect(active, isEmpty);

      final portfolio = await repo.buildMonthlyGhostPortfolio(
        baseline: baseline,
        month: now,
      );
      expect(portfolio.totalUnspentPrincipal, 120000);
      expect(portfolio.avoidedMonthlyEmi, 10000);
      expect(portfolio.freedomDaysEarned, 24.0);
      expect(portfolio.resistedItems.length, 1);

      await repo.recordCleanDay(date: now.subtract(const Duration(days: 1)));
      await repo.recordCleanDay(date: now);
      final streak = await repo.getRestraintStreak(now: now);
      expect(streak, 2);
    },
  );
}
