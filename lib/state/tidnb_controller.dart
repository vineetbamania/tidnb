import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../core/services/home_widget_service.dart';
import '../core/services/notification_schedule_service.dart';
import '../core/services/pdf_slip_generator.dart';
import '../core/services/pro_licensing_service.dart';
import '../data/repositories/tidnb_repository.dart';
import '../domain/engine/tidnb_engine.dart';
import '../domain/models/ghost_portfolio.dart';
import '../domain/models/urge_item.dart';
import '../domain/models/user_baseline.dart';

/// Application state controller linking the deterministic engine and SQLite
/// repository to the 3-surface UI and OS Home/Lock screen widgets.
class TidnbController extends ChangeNotifier {
  TidnbController({
    TidnbRepository? repository,
    TidnbEngine? engine,
    HomeWidgetService? widgetService,
    ProLicensingService? licensingService,
    NotificationScheduleService? notificationService,
  }) : _repository = repository ?? TidnbRepository(),
       _engine = engine ?? const TidnbEngine(),
       _widgetService = widgetService ?? const HomeWidgetService(),
       _licensingService = licensingService ?? LocalProLicensingService(),
       _notificationService =
           notificationService ?? LocalNotificationScheduleService();

  final TidnbRepository _repository;
  final TidnbEngine _engine;
  final HomeWidgetService _widgetService;
  final ProLicensingService _licensingService;
  final NotificationScheduleService _notificationService;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  UserBaseline? _baseline;
  UserBaseline? get baseline => _baseline;

  List<UrgeItem> _activeVaults = const [];
  List<UrgeItem> get activeVaults => _activeVaults;

  List<UrgeItem> _allUrges = const [];
  List<UrgeItem> get allUrges => _allUrges;

  double _savedThisMonth = 0.0;
  double get savedThisMonth => _savedThisMonth;

  GhostPortfolioSummary? _ghostPortfolio;
  GhostPortfolioSummary? get ghostPortfolio => _ghostPortfolio;

  ImpulseInsights? _insights;
  ImpulseInsights? get insights => _insights;

  WidgetSnapshot? _lastWidgetSnapshot;
  WidgetSnapshot? get lastWidgetSnapshot => _lastWidgetSnapshot;

  /// Surface 1 Hero Metric toggle: `false` = Total Saved This Month,
  /// `true` = Freedom Days Earned.
  bool _showFreedomDays = false;
  bool get showFreedomDays => _showFreedomDays;

  double get freedomDaysThisMonth =>
      _baseline?.freedomDaysFor(_savedThisMonth) ?? 0.0;

  /// Clock tampering monotonicity guard (§10)
  bool _isClockTampered = false;
  bool get isClockTampered => _isClockTampered;

  /// Daily restraint check-in notification preferences (Rule 14)
  bool _dailyCheckInEnabled = true;
  bool get dailyCheckInEnabled => _dailyCheckInEnabled;

  int _checkInHour = 21;
  int get checkInHour => _checkInHour;

  int _checkInMinute = 30;
  int get checkInMinute => _checkInMinute;

  /// Pro Lifetime Licensing (Module 8)
  bool _isPro = false;
  bool get isPro => _isPro;

  String? _proReceiptToken;
  String? get proReceiptToken => _proReceiptToken;

  String? _proPriceLabel;
  String get proPriceLabel => _proPriceLabel ?? '₹1,999';

  /// Active vault concurrent limit: 5 for Free Pilot, unlimited for Pro Lifetime.
  int get activeVaultLimit => _isPro ? 999999 : 5;
  bool get isVaultLimitReached => !_isPro && _activeVaults.length >= 5;

