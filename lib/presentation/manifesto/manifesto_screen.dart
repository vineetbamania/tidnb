import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tidnb_theme.dart';
import '../../core/constants/app_metadata.dart';

/// Surface 8: In-App Manifesto & Rules FAQ Screen.
/// Documents the core philosophy, the 4 deterministic verdict stamps,
/// the life-energy mathematics, and the 21 Rules of Restraint.
class ManifestoScreen extends StatelessWidget {
  const ManifestoScreen({super.key});

  void _copyDiagnostics(BuildContext context) {
    HapticFeedback.lightImpact();
    Clipboard.setData(
      const ClipboardData(
        text:
            'TIDNB DIAGNOSTICS\n'
            'App Version: ${AppMetadata.fullVersionTag}\n'
            'Engine: ${AppMetadata.engineTitleCase}\n'
            'Database Schema: ${AppMetadata.storageTitleCase}\n'
            'Privacy Mode: 100% Offline Local-First\n'
            'Telemetry: Disabled (0 trackers)',
      ),
    );
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Diagnostics copied to clipboard (sanitized).'),
        backgroundColor: TidnbColors.surfaceElevated,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'MANIFESTO & 21 RULES',
          style: TidnbTheme.monoStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // 1. Core Philosophy
          const _ManifestoSectionTitle(title: '01 // THE CORE PHILOSOPHY'),
          const SizedBox(height: 8),
          _PhilosophyCard(),
          const SizedBox(height: 24),

          // 2. The Life-Energy Mathematics
          const _ManifestoSectionTitle(title: '02 // THE LIFE-ENERGY FORMULAS'),
          const SizedBox(height: 8),
          _FormulasCard(),
          const SizedBox(height: 24),

          // 3. The 4 Deterministic Verdict Stamps
          const _ManifestoSectionTitle(title: '03 // THE 4 VERDICT STAMPS'),
          const SizedBox(height: 8),
          _VerdictStampsCard(),
          const SizedBox(height: 24),

          // 4. The 21 Rules of Financial Self-Defense
          const _ManifestoSectionTitle(title: '04 // 21 RULES OF ENGAGEMENT'),
          const SizedBox(height: 8),
          _RulesAccordionCard(),
          const SizedBox(height: 24),

          // 5. Support & Diagnostics
          const _ManifestoSectionTitle(title: '05 // SUPPORT & DIAGNOSTICS'),
          const SizedBox(height: 8),
          _SupportCard(onCopyDiagnostics: () => _copyDiagnostics(context)),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _ManifestoSectionTitle extends StatelessWidget {
  const _ManifestoSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TidnbTheme.monoStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: TidnbColors.mutedText,
        letterSpacing: 1.4,
      ),
    );
  }
}

class _PhilosophyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TidnbColors.surface,
        border: Border.all(color: TidnbColors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'QUIET SURFACE, HEAVY ENGINE',
            style: TidnbTheme.monoStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: TidnbColors.electricLime,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'TIDNB is NOT an expense tracker. We do not track groceries, coffee, or auto-scrape bank OTPs.\n\n'
            'We exist for one brutal purpose: to intercept and kill aspirational ₹50,000 to ₹3,00,000 impulses that steal your freedom and end up gathering dust.\n\n'
            'Dopamine replacement over financial shame: Every urge logged is an act of awareness. Every urge killed earns Freedom Days.',
            style: TidnbTheme.monoStyle(
              fontSize: 12,
              color: TidnbColors.offWhite,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _FormulasCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TidnbColors.surface,
        border: Border.all(color: TidnbColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FormulaRow(
            symbol: 'R_day',
            name: 'Daily Walk-Away Rate',
            formula: 'Monthly Net Income / 22 Working Days',
            description:
                'The real monetary worth of one full day of your life.',
          ),
          const Divider(color: TidnbColors.border, height: 20),
          _FormulaRow(
            symbol: 'R_hour',
            name: 'Net Hourly Life Energy',
            formula: 'Monthly Net Income / 176 Hours',
            description: 'How many actual hours at your desk an item demands.',
          ),
          const Divider(color: TidnbColors.border, height: 20),
          _FormulaRow(
            symbol: 'C_free',
            name: 'Discretionary Cash Flow',
            formula: 'Income - Fixed Commitments (Rent, Bills, EMIs)',
            description:
                'Your real breathing room before high-ticket purchases.',
          ),
          const Divider(color: TidnbColors.border, height: 20),
          _FormulaRow(
            symbol: 'Freedom Days',
            name: 'Escape Time Earned',
            formula: 'Total Resisted Savings / R_day',
            description:
                'Exact workdays purchased back from toxic jobs or clients.',
          ),
        ],
      ),
    );
  }
}

