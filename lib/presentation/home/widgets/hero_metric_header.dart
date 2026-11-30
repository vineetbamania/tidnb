import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tidnb_theme.dart';
import '../../../core/utils/currency_formatter.dart';

/// Surface 1 Top Element: Single bold Hero Metric toggled with a single tap
/// between **Total Saved This Month** and **Freedom Days Earned** (§3 Surface 1).
class HeroMetricHeader extends StatelessWidget {
  const HeroMetricHeader({
    super.key,
    required this.savedThisMonth,
    required this.freedomDays,
    required this.showFreedomDays,
    required this.onToggle,
  });

  final double savedThisMonth;
  final double freedomDays;
  final bool showFreedomDays;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final label = showFreedomDays
        ? 'FREEDOM DAYS EARNED'
        : 'TOTAL SAVED THIS MONTH';

    final safeFreedomDays = (freedomDays.isFinite && freedomDays > 0)
        ? freedomDays
        : 0.0;
    final formattedDays = safeFreedomDays >= 10
        ? '+${safeFreedomDays.round()} Days'
        : '+${safeFreedomDays.toStringAsFixed(1)} Days';

    final metricValue = showFreedomDays
        ? formattedDays
        : CurrencyFormatter.formatExact(savedThisMonth);

    return GestureDetector(
      key: const Key('hero_metric_toggle'),
      onTap: onToggle,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: TidnbColors.surface,
          border: Border.all(color: TidnbColors.border),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TidnbTheme.monoStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: TidnbColors.mutedText,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'TAP TO FLIP ⇄',
                  style: TidnbTheme.monoStyle(
                    fontSize: 10,
                    color: TidnbColors.mutedText,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                metricValue,
                style: TidnbTheme.monoStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: TidnbColors.electricLime,
                  letterSpacing: -1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
