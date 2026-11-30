import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tidnb_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/models/urge_item.dart';
import 'verdict_stamp_badge.dart';

/// Surface 1 Middle Element: Clean Cooling-Off Vault item showing:
/// 1) Item Name & Price, 2) Countdown Timer, 3) Single Verdict Stamp,
/// 4) Tactile Urge Resistance Counter button.
class VaultItemCard extends StatelessWidget {
  const VaultItemCard({
    super.key,
    required this.item,
    required this.now,
    required this.onKillUrge,
    required this.onMarkBought,
    this.onIncrementCraving,
    this.isClockTampered = false,
  });

  final UrgeItem item;
  final DateTime now;
  final VoidCallback onKillUrge;
  final VoidCallback onMarkBought;
  final VoidCallback? onIncrementCraving;
  final bool isClockTampered;

  String _formatCountdown(Duration remaining) {
    if (remaining == Duration.zero) return 'CLEARED';
    final days = remaining.inDays;
    final hours = remaining.inHours % 24;
    if (days >= 1) {
      return '${days}D ${hours}H LEFT';
    }
    final mins = remaining.inMinutes % 60;
    return '${hours}H ${mins}M LEFT';
  }

  void _showActionsSheet(BuildContext context) {
    final unlocked = item.isLockExpired(now);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: TidnbColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VerdictStampBadge(verdict: item.verdict),
                const SizedBox(height: 12),
                Text(item.title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  CurrencyFormatter.formatExact(item.price),
                  style: TidnbTheme.monoStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: TidnbColors.offWhite,
                  ),
                ),
                if (item.cravingsResistedCount > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    '⚡ TEMPTATION RESISTED ${item.cravingsResistedCount} TIMES',
                    style: TidnbTheme.monoStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: TidnbColors.electricLime,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
                if (item.verdict == VerdictStamp.dustCollector)
                  if (item.estimatedCostPerUse
                      case final double costPerUse) ...[
                    const SizedBox(height: 10),
                    Text(
                      'EST. COST PER USE: ${CurrencyFormatter.formatExact(costPerUse)} / OUTING — CONSIDER RENTING FIRST',
                      style: TidnbTheme.monoStyle(
                        fontSize: 11,
                        color: TidnbColors.amberWarning,
                      ),
                    ),
                  ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    key: const Key('kill_urge_action_button'),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      onKillUrge();
                    },
                    child: const Text('KILL THE URGE • CLAIM SAVINGS'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    key: const Key('bought_anyway_action_button'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: (!isClockTampered && unlocked)
                          ? TidnbColors.offWhite
                          : TidnbColors.mutedText,
                      side: const BorderSide(color: TidnbColors.border),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(2)),
                      ),
                    ),
                    onPressed: (isClockTampered || !unlocked)
                        ? null
                        : () {
                            Navigator.of(ctx).pop();
                            onMarkBought();
                          },
                    child: Text(
                      isClockTampered
                          ? '⚠️ CLOCK DISCREPANCY (LOCKED)'
                          : (unlocked
                                ? 'BOUGHT ANYWAY'
                                : 'LOCKED (${_formatCountdown(item.remainingLockDuration(now))})'),
                      style: TidnbTheme.monoStyle(
                        fontSize: 12,
                        color: (!isClockTampered && unlocked)
                            ? TidnbColors.offWhite
                            : TidnbColors.mutedText,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final remaining = item.remainingLockDuration(now);
    return InkWell(
      onTap: () => _showActionsSheet(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: TidnbColors.surface,
          border: Border.all(color: TidnbColors.border),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyFormatter.formatExact(item.price),
                    style: TidnbTheme.monoStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: TidnbColors.offWhite,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                VerdictStampBadge(verdict: item.verdict),
                const SizedBox(height: 8),
                Text(
                  isClockTampered
                      ? '⚠️ CLOCK TAMPERED'
                      : _formatCountdown(remaining),
                  style: TidnbTheme.monoStyle(
                    fontSize: 11,
                    color: isClockTampered
                        ? TidnbColors.safetyVermilion
                        : TidnbColors.mutedText,
                    letterSpacing: 0.8,
                  ),
                ),
                if (onIncrementCraving case final VoidCallback incrementCb) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    key: Key('craving_button_${item.id}'),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      incrementCb();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: TidnbColors.amberWarning.withValues(alpha: 0.12),
                        border: Border.all(
                          color: TidnbColors.amberWarning,
                          width: 1.0,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        '⚡ RESISTED ${item.cravingsResistedCount}x +',
                        style: TidnbTheme.monoStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: TidnbColors.amberWarning,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