  Future<bool> toggleDailyCheckIn(bool enabled) async {
    final previous = _dailyCheckInEnabled;
    _dailyCheckInEnabled = enabled;
    notifyListeners();
    try {
      final authorized = await _notificationService.saveAndSyncSchedule(
        enabled: _dailyCheckInEnabled,
        hour: _checkInHour,
        minute: _checkInMinute,
      );
      if (enabled && !authorized) {
        _dailyCheckInEnabled = false;
        notifyListeners();
      }
      return authorized;
    } catch (_) {
      _dailyCheckInEnabled = previous;
      notifyListeners();
      return false;
    }
  }

  Future<bool> setCheckInTime({required int hour, required int minute}) async {
    final previousHour = _checkInHour;
    final previousMinute = _checkInMinute;
    final previousEnabled = _dailyCheckInEnabled;
    _checkInHour = hour.clamp(0, 23);
    _checkInMinute = minute.clamp(0, 59);
    notifyListeners();
    try {
      final authorized = await _notificationService.saveAndSyncSchedule(
        enabled: _dailyCheckInEnabled,
        hour: _checkInHour,
        minute: _checkInMinute,
      );
      if (_dailyCheckInEnabled && !authorized) {
        _dailyCheckInEnabled = false;
        notifyListeners();
      }
      return authorized;
    } catch (_) {
      _checkInHour = previousHour;
      _checkInMinute = previousMinute;
      _dailyCheckInEnabled = previousEnabled;
      notifyListeners();
      return false;
    }
  }

  Future<void> _syncStartupNotificationSchedule({
    required bool requestPermission,
  }) async {
    try {
      final authorized = await _notificationService.syncOsSchedule(
        enabled: _dailyCheckInEnabled,
        hour: _checkInHour,
        minute: _checkInMinute,
        requestPermissionIfNeeded: requestPermission,
      );
      if (_dailyCheckInEnabled && !authorized) {
        _dailyCheckInEnabled = false;
        await _notificationService.saveAndSyncSchedule(
          enabled: false,
          hour: _checkInHour,
          minute: _checkInMinute,
        );
        notifyListeners();
      }
    } catch (_) {
      // Non-fatal startup notification sync error.
    }
  }

