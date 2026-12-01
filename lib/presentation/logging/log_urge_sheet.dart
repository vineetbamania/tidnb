import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tidnb_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/models/urge_item.dart';
import '../../state/tidnb_controller.dart';
import '../home/widgets/verdict_stamp_badge.dart';

/// Surface 3: The 15-Second Logging Sheet (Bottom Modal) (§3 Surface 3).
/// 1. Item & Price
/// 2. Two Quick Taps: Realistic Usage Frequency + Payment Mode (+ optional Category)
/// 3. Instant Verdict Stamp with haptic feedback before locking into vault.
class LogUrgeSheet extends StatefulWidget {
  const LogUrgeSheet({
    super.key,
    required this.controller,
    this.initialTitle,
    this.initialSourceUrl,
  });

  final TidnbController controller;
  final String? initialTitle;
  final String? initialSourceUrl;

  @override
  State<LogUrgeSheet> createState() => _LogUrgeSheetState();
}

class _LogUrgeSheetState extends State<LogUrgeSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  final _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
  }

  UsageFrequency _usage = UsageFrequency.weekends;
  PaymentMode _paymentMode = PaymentMode.cashUpi;
  UrgeCategory _category = UrgeCategory.gadgetsElectronics;

  UrgeItem? _lockedResult;
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _lockIntoVault() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) return;
    if (widget.controller.isVaultLimitReached) return;
    setState(() => _saving = true);

    try {
      final item = await widget.controller.logUrge(
        title: _titleController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        usageFrequency: _usage,
        paymentMode: _paymentMode,
        category: _category,
        sourceUrl: widget.initialSourceUrl,
      );

      if (!mounted) return;
      HapticFeedback.heavyImpact();
      setState(() {
        _lockedResult = item;
        _saving = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        final message = error is StateError
            ? 'Free Pilot limit reached (5 active vaults). Unlock Pro to log more.'
            : 'Could not lock urge into vault. Please check inputs and try again.';
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: TidnbColors.surfaceElevated,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: TidnbColors.surface,
        border: Border(top: BorderSide(color: TidnbColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final lockedResult = _lockedResult;
            if (lockedResult != null) {
              return _InstantVerdictView(
                item: lockedResult,
                onDone: () => Navigator.of(context).pop(),
              );
            }
            if (widget.controller.isVaultLimitReached) {
              return _buildVaultLimitView(context);
            }
            return _buildForm(context);
          },
        ),
      ),
    );
  }

  Widget _buildVaultLimitView(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '⚠️ ACTIVE VAULT LIMIT (5/5)',
              style: TidnbTheme.monoStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: TidnbColors.amberWarning,
                letterSpacing: 1.2,
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, size: 20),
              color: TidnbColors.mutedText,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: TidnbColors.amberWarning.withValues(alpha: 0.1),
            border: Border.all(color: TidnbColors.amberWarning),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FREE PILOT VAULT CAPACITY FULL',
                style: TidnbTheme.monoStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: TidnbColors.amberWarning,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'The Free Pilot tier permits up to 5 concurrent cooling-off vaults.\n\n'
                'You currently have 5 active impulses locked. Defeat or kill an urge to free a vault slot, or unlock TIDNB Pro Lifetime for unlimited vaults forever.',
                style: TidnbTheme.monoStyle(
                  fontSize: 11,
                  color: TidnbColors.offWhite,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            key: const Key('limit_unlock_pro_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: TidnbColors.electricLime,
              foregroundColor: TidnbColors.obsidian,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            onPressed: () async {
              HapticFeedback.heavyImpact();
              final success = await widget.controller.unlockProLifetime();
              if (context.mounted && success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'TIDNB Pro Lifetime Unlocked! Vault capacity is now unlimited.',
                    ),
                    backgroundColor: TidnbColors.surfaceElevated,
                  ),
                );
              }
            },
            child: Text(
              'UNLOCK PRO LIFETIME — ${widget.controller.proPriceLabel}',
              style: TidnbTheme.monoStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: TidnbColors.obsidian,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            key: const Key('limit_view_vaults_button'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'VIEW ACTIVE VAULTS IN DECK ➔',
              style: TidnbTheme.monoStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: TidnbColors.mutedText,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '15-SECOND URGE LOG',
                  style: TidnbTheme.monoStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: TidnbColors.electricLime,
                    letterSpacing: 1.4,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 20),
                  color: TidnbColors.mutedText,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (widget.initialSourceUrl != null) ...[
              Container(
                key: const Key('sanitized_share_badge'),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: TidnbColors.obsidian,
                  border: Border.all(color: TidnbColors.electricLime),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LINK SANITIZED • TRACKERS STRIPPED',
                      style: TidnbTheme.monoStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: TidnbColors.electricLime,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.initialSourceUrl ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TidnbTheme.monoStyle(
                        fontSize: 10,
                        color: TidnbColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            TextFormField(
              key: const Key('urge_title_field'),
              controller: _titleController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'ITEM OR TEMPTATION',
                hintText: 'e.g. Sony A7 IV Camera, Zomato late night',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter item name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('urge_price_field'),
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: TidnbTheme.monoStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
              decoration: const InputDecoration(
                labelText: 'PRICE (₹)',
                hintText: 'e.g. 185000',
              ),
              validator: (v) {
                final val = double.tryParse(v?.trim() ?? '');
                if (val == null || !val.isFinite || val <= 0) {
                  return 'Enter a valid price';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              'REALISTIC USAGE FREQUENCY',
              style: TidnbTheme.monoStyle(
                fontSize: 10,
                color: TidnbColors.mutedText,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: UsageFrequency.values.map((freq) {
                final selected = _usage == freq;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: freq != UsageFrequency.rarely ? 8 : 0,
                    ),
                    child: _TapChip(
                      key: Key('usage_${freq.name}'),
                      label: freq.label.toUpperCase(),
                      selected: selected,
                      onTap: () => setState(() => _usage = freq),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'PAYMENT MODE',
              style: TidnbTheme.monoStyle(
                fontSize: 10,
                color: TidnbColors.mutedText,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: PaymentMode.values.map((mode) {
                final selected = _paymentMode == mode;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: mode == PaymentMode.cashUpi ? 8 : 0,
                    ),
                    child: _TapChip(
                      key: Key('payment_${mode.name}'),
                      label: mode.label.toUpperCase(),
                      selected: selected,
                      accentColor: mode == PaymentMode.emi
                          ? TidnbColors.safetyVermilion
                          : TidnbColors.electricLime,
                      onTap: () => setState(() => _paymentMode = mode),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<UrgeCategory>(
              key: const Key('urge_category_dropdown'),
              initialValue: _category,
              dropdownColor: TidnbColors.surfaceElevated,
              decoration: const InputDecoration(labelText: 'CATEGORY'),
              items: UrgeCategory.values
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text(
                        c.label,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _category = val);
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                key: const Key('submit_urge_button'),
                onPressed: _saving ? null : _lockIntoVault,
                child: Text(_saving ? 'EVALUATING...' : 'RUN ENGINE & LOCK →'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TapChip extends StatelessWidget {
  const _TapChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.accentColor = TidnbColors.electricLime,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withValues(alpha: 0.16)
              : TidnbColors.obsidian,
          border: Border.all(
            color: selected ? accentColor : TidnbColors.border,
            width: selected ? 1.4 : 1,
          ),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TidnbTheme.monoStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: selected ? accentColor : TidnbColors.mutedText,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InstantVerdictView extends StatelessWidget {
  const _InstantVerdictView({required this.item, required this.onDone});

  final UrgeItem item;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final lockDays = item.unlockAt.difference(item.createdAt).inDays;
    final lockHours = item.unlockAt.difference(item.createdAt).inHours;
    final lockDisplay = lockDays >= 2
        ? '$lockDays-DAY COOLING-OFF VAULT'
        : '$lockHours-HOUR SANITY LOCK';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'VERDICT STAMPED',
          style: TidnbTheme.monoStyle(
            fontSize: 11,
            color: TidnbColors.mutedText,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        VerdictStampBadge(verdict: item.verdict, isHero: true, isSlanted: true),
        const SizedBox(height: 16),
        Text(item.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          CurrencyFormatter.formatExact(item.price),
          style: TidnbTheme.monoStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: TidnbColors.offWhite,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: TidnbColors.obsidian,
            border: Border.all(color: TidnbColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lockDisplay,
                style: TidnbTheme.monoStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: TidnbColors.electricLime,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.verdict.shortReason,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (item.verdict == VerdictStamp.dustCollector)
                if (item.estimatedCostPerUse case final double costPerUse) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Cost per outing: ${CurrencyFormatter.formatExact(costPerUse)}',
                    style: TidnbTheme.monoStyle(
                      fontSize: 12,
                      color: TidnbColors.amberWarning,
                    ),
                  ),
                ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const Key('verdict_done_button'),
            onPressed: onDone,
            child: const Text('SEAL IN VAULT'),
          ),
        ),
      ],
    );
  }
}
