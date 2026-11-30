import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../app/theme/tidnb_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/models/urge_item.dart';
import '../../state/tidnb_controller.dart';
import '../home/widgets/verdict_stamp_badge.dart';
import '../brag_card/brag_card_screen.dart';

/// Surface 2: The Dedicated "Vault & Trends" Drawer (§3 Surface 2).
/// Keeps all historical analytics, Monthly Ghost Portfolio, Private Impulse
/// Insights, and the Graveyard of Bad Decisions out of the primary home view.
class VaultTrendsScreen extends StatelessWidget {
  const VaultTrendsScreen({super.key, required this.controller, this.now});

  final TidnbController controller;
  final DateTime? now;

  Future<void> _exportPdfSlip(BuildContext context) async {
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final pdfBytes = await controller.generateMonthlyPdfSlip(month: now);
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename:
            'TIDNB_Ghost_Portfolio_${DateFormat('yyyy_MM').format(now ?? DateTime.now())}.pdf',
      );
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Ghost Portfolio PDF slip generated (${pdfBytes.lengthInBytes} bytes).',
          ),
          backgroundColor: TidnbColors.surfaceElevated,
        ),
      );
    } catch (_) {
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Failed to export PDF slip. Try again.'),
          backgroundColor: TidnbColors.surfaceElevated,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final portfolio = controller.ghostPortfolio;
        final insights = controller.insights;
        final graveyard = controller.allUrges
            .where((item) => item.isResisted)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'VAULT & TRENDS',
              style: TidnbTheme.monoStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.6,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await controller.logCleanDay();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Clean Day logged. Restraint streak updated.',
                        ),
                        backgroundColor: TidnbColors.surfaceElevated,
                      ),
                    );
                  }
                },
                child: Text(
                  'CLEAN DAY ✓',
                  style: TidnbTheme.monoStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: TidnbColors.electricLime,
                  ),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (portfolio != null) ...[
                _SectionHeader(
                  title: 'MONTHLY GHOST PORTFOLIO • ${portfolio.monthLabel}',
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: TidnbColors.surface,
                    border: Border.all(color: TidnbColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'UNSPENT PRINCIPAL',
                        style: TidnbTheme.monoStyle(
                          fontSize: 10,
                          color: TidnbColors.mutedText,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.formatExact(
                          portfolio.totalUnspentPrincipal,
                        ),
                        style: TidnbTheme.monoStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: TidnbColors.electricLime,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1),
                      const SizedBox(height: 14),
                      _StatRow(
                        label: 'AVOIDED MONTHLY EMI',
                        value:
                            '${CurrencyFormatter.formatExact(portfolio.avoidedMonthlyEmi)}/mo',
                      ),
                      const SizedBox(height: 8),
                      _StatRow(
                        label: 'FREEDOM DAYS EARNED',
                        value:
                            '+${portfolio.freedomDaysEarned.toStringAsFixed(1)} Days',
                      ),
                      const SizedBox(height: 8),
                      _StatRow(
                        label: '5-YR ALT-REALITY (12% P.A.)',
                        value: CurrencyFormatter.formatCompact(
                          portfolio.projectedFiveYearValue,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          key: const Key('export_pdf_slip_button'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: TidnbColors.electricLime,
                            side: const BorderSide(
                              color: TidnbColors.electricLime,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          onPressed: () => _exportPdfSlip(context),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.picture_as_pdf_outlined,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'EXPORT PDF SLIP ➔',
                                style: TidnbTheme.monoStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: TidnbColors.electricLime,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
              if (insights != null) ...[
                const _SectionHeader(title: 'PRIVATE IMPULSE INSIGHTS'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: TidnbColors.surface,
                    border: Border.all(color: TidnbColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StatRow(
                        label: 'RESTRAINT STREAK',
                        value: '${insights.restraintStreakDays} Days',
                      ),
                      const SizedBox(height: 10),
                      _StatRow(
                        label: 'LATE-NIGHT URGES (10PM–5AM)',
                        value: '${insights.lateNightSharePercent}%',
                      ),
                      const SizedBox(height: 10),
                      _StatRow(
                        label: 'TOP RESISTED CATEGORY',
                        value: insights.topCategory != null
                            ? '${insights.topCategory?.label} (${CurrencyFormatter.formatCompact(insights.topCategoryAmount)})'
                            : '—',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
              _SectionHeader(
                title: 'GRAVEYARD OF BAD DECISIONS (${graveyard.length})',
              ),
              const SizedBox(height: 10),
              if (graveyard.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: TidnbColors.surface,
                    border: Border.all(color: TidnbColors.border),
                  ),
                  child: Text(
                    'No killed urges yet. Kill an urge from your active vault to claim its Freedom Days.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              else
                ...graveyard.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      key: Key('graveyard_card_${item.id}'),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => BragCardScreen(
                              item: item,
                              baseline: controller.baseline,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: TidnbColors.surface,
                          border: Border.all(color: TidnbColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        item.status ==
                                                UrgeStatus.survivedWithoutAction
                                            ? 'SURVIVED WITHOUT ACTION'
                                            : 'KILLED IN VAULT',
                                        style: TidnbTheme.monoStyle(
                                          fontSize: 10,
                                          color: TidnbColors.electricLime,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '• SHARE TROPHY ➔',
                                        style: TidnbTheme.monoStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          color: TidnbColors.mutedText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  CurrencyFormatter.formatExact(item.price),
                                  style: TidnbTheme.monoStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                VerdictStampBadge(verdict: item.verdict),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TidnbTheme.monoStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: TidnbColors.mutedText,
        letterSpacing: 1.3,
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TidnbTheme.monoStyle(
              fontSize: 11,
              color: TidnbColors.mutedText,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          textAlign: TextAlign.right,
          style: TidnbTheme.monoStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: TidnbColors.offWhite,
          ),
        ),
      ],
    );
  }
}