class _FormulaRow extends StatelessWidget {
  const _FormulaRow({
    required this.symbol,
    required this.name,
    required this.formula,
    required this.description,
  });

  final String symbol;
  final String name;
  final String formula;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                name,
                style: TidnbTheme.monoStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: TidnbColors.offWhite,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: TidnbColors.electricLime.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                symbol,
                style: TidnbTheme.monoStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: TidnbColors.electricLime,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          formula,
          style: TidnbTheme.monoStyle(
            fontSize: 11,
            color: TidnbColors.electricLime,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          description,
          style: TidnbTheme.monoStyle(
            fontSize: 10,
            color: TidnbColors.mutedText,
          ),
        ),
      ],
    );
  }
}

class _VerdictStampsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TidnbColors.surface,
        border: Border.all(color: TidnbColors.border),
      ),
      child: Column(
        children: const [
          _StampDetailRow(
            stamp: 'EMI TRAP',
            lockPeriod: '45-DAY LOCK',
            color: TidnbColors.safetyVermilion,
            rule: 'Triggered when proposed purchase requires debt and monthly EMI consumes > 25% of your discretionary free cash flow (C_free).',
          ),
          Divider(color: TidnbColors.border, height: 20),
          _StampDetailRow(
            stamp: 'DUST COLLECTOR',
            lockPeriod: '30-DAY LOCK',
            color: TidnbColors.amberWarning,
            rule: 'Triggered on hobby/gear assets where estimated cost-per-use exceeds 15% of total purchase price over expected outings.',
          ),
          Divider(color: TidnbColors.border, height: 20),
          _StampDetailRow(
            stamp: 'FANTASY SELF',
            lockPeriod: '21-DAY LOCK',
            color: TidnbColors.safetyVermilion,
            rule: 'Triggered when item demands > 80 hours of life-energy for an aspirational lifestyle persona with prior dormant urges in same category.',
          ),
          Divider(color: TidnbColors.border, height: 20),
          _StampDetailRow(
            stamp: 'LEGIT NEED',
            lockPeriod: '48-HOUR LOCK',
            color: TidnbColors.electricLime,
            rule: 'Triggered for daily essentials with safe cash impact and high expected utility. Standard 48-hour cooling-off applies.',
          ),
        ],
      ),
    );
  }
}

class _StampDetailRow extends StatelessWidget {
  const _StampDetailRow({
    required this.stamp,
    required this.lockPeriod,
    required this.color,
    required this.rule,
  });

  final String stamp;
  final String lockPeriod;
  final Color color;
  final String rule;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  border: Border.all(color: color, width: 1.5),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  stamp,
                  overflow: TextOverflow.ellipsis,
                  style: TidnbTheme.monoStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              lockPeriod,
              style: TidnbTheme.monoStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: TidnbColors.mutedText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          rule,
          style: TidnbTheme.monoStyle(
            fontSize: 11,
            color: TidnbColors.offWhite,
          ),
        ),
      ],
    );
  }
}

