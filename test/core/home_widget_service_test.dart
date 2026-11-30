import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tidnb/core/services/home_widget_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HomeWidgetService & WidgetSnapshot Tests', () {
    test('formats snapshot metrics into brutalist widget keys', () {
      final snapshot = WidgetSnapshot(
        totalSavedMonth: 42500,
        freedomDaysWon: 7.8,
        restraintStreakDays: 14,
        activeVaultCount: 2,
        activeUrgeCounters: const [
          WidgetUrgeCounterEntry(
            id: 'u1',
            title: 'Sony A7 IV Camera',
            count: 4,
          ),
          WidgetUrgeCounterEntry(id: 'u2', title: 'Mechanical Watch', count: 1),
        ],
        nearestUrgeTitle: 'Sony A7 IV Camera',
        nearestUrgeVerdict: 'EMI TRAP',
        nearestUrgePrice: 249990,
        nearestUrgeLockTimeRemaining: '28D 14H LEFT',
        nearestUrgeResistedCount: 4,
        lockScreenSummary: '+7.8 Freedom Days Won • Next unlock in 28D',
        lastSyncTimestamp: DateTime(2026, 6, 1, 12, 0),
      );

      expect(snapshot.formattedSavedAmount, '₹42,500 SAVED');
      expect(snapshot.formattedFreedomDays, '+7.8D');
      expect(snapshot.formattedStreak, '🔥 14-DAY STREAK');
      expect(snapshot.formattedVaultStatus, '2 LOCKED');

      final data = snapshot.toWidgetDataMap();
      expect(data['headline_freedom_days'], '+7.8D');
      expect(data['headline_saved_amount'], '₹42,500 SAVED');
      expect(data['restraint_streak_label'], '🔥 14-DAY STREAK');
      expect(data['active_vault_count'], '2');
      expect(data['vault_status_label'], '2 LOCKED');
      final decodedUrges = jsonDecode(data['active_urges_json']!) as List;
      expect(decodedUrges.length, 2);
      expect(decodedUrges[0], {
        'id': 'u1',
        'title': 'Sony A7 IV Camera',
        'count': 4,
      });
      expect(data['vault_title'], 'Sony A7 IV Camera');
      expect(data['vault_verdict'], '[/// EMI TRAP ///]');
      expect(data['vault_price'], '₹2,49,990');
      expect(data['vault_countdown'], '28D 14H LEFT');
      expect(data['vault_resisted_count'], '⚡ 4 cravings resisted');
      expect(
        data['lock_screen_summary'],
        '+7.8 Freedom Days Won • Next unlock in 28D',
      );
      expect(data['deep_link_url'], 'tidnb://log_urge');
    });

    test('formats fallback data when active vault is clear', () {
      final emptySnapshot = WidgetSnapshot(
        totalSavedMonth: 0,
        freedomDaysWon: 0,
        restraintStreakDays: 0,
        lockScreenSummary: '+0.0 Freedom Days Won • Vault clear',
        lastSyncTimestamp: DateTime(2026, 6, 1, 12, 0),
      );

      final data = emptySnapshot.toWidgetDataMap();
      expect(data['active_vault_count'], '0');
      expect(data['vault_status_label'], 'ALL CLEAR');
      expect(data['active_urges_json'], '[]');
      expect(data['vault_title'], 'VAULT CLEAR');
      expect(data['vault_verdict'], '[/// ZERO LOCKS ///]');
      expect(data['vault_countdown'], 'ALL CLEAR');
      expect(data['vault_resisted_count'], '⚡ 0 cravings resisted');
    });

    test('formatRemainingTime formats countdown intervals accurately', () {
      final now = DateTime(2026, 6, 1, 12, 0);

      // Unlocked / expired
      expect(
        WidgetSnapshot.formatRemainingTime(DateTime(2026, 6, 1, 11, 0), now),
        'UNLOCKED',
      );
      expect(
        WidgetSnapshot.formatRemainingTime(DateTime(2026, 6, 1, 12, 0), now),
        'UNLOCKED',
      );

      // Days and hours left
      expect(
        WidgetSnapshot.formatRemainingTime(DateTime(2026, 6, 15, 18, 0), now),
        '14D 6H LEFT',
      );

      // Hours and minutes left
      expect(
        WidgetSnapshot.formatRemainingTime(DateTime(2026, 6, 1, 16, 45), now),
        '4H 45M LEFT',
      );

      // Minutes left
      expect(
        WidgetSnapshot.formatRemainingTime(DateTime(2026, 6, 1, 12, 35), now),
        '35M LEFT',
      );
    });

    test('syncSnapshot writes keys and triggers widget updates via platform channel', () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('home_widget'), (
            MethodCall methodCall,
          ) async {
            calls.add(methodCall);
            return true;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(const MethodChannel('home_widget'), null);
      });

      const service = HomeWidgetService();
      final snapshot = WidgetSnapshot(
        totalSavedMonth: 10000,
        freedomDaysWon: 2.0,
        restraintStreakDays: 5,
        lockScreenSummary: '+2.0 Freedom Days Won • Vault clear',
        lastSyncTimestamp: DateTime(2026, 6, 1),
      );

      await service.syncSnapshot(snapshot);

      expect(calls, isNotEmpty);
      final setAppGroupCalls = calls.where((c) => c.method == 'setAppGroupId');
      expect(setAppGroupCalls, isNotEmpty);
      final saveCalls = calls.where((c) => c.method == 'saveWidgetData');
      expect(saveCalls.length, greaterThanOrEqualTo(11));
      final updateCalls = calls.where((c) => c.method == 'updateWidget');
      expect(updateCalls.length, 3);
    });

    test(
      'consumePendingIncrements drains queued IDs and resets storage',
      () async {
        final calls = <MethodCall>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(const MethodChannel('home_widget'), (
              MethodCall methodCall,
            ) async {
              calls.add(methodCall);
              if (methodCall.method == 'getWidgetData') {
                return '["urge_1","urge_2"]';
              }
              return true;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(
                const MethodChannel('home_widget'),
                null,
              );
        });

        const service = HomeWidgetService();
        final ids = await service.consumePendingIncrements();
        expect(ids, ['urge_1', 'urge_2']);
        final resetCall = calls.firstWhere((c) => c.method == 'saveWidgetData');
        expect((resetCall.arguments as Map)['data'], '[]');
      },
    );

    test('consumePendingIncrements parses nonce tokens and preserves concurrent taps', () async {
      final calls = <MethodCall>[];
      var getCount = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('home_widget'), (
            MethodCall methodCall,
          ) async {
            calls.add(methodCall);
            if (methodCall.method == 'getWidgetData') {
              getCount++;
              if (getCount == 1) {
                return '["urge_1::n1"]';
              }
              return '["urge_1::n1","urge_2::n2"]';
            }
            return true;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(const MethodChannel('home_widget'), null);
      });

      const service = HomeWidgetService();
      final ids = await service.consumePendingIncrements();
      expect(ids, ['urge_1']);
      final saveCall = calls.firstWhere((c) => c.method == 'saveWidgetData');
      expect((saveCall.arguments as Map)['data'], '["urge_2::n2"]');
    });
  });
}
