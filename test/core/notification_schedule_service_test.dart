import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tidnb/core/services/notification_schedule_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.tidnb.tidnb/notifications');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          calls.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('loads defaults when preferences are empty', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = LocalNotificationScheduleService(
      preferences: prefs,
      channel: channel,
    );

    final config = await service.loadSchedule();
    expect(config.enabled, isTrue);
    expect(config.hour, 21);
    expect(config.minute, 30);
  });

  test(
    'persists schedule and invokes scheduleDailyCheckIn when enabled',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final service = LocalNotificationScheduleService(
        preferences: prefs,
        channel: channel,
      );

      await service.saveAndSyncSchedule(enabled: true, hour: 22, minute: 15);

      final reloaded = await service.loadSchedule();
      expect(reloaded.enabled, isTrue);
      expect(reloaded.hour, 22);
      expect(reloaded.minute, 15);

      expect(calls.length, 1);
      expect(calls.first.method, 'scheduleDailyCheckIn');
      expect(calls.first.arguments, {'hour': 22, 'minute': 15});
    },
  );

  test('persists disabled state and invokes cancelDailyCheckIn', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = LocalNotificationScheduleService(
      preferences: prefs,
      channel: channel,
    );

    await service.saveAndSyncSchedule(enabled: false, hour: 99, minute: -5);

    final reloaded = await service.loadSchedule();
    expect(reloaded.enabled, isFalse);
    expect(reloaded.hour, 23);
    expect(reloaded.minute, 0);

    expect(calls.length, 1);
    expect(calls.first.method, 'cancelDailyCheckIn');
  });

  test('syncOsSchedule forwards requestPermission: false during passive startup sync', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = LocalNotificationScheduleService(
      preferences: prefs,
      channel: channel,
    );

    await service.syncOsSchedule(
      enabled: true,
      hour: 21,
      minute: 30,
      requestPermissionIfNeeded: false,
    );

    expect(calls.length, 1);
    expect(calls.first.method, 'scheduleDailyCheckIn');
    expect(calls.first.arguments, {
      'hour': 21,
      'minute': 30,
      'requestPermission': false,
    });
  });
}
