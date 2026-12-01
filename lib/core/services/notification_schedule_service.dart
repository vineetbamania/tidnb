import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationScheduleConfig {
  const NotificationScheduleConfig({
    required this.enabled,
    required this.hour,
    required this.minute,
  });

  final bool enabled;
  final int hour;
  final int minute;
}

/// Persists daily check-in preferences and schedules local OS reminders.
abstract class NotificationScheduleService {
  Future<NotificationScheduleConfig> loadSchedule();

  Future<bool> saveAndSyncSchedule({
    required bool enabled,
    required int hour,
    required int minute,
  });

  Future<bool> syncOsSchedule({
    required bool enabled,
    required int hour,
    required int minute,
    bool requestPermissionIfNeeded = true,
  });
}

/// Real on-device SharedPreferences + native UNUserNotificationCenter / AlarmManager schedule.
class LocalNotificationScheduleService implements NotificationScheduleService {
  LocalNotificationScheduleService({this.preferences, MethodChannel? channel})
    : _channel =
          channel ?? const MethodChannel('com.tidnb.tidnb/notifications');

  SharedPreferences? preferences;
  final MethodChannel _channel;

  static const String keyEnabled = 'tidnb_daily_checkin_enabled';
  static const String keyHour = 'tidnb_daily_checkin_hour';
  static const String keyMinute = 'tidnb_daily_checkin_minute';

  Future<SharedPreferences?> _getPrefs() async {
    if (preferences != null) return preferences;
    try {
      preferences = await SharedPreferences.getInstance().timeout(
        const Duration(milliseconds: 500),
      );
      return preferences;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<NotificationScheduleConfig> loadSchedule() async {
    final prefs = await _getPrefs();
    final enabled = prefs?.getBool(keyEnabled) ?? true;
    final rawHour = prefs?.getInt(keyHour) ?? 21;
    final rawMinute = prefs?.getInt(keyMinute) ?? 30;
    return NotificationScheduleConfig(
      enabled: enabled,
      hour: rawHour.clamp(0, 23),
      minute: rawMinute.clamp(0, 59),
    );
  }

  @override
  Future<bool> saveAndSyncSchedule({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    final safeHour = hour.clamp(0, 23);
    final safeMinute = minute.clamp(0, 59);
    final prefs = await _getPrefs();
    final authorized = await syncOsSchedule(
      enabled: enabled,
      hour: safeHour,
      minute: safeMinute,
    );
    final persistedEnabled = enabled && authorized;
    await prefs?.setBool(keyEnabled, persistedEnabled);
    await prefs?.setInt(keyHour, safeHour);
    await prefs?.setInt(keyMinute, safeMinute);
    return authorized;
  }

  @override
  Future<bool> syncOsSchedule({
    required bool enabled,
    required int hour,
    required int minute,
    bool requestPermissionIfNeeded = true,
  }) async {
    try {
      if (enabled) {
        final args = <String, Object>{
          'hour': hour.clamp(0, 23),
          'minute': minute.clamp(0, 59),
          if (!requestPermissionIfNeeded) 'requestPermission': false,
        };
        final granted = await _channel.invokeMethod<bool>(
          'scheduleDailyCheckIn',
          args,
        );
        return granted ?? true;
      } else {
        await _channel.invokeMethod<void>('cancelDailyCheckIn');
        return true;
      }
    } catch (_) {
      // Safe no-op in headless widget tests or unsupported desktop hosts.
      return true;
    }
  }
}

/// Deterministic in-memory NotificationScheduleService for unit & widget tests.
class MockNotificationScheduleService implements NotificationScheduleService {
  MockNotificationScheduleService({
    this.enabled = true,
    this.hour = 21,
    this.minute = 30,
    this.permissionGranted = true,
  });

  bool enabled;
  int hour;
  int minute;
  bool permissionGranted;
  int syncCalls = 0;
  bool? lastRequestPermissionIfNeeded;

  @override
  Future<NotificationScheduleConfig> loadSchedule() async {
    return NotificationScheduleConfig(
      enabled: enabled,
      hour: hour,
      minute: minute,
    );
  }

  @override
  Future<bool> saveAndSyncSchedule({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    this.hour = hour.clamp(0, 23);
    this.minute = minute.clamp(0, 59);
    final ok = await syncOsSchedule(
      enabled: enabled,
      hour: this.hour,
      minute: this.minute,
      requestPermissionIfNeeded: enabled,
    );
    this.enabled = enabled && ok;
    return ok;
  }

  @override
  Future<bool> syncOsSchedule({
    required bool enabled,
    required int hour,
    required int minute,
    bool requestPermissionIfNeeded = true,
  }) async {
    syncCalls++;
    if (enabled) {
      lastRequestPermissionIfNeeded = requestPermissionIfNeeded;
    }
    if (enabled && !permissionGranted) return false;
    return true;
  }
}
