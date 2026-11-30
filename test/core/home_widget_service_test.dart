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

      final data = snapshot.toWidgetDataMap();
      expect(data['headline_freedom_days'], '+7.8D');
      expect(data['headline_saved_amount'], '₹42,500 SAVED');
      expect(data['restraint_streak_label'], '🔥 14-DAY STREAK');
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
      expect(saveCalls.length, greaterThanOrEqualTo(8));
      final updateCalls = calls.where((c) => c.method == 'updateWidget');
      expect(updateCalls.length, 2);
    });
  });
}
