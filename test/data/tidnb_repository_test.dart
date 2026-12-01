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

  test('exports RFC 4180 CSV ledger with escaped titles and formula injection protection', () async {
    final now = DateTime(2026, 11, 30, 12, 0);
    await repo.insertUrge(
      UrgeItem(
        id: 'u,csv-1',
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
    await repo.insertUrge(
      UrgeItem(
        id: '=u-inj',
        title: '=CMD("calc")',
        price: 1200,
        usageFrequency: UsageFrequency.daily,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.other,
        verdict: VerdictStamp.legitNeed,
        status: UrgeStatus.killed,
        cravingsResistedCount: 0,
        createdAt: now,
        unlockAt: now.add(const Duration(days: 2)),
      ),
    );

    final csv = await repo.exportCsvLedger();
    expect(
      csv,
      contains('ID,Title,Price,Category,Payment Mode,Frequency,Verdict,Status'),
    );
    expect(csv, contains('"u,csv-1"'));
    expect(csv, contains('"Leica Q3 ""Special Edition"""'));
    expect(csv, contains('450000'));
    expect(csv, contains('"DUST COLLECTOR"'));
    expect(csv, contains('"\'=u-inj"'));
    expect(csv, contains('"\'=CMD(""calc"")"'));
    expect(
      TidnbRepository.sanitizeCsvCell(' +SUM(A1:A2)'),
      equals('"\' +SUM(A1:A2)"'),
    );
    expect(
      TidnbRepository.sanitizeCsvCell('@HYPERLINK'),
      equals('"\'@HYPERLINK"'),
    );
    expect(TidnbRepository.sanitizeCsvCell('-1+1'), equals('"\'-1+1"'));
  });

  test('importJsonBackup returns false on invalid JSON string', () async {
    final ok = await repo.importJsonBackup('not valid json {]');
    expect(ok, isFalse);
  });

  test('importJsonBackup replaces deleted urges atomically and aborts on invalid data', () async {
    final now = DateTime(2026, 11, 30, 12, 0);
    await repo.saveBaseline(
      UserBaseline(
        monthlyTakeHome: 100000,
        fixedCommitments: 40000,
        freeHoursPerWeek: 8,
        updatedAt: now,
      ),
    );
    await repo.insertUrge(
      UrgeItem(
        id: 'old-urge',
        title: 'Old Urge To Remove',
        price: 50000,
        usageFrequency: UsageFrequency.rarely,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.other,
        verdict: VerdictStamp.dustCollector,
        status: UrgeStatus.activeVault,
        createdAt: now,
        unlockAt: now.add(const Duration(days: 30)),
      ),
    );
    await repo.recordCleanDay(date: now);

    // Backup with 0 urges clears prior urges rather than resurrecting old-urge
    final emptyUrgesBackup =
        '''{
        "version": "1.0.0",
        "baseline": {
          "monthly_take_home": 120000,
          "fixed_commitments": 50000,
          "free_hours_per_week": 10,
          "updated_at": "${now.toIso8601String()}"
        },
        "urges": [],
        "clean_days": []
      }''';
    expect(await repo.importJsonBackup(emptyUrgesBackup), isTrue);
    expect(await repo.getAllUrges(), isEmpty);
    expect(await repo.getCleanDayKeys(), isEmpty);
    expect((await repo.getBaseline())?.monthlyTakeHome, 120000);

    // Invalid negative baseline leaves existing DB completely untouched
    final invalidBackup =
        '''{
        "version": "1.0.0",
        "baseline": {
          "monthly_take_home": -500,
          "fixed_commitments": 1000,
          "free_hours_per_week": 8,
          "updated_at": "${now.toIso8601String()}"
        },
        "urges": [],
        "clean_days": []
      }''';
    expect(await repo.importJsonBackup(invalidBackup), isFalse);
    expect((await repo.getBaseline())?.monthlyTakeHome, 120000);

    // Unrealistic >168 weekly free hours is rejected cleanly
    final unrealisticHoursBackup =
        '''{
        "version": "1.0.0",
        "baseline": {
          "monthly_take_home": 120000,
          "fixed_commitments": 50000,
          "free_hours_per_week": 200,
          "updated_at": "${now.toIso8601String()}"
        },
        "urges": [],
        "clean_days": []
      }''';
    expect(await repo.importJsonBackup(unrealisticHoursBackup), isFalse);
    expect((await repo.getBaseline())?.freeHoursPerWeek, 10);
  });

  test('covers resolveUrge, craving/checkin counters, insights, streaks, and savedThisMonth', () async {
    final now = DateTime(2026, 11, 20, 14, 0);
    expect(await repo.getRestraintStreak(now: now), 0);
    expect(await repo.getLatestRecordedTimestamp(), isNull);

    final emptyInsights = await repo.buildImpulseInsights(now: now);
    expect(emptyInsights.totalSurvivedCount, 0);

    await repo.insertUrge(
      UrgeItem(
        id: 'r1',
        title: 'OLED TV',
        price: 150000,
        usageFrequency: UsageFrequency.weekends,
        paymentMode: PaymentMode.emi,
        category: UrgeCategory.gadgetsElectronics,
        verdict: VerdictStamp.emiTrap,
        status: UrgeStatus.activeVault,
        lateNightDampened: true,
        createdAt: now.subtract(const Duration(days: 2)),
        unlockAt: now.add(const Duration(days: 43)),
      ),
    );
    await repo.insertUrge(
      UrgeItem(
        id: 'r2',
        title: 'Sneakers',
        price: 12000,
        usageFrequency: UsageFrequency.rarely,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.fashionLifestyle,
        verdict: VerdictStamp.dustCollector,
        status: UrgeStatus.activeVault,
        createdAt: now.subtract(const Duration(days: 1)),
        unlockAt: now.add(const Duration(days: 29)),
      ),
    );

    await repo.incrementCravingCount('r1');
    await repo.incrementIgnoredCheckin('r2');
    await repo.resolveUrge(
      id: 'r1',
      status: UrgeStatus.killed,
      resolvedAt: now,
    );
    await repo.resolveUrge(
      id: 'r2',
      status: UrgeStatus.bought,
      resolvedAt: now,
    );

    final all = await repo.getAllUrges();
    expect(all.firstWhere((u) => u.id == 'r1').cravingsResistedCount, 1);
    expect(all.firstWhere((u) => u.id == 'r2').ignoredCheckins, 1);
    expect(await repo.getSavedThisMonth(now: now), 150000);

    // Yesterday check-in only: streak still counts as 1 today
    await repo.recordCleanDay(date: now.subtract(const Duration(days: 1)));
    expect(await repo.getRestraintStreak(now: now), 1);

    final insights = await repo.buildImpulseInsights(now: now);
    expect(insights.lateNightSharePercent, 50);
    expect(insights.topCategory, UrgeCategory.gadgetsElectronics);
    expect(insights.topCategoryAmount, 150000);
    expect(insights.totalSurvivedCount, 1);

    final latest = await repo.getLatestRecordedTimestamp();
    expect(latest, isNotNull);
  });

  test(
    'importJsonBackup rejects malformed schemas across all sections',
    () async {
      expect(await repo.importJsonBackup('[1,2,3]'), isFalse);
      expect(await repo.importJsonBackup('{"version":"1.0.0"}'), isFalse);
      expect(
        await repo.importJsonBackup('{"schema_version":0,"urges":[]}'),
        isFalse,
      );
      expect(
        await repo.importJsonBackup('{"schema_version":99,"urges":[]}'),
        isFalse,
      );
      expect(
        await repo.importJsonBackup('{"schema_version":"2","urges":[]}'),
        isFalse,
      );
      expect(await repo.importJsonBackup('{"baseline":"bad"}'), isFalse);
      expect(await repo.importJsonBackup('{"urges":"bad"}'), isFalse);
      expect(await repo.importJsonBackup('{"urges":["bad"]}'), isFalse);
      expect(
        await repo.importJsonBackup(
          '{"urges":[{"id":"x","title":"","price":100,"usage_frequency":"daily","payment_mode":"cashUpi","category":"other","verdict":"legitNeed","status":"active_vault","created_at":"2026-11-01T10:00:00","unlock_at":"2026-11-03T10:00:00"}]}',
        ),
        isFalse,
      );
      expect(await repo.importJsonBackup('{"clean_days":"bad"}'), isFalse);
      expect(await repo.importJsonBackup('{"clean_days":[123]}'), isFalse);
      expect(
        await repo.importJsonBackup('{"clean_days":["not-a-date"]}'),
        isFalse,
      );
      expect(
        await repo.importJsonBackup(
          '{"urges":[{"id":"","title":"Phone","price":100,"usage_frequency":"daily","payment_mode":"cashUpi","category":"other","verdict":"legitNeed","status":"active_vault","created_at":"2026-11-01T10:00:00","unlock_at":"2026-11-03T10:00:00"}]}',
        ),
        isFalse,
      );
      expect(
        await repo.importJsonBackup(
          '{"urges":[{"id":"dup","title":"Phone","price":100,"usage_frequency":"daily","payment_mode":"cashUpi","category":"other","verdict":"legitNeed","status":"active_vault","created_at":"2026-11-01T10:00:00","unlock_at":"2026-11-03T10:00:00"},{"id":"dup","title":"Watch","price":200,"usage_frequency":"daily","payment_mode":"cashUpi","category":"other","verdict":"legitNeed","status":"active_vault","created_at":"2026-11-01T10:00:00","unlock_at":"2026-11-03T10:00:00"}]}',
        ),
        isFalse,
      );
      expect(
        await repo.importJsonBackup(
          '{"urges":[{"id":"bad_dates","title":"Phone","price":100,"usage_frequency":"daily","payment_mode":"cashUpi","category":"other","verdict":"legitNeed","status":"active_vault","created_at":"2026-11-05T10:00:00","unlock_at":"2026-11-03T10:00:00"}]}',
        ),
        isFalse,
      );
      expect(
        await repo.importJsonBackup(
          '{"urges":[{"id":"bad_resolved","title":"Phone","price":100,"usage_frequency":"daily","payment_mode":"cashUpi","category":"other","verdict":"legitNeed","status":"killed","created_at":"2026-11-05T10:00:00","unlock_at":"2026-11-07T10:00:00","resolved_at":"2026-11-01T10:00:00"}]}',
        ),
        isFalse,
      );
      expect(
        await repo.importJsonBackup(
          '{"urges":[{"id":"neg_cpu","title":"Phone","price":100,"usage_frequency":"daily","payment_mode":"cashUpi","category":"other","verdict":"legitNeed","status":"active_vault","created_at":"2026-11-01T10:00:00","unlock_at":"2026-11-03T10:00:00","estimated_cost_per_use":-10}]}',
        ),
        isFalse,
      );
      expect(
        await repo.importJsonBackup(
          '{"urges":[{"id":"neg_emi","title":"Phone","price":100,"usage_frequency":"daily","payment_mode":"cashUpi","category":"other","verdict":"legitNeed","status":"active_vault","created_at":"2026-11-01T10:00:00","unlock_at":"2026-11-03T10:00:00","estimated_monthly_emi":-5}]}',
        ),
        isFalse,
      );
    },
  );
}
