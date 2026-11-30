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

  test('exports and restores full vault JSON backup', () async {
    final now = DateTime(2026, 11, 30, 12, 0);
    final baseline = UserBaseline(
      monthlyTakeHome: 150000,
      fixedCommitments: 60000,
      freeHoursPerWeek: 10,
      updatedAt: now,
    );
    await repo.saveBaseline(baseline);
    await repo.insertUrge(
      UrgeItem(
        id: 'u-json-1',
        title: 'Sony A7 IV',
        price: 240000,
        usageFrequency: UsageFrequency.weekends,
        paymentMode: PaymentMode.emi,
        category: UrgeCategory.gadgetsElectronics,
        verdict: VerdictStamp.emiTrap,
        status: UrgeStatus.killed,
        cravingsResistedCount: 2,
        createdAt: now,
        unlockAt: now.add(const Duration(days: 30)),
      ),
    );
    await repo.recordCleanDay(date: now);

    // 1. Export JSON
    final jsonStr = await repo.exportJsonBackup();
    expect(jsonStr, contains('"version": "1.0.0"'));
    expect(jsonStr, contains('Sony A7 IV'));
    expect(jsonStr, contains('150000'));

    // 2. Clear database by creating new instance and test restore
    final db2 = TidnbDatabase(
      factory: databaseFactoryFfi,
      dbPath: inMemoryDatabasePath,
    );
    final repo2 = TidnbRepository(database: db2);

    final ok = await repo2.importJsonBackup(jsonStr);
    expect(ok, isTrue);

    final restoredBaseline = await repo2.getBaseline();
    expect(restoredBaseline?.monthlyTakeHome, 150000);

    final restoredUrges = await repo2.getAllUrges();
    expect(restoredUrges.length, 1);
    expect(restoredUrges.first.title, 'Sony A7 IV');
    expect(restoredUrges.first.cravingsResistedCount, 2);

    final restoredCleanDays = await repo2.getCleanDayKeys();
    expect(restoredCleanDays.length, 1);

    await db2.close();
  });

  test('exports RFC 4180 CSV ledger with escaped titles', () async {
    final now = DateTime(2026, 11, 30, 12, 0);
    await repo.insertUrge(
      UrgeItem(
        id: 'u-csv-1',
        title: 'Leica Q3 "Special Edition"',
        price: 450000,
        usageFrequency: UsageFrequency.rarely,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.hobbyRecreational,
        verdict: VerdictStamp.dustCollector,
        status: UrgeStatus.killed,
        cravingsResistedCount: 5,
        createdAt: now,
        unlockAt: now.add(const Duration(days: 30)),
      ),
    );

    final csv = await repo.exportCsvLedger();
    expect(
      csv,
      contains('ID,Title,Price,Category,Payment Mode,Frequency,Verdict,Status'),
    );
    expect(csv, contains('"Leica Q3 ""Special Edition"""'));
    expect(csv, contains('450000'));
    expect(csv, contains('DUST COLLECTOR'));
  });

  test('importJsonBackup returns false on invalid JSON string', () async {
    final ok = await repo.importJsonBackup('not valid json {]');
    expect(ok, isFalse);
  });
}
