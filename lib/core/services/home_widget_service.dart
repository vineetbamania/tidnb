import 'dart:convert';

import 'package:home_widget/home_widget.dart';

import '../utils/currency_formatter.dart';

/// Lightweight item entry rendered in the scrollable Home Screen Urge Counter widget.
class WidgetUrgeCounterEntry {
  const WidgetUrgeCounterEntry({
    required this.id,
    required this.title,
    required this.count,
  });

  final String id;
  final String title;
  final int count;

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'count': count};
}

/// Data payload snapshot formatted for OS Home & Lock Screen Widgets (Screen 7).
class WidgetSnapshot {
  const WidgetSnapshot({
    required this.totalSavedMonth,
    required this.freedomDaysWon,
    required this.restraintStreakDays,
    this.activeVaultCount = 0,
    this.activeUrgeCounters = const [],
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

  /// Count of currently active cooling-off vaults.
  final int activeVaultCount;

  /// All active cooling-off urges rendered in the scrollable Urge Counter widget.
  final List<WidgetUrgeCounterEntry> activeUrgeCounters;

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

  String get formattedVaultStatus =>
      activeVaultCount > 0 ? '$activeVaultCount LOCKED' : 'ALL CLEAR';

  /// Serializes keys directly into App Group (iOS) and SharedPreferences (Android).
  Map<String, String> toWidgetDataMap() {
    final urgePrice = nearestUrgePrice;
    return {
      'headline_freedom_days': formattedFreedomDays,
      'headline_saved_amount': formattedSavedAmount,
      'restraint_streak_label': formattedStreak,
      'active_vault_count': '$activeVaultCount',
      'vault_status_label': formattedVaultStatus,
      'active_urges_json': jsonEncode(
        activeUrgeCounters.map((e) => e.toJson()).toList(),
      ),
      'vault_title': nearestUrgeTitle ?? 'VAULT CLEAR',
      'vault_verdict': nearestUrgeVerdict != null
          ? '[/// $nearestUrgeVerdict ///]'
          : '[/// ZERO LOCKS ///]',
      'vault_price': urgePrice != null
          ? CurrencyFormatter.formatExact(urgePrice)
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
      await HomeWidget.updateWidget(
        name: 'TidnbUrgeCounterWidgetProvider',
        androidName: 'TidnbUrgeCounterWidgetProvider',
        iOSName: 'TidnbUrgeCounterWidget',
      );
    } catch (_) {
      // Ignored for headless tests or platforms without native widget engine
    }
  }

  /// Drains queued increment IDs recorded by interactive iOS WidgetKit AppIntents
  /// without discarding new taps appended concurrently during the async boundary.
  Future<List<String>> consumePendingIncrements() async {
    try {
      await HomeWidget.setAppGroupId(appGroupId);
      final raw = await HomeWidget.getWidgetData<String>(
        'pending_widget_increments',
      );
      if (raw == null || raw.isEmpty || raw == '[]') return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];

      final consumedTokens = decoded.whereType<String>().toList();
      if (consumedTokens.isEmpty) return const [];

      final consumedSet = consumedTokens.toSet();
      final latestRaw = await HomeWidget.getWidgetData<String>(
        'pending_widget_increments',
      );
      var remaining = <String>[];
      if (latestRaw != null && latestRaw.isNotEmpty && latestRaw != '[]') {
        final latestDecoded = jsonDecode(latestRaw);
        if (latestDecoded is List) {
          remaining = latestDecoded
              .whereType<String>()
              .where((entry) => !consumedSet.contains(entry))
              .toList();
        }
      }
      await HomeWidget.saveWidgetData<String>(
        'pending_widget_increments',
        remaining.isEmpty ? '[]' : jsonEncode(remaining),
      );

      return consumedTokens
          .map((token) {
            final separator = token.indexOf('::');
            return separator > 0 ? token.substring(0, separator) : token;
          })
          .where((id) => id.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

/// No-op mock home widget service for deterministic headless widget tests.
class MockHomeWidgetService extends HomeWidgetService {
  const MockHomeWidgetService({this.pendingIncrements = const []});

  final List<String> pendingIncrements;

  @override
  Future<void> syncSnapshot(WidgetSnapshot snapshot) async {}

  @override
  Future<List<String>> consumePendingIncrements() async => pendingIncrements;
}
