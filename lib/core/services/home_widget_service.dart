import 'package:home_widget/home_widget.dart';

import '../utils/currency_formatter.dart';

/// Data payload snapshot formatted for OS Home & Lock Screen Widgets (Screen 7).
class WidgetSnapshot {
  const WidgetSnapshot({
    required this.totalSavedMonth,
    required this.freedomDaysWon,
    required this.restraintStreakDays,
    this.nearestUrgeTitle,
    this.nearestUrgeVerdict,
    this.nearestUrgePrice,
    this.nearestUrgeLockTimeRemaining,
    this.nearestUrgeResistedCount = 0,
    required this.lockScreenSummary,
    required this.lastSyncTimestamp,
  });

  /// Monthly unspent principal resisted from impulses.
  final double totalSavedMonth;

  /// Converted Freedom Days won ($D_{free} = S / R_{day}$).
  final double freedomDaysWon;

  /// Restraint check-in streak count.
  final int restraintStreakDays;

  /// Nearest active cooling-off urge title.
  final String? nearestUrgeTitle;

  /// Single verdict stamp of nearest urge (e.g. EMI TRAP, DUST COLLECTOR).
  final String? nearestUrgeVerdict;

  /// Listed price of nearest urge.
  final double? nearestUrgePrice;

  /// Formatted countdown (e.g. "28D 14H LEFT" or "UNLOCKED").
  final String? nearestUrgeLockTimeRemaining;

  /// Resisted craving pulse count on the nearest urge.
  final int nearestUrgeResistedCount;

  /// Compact single-line summary for iOS Lock Screen complication.
  final String lockScreenSummary;

  /// Timestamp when snapshot was computed.
  final DateTime lastSyncTimestamp;

  String get formattedSavedAmount =>
      '${CurrencyFormatter.formatCompact(totalSavedMonth)} SAVED';

  String get formattedFreedomDays => '+${freedomDaysWon.toStringAsFixed(1)}D';

  String get formattedStreak => '🔥 $restraintStreakDays-DAY STREAK';

  /// Serializes keys directly into App Group (iOS) and SharedPreferences (Android).
  Map<String, String> toWidgetDataMap() {
    return {
      'headline_freedom_days': formattedFreedomDays,
      'headline_saved_amount': formattedSavedAmount,
      'restraint_streak_label': formattedStreak,
      'vault_title': nearestUrgeTitle ?? 'VAULT CLEAR',
      'vault_verdict': nearestUrgeVerdict != null
          ? '[/// $nearestUrgeVerdict ///]'
          : '[/// ZERO LOCKS ///]',
      'vault_price': nearestUrgePrice != null
          ? CurrencyFormatter.formatExact(nearestUrgePrice!)
          : '₹0',
      'vault_countdown': nearestUrgeLockTimeRemaining ?? 'ALL CLEAR',
      'vault_resisted_count': nearestUrgeTitle != null
          ? '⚡ $nearestUrgeResistedCount cravings resisted'
          : '⚡ 0 cravings resisted',
      'lock_screen_summary': lockScreenSummary,
      'deep_link_url': 'tidnb://log_urge',
    };
  }

  /// Calculates human-readable cooling-off countdown string.
  static String formatRemainingTime(DateTime unlockAt, DateTime now) {
    if (now.isAfter(unlockAt) || now.isAtSameMomentAs(unlockAt)) {
      return 'UNLOCKED';
    }
    final diff = unlockAt.difference(now);
    if (diff.inDays > 0) {
      final hours = diff.inHours % 24;
      return '${diff.inDays}D ${hours}H LEFT';
    } else if (diff.inHours > 0) {
      final minutes = diff.inMinutes % 60;
      return '${diff.inHours}H ${minutes}M LEFT';
    } else {
      return '${diff.inMinutes}M LEFT';
    }
  }
}

/// Service syncing real-time state with iOS WidgetKit and Android AppWidget.
class HomeWidgetService {
  const HomeWidgetService({this.appGroupId = 'group.com.tidnb.tidnb'});

  final String appGroupId;

  /// Writes snapshot keys into native widget storage and requests reload.
  Future<void> syncSnapshot(WidgetSnapshot snapshot) async {
    try {
      await HomeWidget.setAppGroupId(appGroupId);
      final data = snapshot.toWidgetDataMap();
      for (final entry in data.entries) {
        await HomeWidget.saveWidgetData<String>(entry.key, entry.value);
      }
      await HomeWidget.updateWidget(
        name: 'TidnbSmallWidgetProvider',
        androidName: 'TidnbSmallWidgetProvider',
        iOSName: 'TidnbSmallWidget',
      );
      await HomeWidget.updateWidget(
        name: 'TidnbMediumWidgetProvider',
        androidName: 'TidnbMediumWidgetProvider',
        iOSName: 'TidnbMediumWidget',
      );
    } catch (_) {
      // Ignored for headless tests or platforms without native widget engine
    }
  }
}