  Future<void> initialize({DateTime? now}) async {
    _isLoading = true;
    notifyListeners();

    _licensingService.startListening(onProUnlocked: _handleExternalProUnlock);
    _isPro = await _licensingService.isProUnlocked();
    _proReceiptToken = await _licensingService.getCachedReceiptToken();

    final schedule = await _notificationService.loadSchedule();
    _dailyCheckInEnabled = schedule.enabled;
    _checkInHour = schedule.hour;
    _checkInMinute = schedule.minute;

    await _drainPendingWidgetIncrements();
    await _repository.processBehavioralDecay(now: now);
    _baseline = await _repository.getBaseline();
    await _refreshData(now: now);

    // Defer OS notification permission/schedule sync until onboarding baseline exists,
    // and never trigger an unprompted OS permission dialog on passive cold start.
    if (_baseline != null) {
      await _syncStartupNotificationSchedule(requestPermission: false);
    }

    _licensingService
        .fetchLocalizedPrice()
        .then((price) {
          if (price != null && price != _proPriceLabel) {
            _proPriceLabel = price;
            notifyListeners();
          }
        })
        .catchError((_) {});

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveBaseline({
    required double monthlyTakeHome,
    required double fixedCommitments,
    required double freeHoursPerWeek,
  }) async {
    if (!monthlyTakeHome.isFinite || monthlyTakeHome < 0) {
      throw ArgumentError.value(
        monthlyTakeHome,
        'monthlyTakeHome',
        'Must be a finite non-negative amount.',
      );
    }
    if (!fixedCommitments.isFinite || fixedCommitments < 0) {
      throw ArgumentError.value(
        fixedCommitments,
        'fixedCommitments',
        'Must be a finite non-negative amount.',
      );
    }
    if (!freeHoursPerWeek.isFinite ||
        freeHoursPerWeek < 0 ||
        freeHoursPerWeek > 168) {
      throw ArgumentError.value(
        freeHoursPerWeek,
        'freeHoursPerWeek',
        'Must be a finite number between 0 and 168.',
      );
    }

    final updated = UserBaseline(
      monthlyTakeHome: monthlyTakeHome,
      fixedCommitments: fixedCommitments,
      freeHoursPerWeek: freeHoursPerWeek,
      updatedAt: DateTime.now(),
    );
    final wasOnboarding = _baseline == null;
    await _repository.saveBaseline(updated);
    _baseline = updated;
    if (wasOnboarding) {
      await _syncStartupNotificationSchedule(requestPermission: true);
    }
    await _refreshData();
    notifyListeners();
  }

  void toggleHeroMetric() {
    _showFreedomDays = !_showFreedomDays;
    notifyListeners();
  }

  /// Evaluates and saves a new urge into its Cooling-Off Vault.
  Future<UrgeItem> logUrge({
    required String title,
    required double price,
    required UsageFrequency usageFrequency,
    required PaymentMode paymentMode,
    required UrgeCategory category,
    String? sourceUrl,
    DateTime? now,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Must not be empty.');
    }
    if (!price.isFinite || price <= 0) {
      throw ArgumentError.value(
        price,
        'price',
        'Must be a finite positive amount.',
      );
    }

    if (isVaultLimitReached) {
      throw StateError(
        'Active vault limit reached (5/5). Free pilot tier permits up to 5 concurrent cooling-off vaults. Upgrade to Pro for unlimited vaults.',
      );
    }

    final currentBaseline = _baseline;
    if (currentBaseline == null) {
      throw StateError('UserBaseline must be set before logging urges.');
    }

    final timestamp = now ?? DateTime.now();
    final evaluation = _engine.evaluate(
      baseline: currentBaseline,
      title: trimmedTitle,
      price: price,
      usageFrequency: usageFrequency,
      paymentMode: paymentMode,
      category: category,
      recentHistory: _allUrges,
      now: timestamp,
    );

    final item = UrgeItem(
      id: _generateId(timestamp),
      title: trimmedTitle,
      price: price,
      usageFrequency: usageFrequency,
      paymentMode: paymentMode,
      category: category,
      verdict: evaluation.verdict,
      status: UrgeStatus.activeVault,
      createdAt: timestamp,
      unlockAt: evaluation.unlockAt,
      sourceUrl: sourceUrl?.trim().isEmpty == true ? null : sourceUrl?.trim(),
      estimatedCostPerUse: evaluation.estimatedCostPerUse,
      estimatedMonthlyEmi: evaluation.estimatedMonthlyEmi,
      lateNightDampened: evaluation.lateNightDampened,
      repeatPenaltyApplied: evaluation.repeatPenaltyApplied,
    );

    await _repository.insertUrge(item);
    await _refreshData(now: timestamp);
    notifyListeners();
    return item;
  }

  /// "Kill the Urge" — archives purchase into the Graveyard of Bad Decisions
  /// and immediately updates Saved This Month + Freedom Days.
  Future<void> killUrge(String id, {DateTime? now}) async {
    final timestamp = now ?? DateTime.now();
    await _repository.resolveUrge(
      id: id,
      status: UrgeStatus.killed,
      resolvedAt: timestamp,
    );
    await _repository.recordCleanDay(date: timestamp);
    await _refreshData(now: timestamp);
    notifyListeners();
  }

  /// Marks an urge as purchased after cooling-off.
  Future<void> markBought(String id, {DateTime? now}) async {
    if (_isClockTampered) {
      throw StateError(
        'Cannot release urge lock: System clock tampering detected.',
      );
    }
    await _repository.resolveUrge(
      id: id,
      status: UrgeStatus.bought,
      resolvedAt: now ?? DateTime.now(),
    );
    await _refreshData(now: now);
    notifyListeners();
  }

  /// Increments the urge resistance counter when a craving strikes during cooling-off.
  Future<void> incrementCraving(String id, {DateTime? now}) async {
    await _repository.incrementCravingCount(id);
    await _refreshData(now: now);
    notifyListeners();
  }

  /// Records a 9:30 PM "Clean Day" check-in to keep the Restraint Streak alive.
  Future<void> logCleanDay({DateTime? now}) async {
    await _repository.recordCleanDay(date: now);
    await _refreshData(now: now);
    notifyListeners();
  }

  Future<void> _handleExternalProUnlock() async {
    final unlocked = await _licensingService.isProUnlocked();
    if (!unlocked) return;
    _isPro = true;
    _proReceiptToken = await _licensingService.getCachedReceiptToken();
    final snapshot = buildWidgetSnapshot();
    _lastWidgetSnapshot = snapshot;
    _widgetService.syncSnapshot(snapshot).catchError((_) {});
    notifyListeners();
  }

  /// Unlocks TIDNB Pro Lifetime via one-time StoreKit / Google Play purchase.
  Future<bool> unlockProLifetime() async {
    final success = await _licensingService.purchaseProLifetime();
    if (success) {
      _isPro = true;
      _proReceiptToken = await _licensingService.getCachedReceiptToken();
      final snapshot = buildWidgetSnapshot();
      _lastWidgetSnapshot = snapshot;
      _widgetService.syncSnapshot(snapshot).catchError((_) {});
      notifyListeners();
    }
    return success;
  }

  /// Restores previous StoreKit / Google Play purchases from local device receipt cache or store.
  Future<ProRestoreResult> restoreProPurchases() async {
    final result = await _licensingService.restorePurchases();
    if (result.isRestored) {
      _isPro = true;
      _proReceiptToken =
          result.receiptToken ??
          await _licensingService.getCachedReceiptToken();
      final snapshot = buildWidgetSnapshot();
      _lastWidgetSnapshot = snapshot;
      _widgetService.syncSnapshot(snapshot).catchError((_) {});
      notifyListeners();
    }
    return result;
  }

  /// Constructs a deterministic payload snapshot for OS Home and Lock screen widgets.
  WidgetSnapshot buildWidgetSnapshot({DateTime? now}) {
    final timestamp = now ?? DateTime.now();
    final streak = _insights?.restraintStreakDays ?? 0;
    final freedomDays = _baseline?.freedomDaysFor(_savedThisMonth) ?? 0.0;

    UrgeItem? nearest;
    if (_activeVaults.isNotEmpty) {
      final sorted = List<UrgeItem>.from(_activeVaults)
        ..sort((a, b) => a.unlockAt.compareTo(b.unlockAt));
      nearest = sorted.first;
    }

    final countdown = nearest != null
        ? WidgetSnapshot.formatRemainingTime(nearest.unlockAt, timestamp)
        : null;

    final String lockSummary;
    if (nearest != null) {
      final diff = nearest.unlockAt.difference(timestamp);
      final days = diff.inDays > 0 ? '${diff.inDays}D' : '${diff.inHours}H';
      lockSummary =
          '+${freedomDays.toStringAsFixed(1)} Freedom Days Won • Next unlock in $days';
    } else {
      lockSummary =
          '+${freedomDays.toStringAsFixed(1)} Freedom Days Won • Vault clear';
    }

    return WidgetSnapshot(
      totalSavedMonth: _savedThisMonth,
      freedomDaysWon: freedomDays,
      restraintStreakDays: streak,
      activeVaultCount: _activeVaults.length,
      activeUrgeCounters: _activeVaults
          .map(
            (u) => WidgetUrgeCounterEntry(
              id: u.id,
              title: u.title,
              count: u.cravingsResistedCount,
            ),
          )
          .toList(),
      nearestUrgeTitle: nearest?.title,
      nearestUrgeVerdict: nearest?.verdict.stampLabel,
      nearestUrgePrice: nearest?.price,
      nearestUrgeLockTimeRemaining: countdown,
      nearestUrgeResistedCount: nearest?.cravingsResistedCount ?? 0,
      lockScreenSummary: lockSummary,
      lastSyncTimestamp: timestamp,
    );
  }

  Future<void> _drainPendingWidgetIncrements() async {
    final pendingIds = await _widgetService.consumePendingIncrements();
    for (final urgeId in pendingIds) {
      await _repository.incrementCravingCount(urgeId);
    }
  }

  /// Reloads local SQLite state (e.g. after home-screen widget counter taps).
  Future<void> refreshFromStorage({DateTime? now}) async {
    if (_isLoading) return;
    await _drainPendingWidgetIncrements();
    _baseline = await _repository.getBaseline();
    await _refreshData(now: now);
    notifyListeners();
  }

  /// Synchronizes widget data with iOS WidgetKit and Android AppWidget.
  Future<WidgetSnapshot> syncHomeWidget({DateTime? now}) async {
    final snapshot = buildWidgetSnapshot(now: now);
    _lastWidgetSnapshot = snapshot;
    await _widgetService.syncSnapshot(snapshot);
    return snapshot;
  }

  Future<void> _refreshData({DateTime? now}) async {
    final timestamp = now ?? DateTime.now();

    final latestRecorded = await _repository.getLatestRecordedTimestamp();
    if (latestRecorded != null) {
      _isClockTampered = _engine.isClockTampered(
        now: timestamp,
        lastRecordedTimestamp: latestRecorded,
      );
    } else {
      _isClockTampered = false;
    }

    _allUrges = await _repository.getAllUrges();
    _activeVaults = await _repository.getActiveVaultUrges();
    _savedThisMonth = await _repository.getSavedThisMonth(now: timestamp);
    _insights = await _repository.buildImpulseInsights(now: timestamp);

    final currentBaseline = _baseline;
    if (currentBaseline != null) {
      _ghostPortfolio = await _repository.buildMonthlyGhostPortfolio(
        baseline: currentBaseline,
        month: timestamp,
      );
    }

    final snapshot = buildWidgetSnapshot(now: timestamp);
    _lastWidgetSnapshot = snapshot;
    _widgetService.syncSnapshot(snapshot).catchError((_) {});
  }

  String _generateId(DateTime timestamp) {
    final suffix = math.Random().nextInt(999999).toString().padLeft(6, '0');
    return 'urge_${timestamp.microsecondsSinceEpoch}_$suffix';
  }

  /// Exports full unencrypted JSON backup of offline vault.
  Future<String> exportJsonBackup() => _repository.exportJsonBackup();

  /// Exports spreadsheet-ready RFC 4180 CSV ledger of all urges.
  Future<String> exportCsvLedger() => _repository.exportCsvLedger();

  /// Generates brokerage-style Monthly Ghost Portfolio transaction slip PDF.
  Future<Uint8List> generateMonthlyPdfSlip({
    PdfSlipGenerator? generator,
    DateTime? month,
  }) async {
    final gen = generator ?? const PdfSlipGenerator();
    final targetMonth = month ?? DateTime.now();

    final portfolio =
        _ghostPortfolio ??
        await _repository.buildMonthlyGhostPortfolio(
          baseline:
              _baseline ??
              UserBaseline(
                monthlyTakeHome: 0,
                fixedCommitments: 0,
                freeHoursPerWeek: 0,
                updatedAt: targetMonth,
              ),
          month: targetMonth,
        );

    return gen.generate(
      portfolio: portfolio,
      baseline: _baseline,
      generatedAt: targetMonth,
    );
  }

  @override
  void dispose() {
    _licensingService.dispose();
    super.dispose();
  }

  /// Restores vault state from an offline JSON backup dump.
  Future<bool> importJsonBackup(String jsonStr, {DateTime? now}) async {
    final success = await _repository.importJsonBackup(jsonStr);
    if (success) {
      _baseline = await _repository.getBaseline();
      await _refreshData(now: now);
      notifyListeners();
    }
    return success;
  }
}