class _RulesAccordionCard extends StatelessWidget {
  static const List<Map<String, String>> _rules = [
    {
      'num': '01',
      'title': 'The 48-Hour Hard Floor',
      'desc': 'No high-ticket purchase may bypass the 48-hour cooling-off lock. Immediate purchases are uncalculated bets.',
    },
    {
      'num': '02',
      'title': 'The Night Owl Penalty',
      'desc': 'Urges logged between 10 PM and 5 AM receive a mandatory +48 hour late-night dampener due to low prefrontal dopamine resistance.',
    },
    {
      'num': '03',
      'title': 'Category Compounding',
      'desc': 'Logging a 3rd urge in the same aspirational category within 30 days automatically doubles the cooling-off lock.',
    },
    {
      'num': '04',
      'title': 'Craving Ticker Replacement',
      'desc': 'When temptation returns, tap [⚡ RESISTED x +]. Each pulse registers neurological self-mastery.',
    },
    {
      'num': '05',
      'title': 'The Honest Baseline',
      'desc': 'Never fudge your fixed commitments. The math protects only what is truthfully declared.',
    },
    {
      'num': '06',
      'title': 'Zero Bank Access',
      'desc': 'Never link credentials or grant SMS read permissions. Self-restraint is a cognitive muscle, not a bank scraper.',
    },
    {
      'num': '07',
      'title': '15 Seconds Maximum',
      'desc': 'Logging an urge must take under 15 seconds. Friction kills logging; ease enables defense.',
    },
    {
      'num': '08',
      'title': 'Cash Flow Sovereignty',
      'desc': 'Never commit more than 25% of free monthly cash flow to non-essential asset payments.',
    },
    {
      'num': '09',
      'title': 'The Life-Energy Equation',
      'desc': 'Every price tag is denominated in work hours. Ask: Would I sit in a toxic meeting for 40 hours for this item?',
    },
    {
      'num': '10',
      'title': 'The Cost Per Outing Test',
      'desc': 'Divide price by realistic outings in 12 months. If a camera costs ₹5,000 per trip, rent it instead.',
    },
    {
      'num': '11',
      'title': 'The Fantasy Self Trap',
      'desc': 'Buying the specialized gear will not produce the dedicated daily habit.',
    },
    {
      'num': '12',
      'title': 'Graveyard Trophies',
      'desc': 'Killed urges are not missed opportunities—they are trophies in your Graveyard of Bad Decisions.',
    },
    {
      'num': '13',
      'title': 'The Ghost Portfolio',
      'desc': 'Money not wasted is money deployed. Watch your Ghost Portfolio accumulate hypothetical compound growth.',
    },
    {
      'num': '14',
      'title': 'Clean Day Compounding',
      'desc':
          'Log clean days to build an unbroken psychological restraint streak.',
    },
    {
      'num': '15',
      'title': 'Zero Cloud Dependency',
      'desc': 'Your financial desires and habits stay in your device SQLite vault. No server logs exist.',
    },
    {
      'num': '16',
      'title': 'One-Time Ownership',
      'desc': 'Pay once for lifetime software tools. Subscription fatigue is impulse spending in disguise.',
    },
    {
      'num': '17',
      'title': 'Deterministic Truth',
      'desc': 'No generative AI hallucinations in financial math. Pure arithmetic equations only.',
    },
    {
      'num': '18',
      'title': 'No Social Feeds',
      'desc': 'No public leaderboards or social feeds inside the engine. Quiet surface, solitary discipline.',
    },
    {
      'num': '19',
      'title': 'Two Ignored Check-ins',
      'desc': 'Items left unreviewed after 2 decay check-ins are auto-archived as passive victories.',
    },
    {
      'num': '20',
      'title': 'Sovereign Portability',
      'desc': 'Export your entire ledger to JSON or CSV at any moment with zero lock-in.',
    },
    {
      'num': '21',
      'title': 'Restraint is Freedom',
      'desc': 'Things you did not buy are days of your life you bought back.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TidnbColors.surface,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: TidnbColors.border),
      ),
      child: Column(
        children: _rules.map((rule) {
          return ExpansionTile(
            key: Key('rule_tile_${rule['num']}'),
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 2,
            ),
            title: Text(
              '${rule['num']} // ${rule['title']}',
              style: TidnbTheme.monoStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: TidnbColors.offWhite,
              ),
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  rule['desc'] ?? '',
                  style: TidnbTheme.monoStyle(
                    fontSize: 11,
                    color: TidnbColors.mutedText,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard({required this.onCopyDiagnostics});

  final VoidCallback onCopyDiagnostics;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TidnbColors.surface,
        border: Border.all(color: TidnbColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CREW SUPPORT & DIAGNOSTICS',
            style: TidnbTheme.monoStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: TidnbColors.offWhite,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Need assistance or found a calculation bug? Send a sanitized diagnostics dump directly to crew support.',
            style: TidnbTheme.monoStyle(
              fontSize: 10,
              color: TidnbColors.mutedText,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('copy_diagnostics_button'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: TidnbColors.electricLime),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  onPressed: onCopyDiagnostics,
                  child: Text(
                    'COPY DIAGNOSTICS',
                    style: TidnbTheme.monoStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: TidnbColors.electricLime,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  key: const Key('support_email_button'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: TidnbColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Clipboard.setData(
                      const ClipboardData(text: 'support@tidnb.app'),
                    );
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Support email copied: support@tidnb.app',
                        ),
                        backgroundColor: TidnbColors.surfaceElevated,
                      ),
                    );
                  },
                  child: Text(
                    'SUPPORT EMAIL',
                    style: TidnbTheme.monoStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: TidnbColors.offWhite,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
