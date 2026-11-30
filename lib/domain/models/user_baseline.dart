import 'dart:math' as math;

/// The "3-Number Baseline" collected once during onboarding (§5.A & §5.B).
class UserBaseline {
  const UserBaseline({
    required this.monthlyTakeHome,
    required this.fixedCommitments,
    required this.freeHoursPerWeek,
    required this.updatedAt,
  });

  /// Monthly Take-Home Income ($I_{net}$).
  final double monthlyTakeHome;

  /// Fixed Monthly Commitments ($E_{fixed}$ — rent, existing EMIs, bills).
  final double fixedCommitments;

  /// Free Leisure/Weekend Hours per Week ($H_{free}$).
  final double freeHoursPerWeek;

  final DateTime updatedAt;

  /// True Disposable Cash Flow: $C_{free} = I_{net} - E_{fixed}$.
  double get disposableCashFlow {
    if (!monthlyTakeHome.isFinite || !fixedCommitments.isFinite) return 0.0;
    return math.max(0.0, monthlyTakeHome - fixedCommitments);
  }

  /// Net Hourly Life-Energy Rate: $R_{hour} = I_{net} / 176$.
  double get hourlyLifeEnergyRate {
    if (!monthlyTakeHome.isFinite || monthlyTakeHome <= 0) return 0.0;
    return monthlyTakeHome / 176.0;
  }

  /// Daily Walk-Away Rate: $R_{day} = I_{net} / 22$.
  double get dailyWalkAwayRate {
    if (!monthlyTakeHome.isFinite || monthlyTakeHome <= 0) return 0.0;
    return monthlyTakeHome / 22.0;
  }

  /// Calculates Freedom Days earned for a given saved amount.
  double freedomDaysFor(double savedAmount) {
    final dailyRate = dailyWalkAwayRate;
    if (dailyRate <= 0 || !savedAmount.isFinite || savedAmount <= 0) {
      return 0.0;
    }
    return savedAmount / dailyRate;
  }

  Map<String, Object?> toMap() => {
    'id': 1,
    'monthly_take_home': monthlyTakeHome,
    'fixed_commitments': fixedCommitments,
    'free_hours_per_week': freeHoursPerWeek,
    'updated_at': updatedAt.toIso8601String(),
  };

  factory UserBaseline.fromMap(Map<String, Object?> map) {
    return UserBaseline(
      monthlyTakeHome: (map['monthly_take_home'] as num).toDouble(),
      fixedCommitments: (map['fixed_commitments'] as num).toDouble(),
      freeHoursPerWeek: (map['free_hours_per_week'] as num).toDouble(),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
