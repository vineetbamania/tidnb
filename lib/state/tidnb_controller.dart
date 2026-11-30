import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/repositories/tidnb_repository.dart';
import '../domain/engine/tidnb_engine.dart';
import '../domain/models/ghost_portfolio.dart';
import '../domain/models/urge_item.dart';
import '../domain/models/user_baseline.dart';

/// Application state controller linking the deterministic engine and SQLite
/// repository to the 3-surface UI.
class TidnbController extends ChangeNotifier {
  TidnbController({TidnbRepository? repository, TidnbEngine? engine})
    : _repository = repository ?? TidnbRepository(),
      _engine = engine ?? const TidnbEngine();

  final TidnbRepository _repository;
  final TidnbEngine _engine;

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

  /// Surface 1 Hero Metric toggle: `false` = Total Saved This Month,
  /// `true` = Freedom Days Earned.
  bool _showFreedomDays = false;
  bool get showFreedomDays => _showFreedomDays;

  double get freedomDaysThisMonth =>
      _baseline?.freedomDaysFor(_savedThisMonth) ?? 0.0;

  Future<void> initialize({DateTime? now}) async {
    _isLoading = true;
    notifyListeners();

    await _repository.processBehavioralDecay(now: now);
    _baseline = await _repository.getBaseline();
    await _refreshData(now: now);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveBaseline({
    required double monthlyTakeHome,
    required double fixedCommitments,
    required double freeHoursPerWeek,
  }) async {
    final updated = UserBaseline(
      monthlyTakeHome: monthlyTakeHome,
      fixedCommitments: fixedCommitments,
      freeHoursPerWeek: freeHoursPerWeek,
      updatedAt: DateTime.now(),
    );
    await _repository.saveBaseline(updated);
    _baseline = updated;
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
    final currentBaseline = _baseline;
    if (currentBaseline == null) {
      throw StateError('UserBaseline must be set before logging urges.');
    }

    final timestamp = now ?? DateTime.now();
    final evaluation = _engine.evaluate(
      baseline: currentBaseline,
      title: title,
      price: price,
      usageFrequency: usageFrequency,
      paymentMode: paymentMode,
      category: category,
      recentHistory: _allUrges,
      now: timestamp,
    );

    final item = UrgeItem(
      id: _generateId(timestamp),
      title: title.trim(),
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

  Future<void> _refreshData({DateTime? now}) async {
    _allUrges = await _repository.getAllUrges();
    _activeVaults = await _repository.getActiveVaultUrges();
    _savedThisMonth = await _repository.getSavedThisMonth(now: now);
    _insights = await _repository.buildImpulseInsights(now: now);

    if (_baseline != null) {
      _ghostPortfolio = await _repository.buildMonthlyGhostPortfolio(
        baseline: _baseline!,
        month: now,
      );
    }
  }

  String _generateId(DateTime timestamp) {
    final suffix = math.Random().nextInt(999999).toString().padLeft(6, '0');
    return 'urge_${timestamp.microsecondsSinceEpoch}_$suffix';
  }

  /// Exports full unencrypted JSON backup of offline vault.
  Future<String> exportJsonBackup() => _repository.exportJsonBackup();

  /// Exports spreadsheet-ready RFC 4180 CSV ledger of all urges.
  Future<String> exportCsvLedger() => _repository.exportCsvLedger();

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
