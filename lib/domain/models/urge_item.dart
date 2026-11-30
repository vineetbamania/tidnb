/// Realistic usage frequency tapped during the 15-second logging sheet.
enum UsageFrequency {
  daily('Daily'),
  weekends('Weekends'),
  rarely('Rarely');

  const UsageFrequency(this.label);
  final String label;
}

/// Payment mode tapped during the 15-second logging sheet.
enum PaymentMode {
  cashUpi('Cash / UPI'),
  emi('EMI');

  const PaymentMode(this.label);
  final String label;
}

/// Category used silently by the deterministic engine and impulse insights.
enum UrgeCategory {
  hobbyRecreational('Hobby / Gear', isHobbyAsset: true),
  gadgetsElectronics('Electronics', isHobbyAsset: false),
  vehicleUpgrade('Vehicle / Bike', isHobbyAsset: true),
  fashionLifestyle('Fashion / Lifestyle', isHobbyAsset: false),
  dailyTemptation('Daily Temptation', isHobbyAsset: false),
  essentialTool('Work / Essential', isHobbyAsset: false),
  other('Other', isHobbyAsset: false);

  const UrgeCategory(this.label, {required this.isHobbyAsset});
  final String label;
  final bool isHobbyAsset;
}

/// Single Verdict Stamp produced by the deterministic engine (§5.C).
enum VerdictStamp {
  emiTrap('EMI TRAP', 'Pushes monthly obligations past safe capacity'),
  dustCollector('DUST COLLECTOR', 'High cost-per-use vs. your free hours'),
  fantasySelf('FANTASY SELF', 'Aspirational identity impulse pattern'),
  legitNeed('LEGIT NEED', 'Fits cash flow and daily utility');

  const VerdictStamp(this.stampLabel, this.shortReason);
  final String stampLabel;
  final String shortReason;
}

/// Lifecycle state of an urge in TIDNB.
enum UrgeStatus {
  activeVault('active_vault'),
  killed('killed'),
  survivedWithoutAction('survived_without_action'),
  bought('bought');

  const UrgeStatus(this.dbValue);
  final String dbValue;

  static UrgeStatus fromDb(String value) {
    return UrgeStatus.values.firstWhere(
      (s) => s.dbValue == value,
      orElse: () => UrgeStatus.activeVault,
    );
  }
}

/// Core entity representing a single resisted or cooling-off urge.
class UrgeItem {
  const UrgeItem({
    required this.id,
    required this.title,
    required this.price,
    required this.usageFrequency,
    required this.paymentMode,
    required this.category,
    required this.verdict,
    required this.status,
    required this.createdAt,
    required this.unlockAt,
    this.resolvedAt,
    this.sourceUrl,
    this.estimatedCostPerUse,
    this.estimatedMonthlyEmi,
    this.lateNightDampened = false,
    this.repeatPenaltyApplied = false,
    this.ignoredCheckins = 0,
    this.cravingsResistedCount = 0,
  });

  final String id;
  final String title;
  final double price;
  final UsageFrequency usageFrequency;
  final PaymentMode paymentMode;
  final UrgeCategory category;
  final VerdictStamp verdict;
  final UrgeStatus status;
  final DateTime createdAt;
  final DateTime unlockAt;
  final DateTime? resolvedAt;
  final String? sourceUrl;
  final double? estimatedCostPerUse;
  final double? estimatedMonthlyEmi;
  final bool lateNightDampened;
  final bool repeatPenaltyApplied;
  final int ignoredCheckins;
  final int cravingsResistedCount;

  bool get isResisted =>
      status == UrgeStatus.killed || status == UrgeStatus.survivedWithoutAction;

  Duration remainingLockDuration(DateTime now) {
    final diff = unlockAt.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  bool isLockExpired(DateTime now) => !unlockAt.isAfter(now);

  UrgeItem copyWith({
    UrgeStatus? status,
    DateTime? resolvedAt,
    int? ignoredCheckins,
    int? cravingsResistedCount,
  }) {
    return UrgeItem(
      id: id,
      title: title,
      price: price,
      usageFrequency: usageFrequency,
      paymentMode: paymentMode,
      category: category,
      verdict: verdict,
      status: status ?? this.status,
      createdAt: createdAt,
      unlockAt: unlockAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      sourceUrl: sourceUrl,
      estimatedCostPerUse: estimatedCostPerUse,
      estimatedMonthlyEmi: estimatedMonthlyEmi,
      lateNightDampened: lateNightDampened,
      repeatPenaltyApplied: repeatPenaltyApplied,
      ignoredCheckins: ignoredCheckins ?? this.ignoredCheckins,
      cravingsResistedCount:
          cravingsResistedCount ?? this.cravingsResistedCount,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'price': price,
    'usage_frequency': usageFrequency.name,
    'payment_mode': paymentMode.name,
    'category': category.name,
    'verdict': verdict.name,
    'status': status.dbValue,
    'created_at': createdAt.toIso8601String(),
    'unlock_at': unlockAt.toIso8601String(),
    'resolved_at': resolvedAt?.toIso8601String(),
    'source_url': sourceUrl,
    'estimated_cost_per_use': estimatedCostPerUse,
    'estimated_monthly_emi': estimatedMonthlyEmi,
    'late_night_dampened': lateNightDampened ? 1 : 0,
    'repeat_penalty_applied': repeatPenaltyApplied ? 1 : 0,
    'ignored_checkins': ignoredCheckins,
    'cravings_resisted_count': cravingsResistedCount,
  };

  factory UrgeItem.fromMap(Map<String, Object?> map) {
    return UrgeItem(
      id: map['id'] as String,
      title: map['title'] as String,
      price: (map['price'] as num).toDouble(),
      usageFrequency: UsageFrequency.values.byName(
        map['usage_frequency'] as String,
      ),
      paymentMode: PaymentMode.values.byName(map['payment_mode'] as String),
      category: UrgeCategory.values.byName(map['category'] as String),
      verdict: VerdictStamp.values.byName(map['verdict'] as String),
      status: UrgeStatus.fromDb(map['status'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
      unlockAt: DateTime.parse(map['unlock_at'] as String),
      resolvedAt: map['resolved_at'] != null
          ? DateTime.parse(map['resolved_at'] as String)
          : null,
      sourceUrl: map['source_url'] as String?,
      estimatedCostPerUse: (map['estimated_cost_per_use'] as num?)?.toDouble(),
      estimatedMonthlyEmi: (map['estimated_monthly_emi'] as num?)?.toDouble(),
      lateNightDampened: (map['late_night_dampened'] as int? ?? 0) == 1,
      repeatPenaltyApplied: (map['repeat_penalty_applied'] as int? ?? 0) == 1,
      ignoredCheckins: map['ignored_checkins'] as int? ?? 0,
      cravingsResistedCount: map['cravings_resisted_count'] as int? ?? 0,
    );
  }
}
