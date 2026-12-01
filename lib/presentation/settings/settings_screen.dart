import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme/tidnb_theme.dart';
import '../../core/constants/app_metadata.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/models/user_baseline.dart';
import '../../state/tidnb_controller.dart';
import '../manifesto/manifesto_screen.dart';

/// Machine Config & Settings screen (Surface 7).
/// Replaces traditional profile screens with an offline-first machine configuration.
typedef BackupShareHandler = Future<void> Function(
  String content,
  String fileName,
  String mimeType,
  String subject,
  Rect? sharePositionOrigin,
);

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    this.onShareExportFile,
    @visibleForTesting this.tempDirectoryProvider,
  });

  final TidnbController controller;
  final BackupShareHandler? onShareExportFile;
  final Future<Directory> Function()? tempDirectoryProvider;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final GlobalKey _dataPortabilityKey = GlobalKey();

  Rect? _getExportOrigin() {
    final renderObject = _dataPortabilityKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      final size = renderObject.size;
      if (size.width > 0 && size.height > 0) {
        return renderObject.localToGlobal(Offset.zero) & size;
      }
    }
    return null;
  }

  Future<void> _defaultShareExportFile(
    String content,
    String fileName,
    String mimeType,
    String subject,
    Rect? sharePositionOrigin,
  ) async {
    final tempDir =
        await (widget.tempDirectoryProvider ?? getTemporaryDirectory)();
    final file = File('${tempDir.path}/$fileName');
    try {
      for (final entity in tempDir.listSync()) {
        if (entity is File &&
            (entity.path.contains('tidnb_vault_backup') ||
                entity.path.contains('tidnb_decision_ledger')) &&
            entity.path != file.path) {
          entity.deleteSync();
        }
      }
    } catch (_) {
      // Non-fatal temp cache pruning failure.
    }
    await file.writeAsString(content, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType, name: fileName)],
        subject: subject,
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }

  Future<void> _handleExportJson() async {
    HapticFeedback.lightImpact();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final jsonStr = await widget.controller.exportJsonBackup();
      final handler = widget.onShareExportFile ?? _defaultShareExportFile;
      await handler(
        jsonStr,
        'tidnb_vault_backup.json',
        'application/json',
        'TIDNB Vault Backup (JSON)',
        _getExportOrigin(),
      );
      if (!mounted) return;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Vault backup JSON file ready to save or share.'),
          backgroundColor: TidnbColors.surfaceElevated,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Unable to export JSON backup file.'),
          backgroundColor: TidnbColors.surfaceElevated,
        ),
      );
    }
  }

  Future<void> _handleExportCsv() async {
    HapticFeedback.lightImpact();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final csvStr = await widget.controller.exportCsvLedger();
      final handler = widget.onShareExportFile ?? _defaultShareExportFile;
      await handler(
        csvStr,
        'tidnb_decision_ledger.csv',
        'text/csv',
        'TIDNB Decision Ledger (CSV)',
        _getExportOrigin(),
      );
      if (!mounted) return;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('CSV decision ledger file ready to save or share.'),
          backgroundColor: TidnbColors.surfaceElevated,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Unable to export CSV ledger file.'),
          backgroundColor: TidnbColors.surfaceElevated,
        ),
      );
    }
  }

  void _openImportSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TidnbColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
      ),
      builder: (ctx) => _ImportBackupSheet(
        onImport: (jsonStr) async {
          final success = await widget.controller.importJsonBackup(jsonStr);
          if (context.mounted) {
            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  success
                      ? 'Vault backup restored successfully.'
                      : 'Failed to restore: Invalid backup JSON format.',
                ),
                backgroundColor: TidnbColors.surfaceElevated,
              ),
            );
          }
          return success;
        },
      ),
    );
  }

  void _openRecalibrateSheet(BuildContext context, UserBaseline baseline) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TidnbColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
      ),
      builder: (ctx) => _RecalibrateBaselineSheet(
        baseline: baseline,
        onSave: (income, commitments, freeHours) async {
          await widget.controller.saveBaseline(
            monthlyTakeHome: income,
            fixedCommitments: commitments,
            freeHoursPerWeek: freeHours,
          );
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Baseline recalibrated successfully.'),
                backgroundColor: TidnbColors.surfaceElevated,
              ),
            );
          }
        },
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: TidnbColors.surface,
        title: Text(
          'ZERO-CLOUD PRIVACY',
          style: TidnbTheme.monoStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: TidnbColors.electricLime,
            letterSpacing: 1.5,
          ),
        ),
        content: Text(
          '1. ZERO SERVERS: TIDNB runs 100% locally on your device.\n\n'
          '2. ZERO ANALYTICS: No tracking SDKs, no behavioral telemetry.\n\n'
          '3. LOCAL STORAGE: All financial baselines and urges reside in your local SQLite vault.\n\n'
          '4. SOVEREIGNTY: You can export your data anytime.',
          style: TidnbTheme.monoStyle(
            fontSize: 12,
            color: TidnbColors.offWhite,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'ACKNOWLEDGED',
              style: TidnbTheme.monoStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: TidnbColors.electricLime,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showProDialog(BuildContext context) {
    final isPro = widget.controller.isPro;
    final receiptToken = widget.controller.proReceiptToken;
    final messenger = ScaffoldMessenger.of(context);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: TidnbColors.surface,
        title: Text(
          'TIDNB PRO LIFETIME',
          style: TidnbTheme.monoStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: TidnbColors.electricLime,
            letterSpacing: 1.5,
          ),
        ),
        content: Text(
          isPro
              ? 'TIDNB Pro Lifetime is currently active on this device.\n\n'
                    '• Unlimited active cooling-off vaults\n'
                    '• StoreKit / Google Play receipt verified'
                    '${receiptToken != null ? ' ($receiptToken)' : ''}\n'
                    '• Zero recurring subscription fees'
              : 'One-time purchase via Apple App Store / Google Play.\n\n'
                    '• Unlimited active cooling-off vaults (removes 5-vault Free Pilot limit)\n'
                    '• On-device StoreKit / Google Play purchase verification\n'
                    '• Zero recurring subscription fees',
          style: TidnbTheme.monoStyle(
            fontSize: 12,
            color: TidnbColors.offWhite,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'CLOSE',
              style: TidnbTheme.monoStyle(
                fontSize: 12,
                color: TidnbColors.mutedText,
              ),
            ),
          ),
          if (!isPro)
            ElevatedButton(
              key: const Key('confirm_unlock_pro_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: TidnbColors.electricLime,
                foregroundColor: TidnbColors.obsidian,
              ),
              onPressed: () async {
                Navigator.of(ctx).pop();
                HapticFeedback.heavyImpact();
                final success = await widget.controller.unlockProLifetime();
                if (!mounted) return;
                messenger.clearSnackBars();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'TIDNB Pro Lifetime Unlocked! Welcome to financial self-defense.'
                          : 'Unable to complete purchase. Please try again.',
                    ),
                    backgroundColor: TidnbColors.surfaceElevated,
                  ),
                );
              },
              child: Text(
                'UNLOCK — ${widget.controller.proPriceLabel}',
                style: TidnbTheme.monoStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: TidnbColors.obsidian,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final baseline = widget.controller.baseline;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'MACHINE CONFIG',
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
              // 1. Financial Baseline
              const _SectionTitle(title: '01 // FINANCIAL ENGINE BASELINE'),
              const SizedBox(height: 8),
              if (baseline != null) ...[
                _BaselineCard(
                  baseline: baseline,
                  onRecalibrate: () => _openRecalibrateSheet(context, baseline),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: TidnbColors.surface,
                    border: Border.all(color: TidnbColors.border),
                  ),
                  child: Text(
                    'No baseline configured yet.',
                    style: TidnbTheme.monoStyle(
                      fontSize: 12,
                      color: TidnbColors.mutedText,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // 2. Pro Licensing
              const _SectionTitle(title: '02 // MEMBERSHIP & LICENSING'),
              const SizedBox(height: 8),
              _LicensingCard(
                isPro: widget.controller.isPro,
                priceLabel: widget.controller.proPriceLabel,
                onUpgrade: () => _showProDialog(context),
                onRestore: () async {
                  HapticFeedback.lightImpact();
                  final messenger = ScaffoldMessenger.of(context);
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Checking on-device store receipt cache...',
                      ),
                      backgroundColor: TidnbColors.surfaceElevated,
                    ),
                  );
                  final result = await widget.controller.restoreProPurchases();
                  if (mounted) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(result.message),
                        backgroundColor: result.isRestored
                            ? TidnbColors.electricLime.withValues(alpha: 0.2)
                            : TidnbColors.surfaceElevated,
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 24),

              // 3. Data Sovereignty
              const _SectionTitle(title: '03 // DATA SOVEREIGNTY'),
              const SizedBox(height: 8),
              _DataPortabilityCard(
                key: _dataPortabilityKey,
                onExportJson: _handleExportJson,
                onExportCsv: _handleExportCsv,
                onImportJson: () => _openImportSheet(context),
              ),
              const SizedBox(height: 24),

              // 4. Notification Schedule
              const _SectionTitle(title: '04 // NOTIFICATION SCHEDULE'),
              const SizedBox(height: 8),
              _NotificationScheduleCard(
                enabled: widget.controller.dailyCheckInEnabled,
                hour: widget.controller.checkInHour,
                minute: widget.controller.checkInMinute,
                onToggle: (val) async {
                  HapticFeedback.lightImpact();
                  final messenger = ScaffoldMessenger.of(context);
                  final granted = await widget.controller.toggleDailyCheckIn(
                    val,
                  );
                  if (!mounted) return;
                  if (val && !granted) {
                    messenger.clearSnackBars();
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Notification permission denied in OS Settings. Enable alerts to schedule check-ins.',
                        ),
                        backgroundColor: TidnbColors.surfaceElevated,
                      ),
                    );
                  }
                },
                onPickTime: () async {
                  HapticFeedback.lightImpact();
                  final messenger = ScaffoldMessenger.of(context);
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: widget.controller.checkInHour,
                      minute: widget.controller.checkInMinute,
                    ),
                  );
                  if (picked == null || !mounted) return;
                  final granted = await widget.controller.setCheckInTime(
                    hour: picked.hour,
                    minute: picked.minute,
                  );
                  if (!mounted) return;
                  if (!granted) {
                    messenger.clearSnackBars();
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Notification permission denied in OS Settings. Enable alerts to schedule check-ins.',
                        ),
                        backgroundColor: TidnbColors.surfaceElevated,
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 24),

              // 5. Rules & Privacy
              const _SectionTitle(title: '05 // PHILOSOPHY & PRIVACY'),
              const SizedBox(height: 8),
              Material(
                color: TidnbColors.surface,
                shape: const RoundedRectangleBorder(
                  side: BorderSide(color: TidnbColors.border),
                ),
                child: Column(
                  children: [
                    ListTile(
                      key: const Key('open_manifesto_button'),
                      title: Text(
                        'APP MANIFESTO & 21 RULES',
                        style: TidnbTheme.monoStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: TidnbColors.offWhite,
                        ),
                      ),
                      subtitle: Text(
                        'Philosophy, life-energy formulas, and 21 rules of restraint.',
                        style: TidnbTheme.monoStyle(
                          fontSize: 10,
                          color: TidnbColors.mutedText,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        color: TidnbColors.electricLime,
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ManifestoScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(color: TidnbColors.border, height: 1),
                    ListTile(
                      key: const Key('open_privacy_button'),
                      title: Text(
                        'ZERO-CLOUD PRIVACY PROMISE',
                        style: TidnbTheme.monoStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: TidnbColors.offWhite,
                        ),
                      ),
                      subtitle: Text(
                        'Zero trackers, zero analytics, 100% on-device SQLite.',
                        style: TidnbTheme.monoStyle(
                          fontSize: 10,
                          color: TidnbColors.mutedText,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.shield_outlined,
                        size: 18,
                        color: TidnbColors.electricLime,
                      ),
                      onTap: () => _showPrivacyDialog(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 6. System Specs
              const _SectionTitle(title: '06 // SYSTEM SPECIFICATIONS'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: TidnbColors.surface,
                  border: Border.all(color: TidnbColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SpecRow(
                      label: 'VERSION',
                      value: AppMetadata.versionLabel,
                    ),
                    const SizedBox(height: 6),
                    const _SpecRow(
                      label: 'ENGINE',
                      value: AppMetadata.engineLabel,
                    ),
                    const SizedBox(height: 6),
                    const _SpecRow(
                      label: 'STORAGE',
                      value: AppMetadata.storageLabel,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'TIDNB is a psychological restraint and financial awareness tool. It does not provide certified financial or investment advice.',
                      style: TidnbTheme.monoStyle(
                        fontSize: 10,
                        color: TidnbColors.mutedText,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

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

class _BaselineCard extends StatelessWidget {
  const _BaselineCard({required this.baseline, required this.onRecalibrate});

  final UserBaseline baseline;
  final VoidCallback onRecalibrate;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'INPUTS',
                style: TidnbTheme.monoStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: TidnbColors.mutedText,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                'UPDATED ${baseline.updatedAt.day}/${baseline.updatedAt.month}',
                style: TidnbTheme.monoStyle(
                  fontSize: 9,
                  color: TidnbColors.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _MetricRow(
            label: 'Monthly Net Income',
            value: CurrencyFormatter.formatExact(baseline.monthlyTakeHome),
          ),
          const SizedBox(height: 6),
          _MetricRow(
            label: 'Fixed Monthly Burn',
            value: CurrencyFormatter.formatExact(baseline.fixedCommitments),
          ),
          const SizedBox(height: 6),
          _MetricRow(
            label: 'Free Hours/Week',
            value: '${baseline.freeHoursPerWeek.toStringAsFixed(0)}h',
          ),
          const SizedBox(height: 12),
          const Divider(color: TidnbColors.border, height: 1),
          const SizedBox(height: 12),
          Text(
            'DERIVED ENGINE METRICS',
            style: TidnbTheme.monoStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: TidnbColors.mutedText,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          _MetricRow(
            label: 'Discretionary Cash Flow (C_free)',
            value: CurrencyFormatter.formatExact(baseline.disposableCashFlow),
            valueColor: TidnbColors.electricLime,
          ),
          const SizedBox(height: 6),
          _MetricRow(
            label: 'Net Hourly Life Energy (R_hour)',
            value:
                '${CurrencyFormatter.formatExact(baseline.hourlyLifeEnergyRate)}/h',
          ),
          const SizedBox(height: 6),
          _MetricRow(
            label: 'Daily Walk-Away Rate (R_day)',
            value:
                '${CurrencyFormatter.formatExact(baseline.dailyWalkAwayRate)}/d',
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              key: const Key('recalibrate_baseline_button'),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                  color: TidnbColors.electricLime,
                  width: 1.5,
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              onPressed: onRecalibrate,
              child: Text(
                '⚡ RECALIBRATE BASELINE',
                style: TidnbTheme.monoStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: TidnbColors.electricLime,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    this.valueColor = TidnbColors.offWhite,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TidnbTheme.monoStyle(
              fontSize: 12,
              color: TidnbColors.mutedText,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          textAlign: TextAlign.right,
          style: TidnbTheme.monoStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _LicensingCard extends StatelessWidget {
  const _LicensingCard({
    required this.isPro,
    required this.priceLabel,
    required this.onUpgrade,
    required this.onRestore,
  });

  final bool isPro;
  final String priceLabel;
  final VoidCallback onUpgrade;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final badgeColor = isPro
        ? TidnbColors.electricLime
        : TidnbColors.amberWarning;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TidnbColors.surface,
        border: Border.all(
          color: isPro ? TidnbColors.electricLime : TidnbColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CURRENT STATUS',
                style: TidnbTheme.monoStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: TidnbColors.mutedText,
                  letterSpacing: 1.2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15),
                  border: Border.all(color: badgeColor),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  isPro ? 'PRO LIFETIME [ACTIVE]' : 'FREE PILOT',
                  style: TidnbTheme.monoStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isPro
                ? 'Unlimited active cooling-off vaults.\nStoreKit / Google Play receipt verified locally.'
                : 'Active Vault Limit: 5 items concurrent.\nUpgrade once for lifetime unlimited vaults.',
            style: TidnbTheme.monoStyle(
              fontSize: 11,
              color: TidnbColors.mutedText,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: const Key('unlock_pro_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isPro
                    ? TidnbColors.surface
                    : TidnbColors.electricLime,
                foregroundColor: isPro
                    ? TidnbColors.electricLime
                    : TidnbColors.obsidian,
                side: isPro
                    ? const BorderSide(color: TidnbColors.electricLime)
                    : null,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              onPressed: onUpgrade,
              child: Text(
                isPro
                    ? 'PRO STATUS VERIFIED ✓'
                    : 'UNLOCK PRO LIFETIME — $priceLabel',
                style: TidnbTheme.monoStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: isPro
                      ? TidnbColors.electricLime
                      : TidnbColors.obsidian,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              key: const Key('restore_purchases_button'),
              onPressed: onRestore,
              child: Text(
                'RESTORE PURCHASES',
                style: TidnbTheme.monoStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: TidnbColors.mutedText,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationScheduleCard extends StatelessWidget {
  const _NotificationScheduleCard({
    required this.enabled,
    required this.hour,
    required this.minute,
    required this.onToggle,
    required this.onPickTime,
  });

  final bool enabled;
  final int hour;
  final int minute;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;

  String _formatTime() {
    final period = hour >= 12 ? 'PM' : 'AM';
    final h = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m $period';
  }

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
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DAILY RESTRAINT CHECK-IN',
                      style: TidnbTheme.monoStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: TidnbColors.offWhite,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Manifesto Rule 14: Evening reflection prompt.\n"Did you buy anything dumb today?"',
                      style: TidnbTheme.monoStyle(
                        fontSize: 10,
                        color: TidnbColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                key: const Key('daily_checkin_switch'),
                value: enabled,
                activeTrackColor: TidnbColors.electricLime,
                onChanged: onToggle,
              ),
            ],
          ),
          if (enabled) ...[
            const Divider(color: TidnbColors.border, height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'SCHEDULED TIME',
                  style: TidnbTheme.monoStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: TidnbColors.mutedText,
                  ),
                ),
                InkWell(
                  key: const Key('pick_notification_time_button'),
                  onTap: onPickTime,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: TidnbColors.surfaceElevated,
                      border: Border.all(color: TidnbColors.border),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 14,
                          color: TidnbColors.electricLime,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatTime(),
                          style: TidnbTheme.monoStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: TidnbColors.offWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DataPortabilityCard extends StatelessWidget {
  const _DataPortabilityCard({
    super.key,
    required this.onExportJson,
    required this.onExportCsv,
    required this.onImportJson,
  });

  final VoidCallback onExportJson;
  final VoidCallback onExportCsv;
  final VoidCallback onImportJson;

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
            'OFFLINE VAULT BACKUP & PORTABILITY',
            style: TidnbTheme.monoStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: TidnbColors.offWhite,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Export your decision ledger or restore from an offline backup.',
            style: TidnbTheme.monoStyle(
              fontSize: 10,
              color: TidnbColors.mutedText,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('export_json_button'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: TidnbColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  onPressed: onExportJson,
                  child: Text(
                    'EXPORT JSON',
                    style: TidnbTheme.monoStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: TidnbColors.offWhite,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  key: const Key('export_csv_button'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: TidnbColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  onPressed: onExportCsv,
                  child: Text(
                    'EXPORT CSV',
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
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              key: const Key('import_json_button'),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: TidnbColors.electricLime),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              onPressed: onImportJson,
              child: Text(
                'IMPORT VAULT BACKUP',
                style: TidnbTheme.monoStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: TidnbColors.electricLime,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImportBackupSheet extends StatefulWidget {
  const _ImportBackupSheet({required this.onImport});
  final Future<bool> Function(String jsonStr) onImport;

  @override
  State<_ImportBackupSheet> createState() => _ImportBackupSheetState();
}

class _ImportBackupSheetState extends State<_ImportBackupSheet> {
  final _controller = TextEditingController();
  bool _importing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _importing) return;
    setState(() => _importing = true);
    final ok = await widget.onImport(text);
    if (mounted) {
      if (ok) {
        HapticFeedback.mediumImpact();
        Navigator.of(context).pop();
      } else {
        setState(() => _importing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'IMPORT VAULT BACKUP',
              style: TidnbTheme.monoStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: TidnbColors.electricLime,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Paste your exported TIDNB JSON backup below to restore your baseline, urges, and clean days.',
              style: TidnbTheme.monoStyle(
                fontSize: 11,
                color: TidnbColors.mutedText,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('import_json_field'),
              controller: _controller,
              maxLines: 6,
              style: TidnbTheme.monoStyle(fontSize: 12),
              decoration: const InputDecoration(
                hintText: '{\n  "version": "1.0.0",\n  "baseline": { ... },\n  "urges": [ ... ]\n}',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('submit_import_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: TidnbColors.electricLime,
                  foregroundColor: TidnbColors.obsidian,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                onPressed: _importing ? null : _submit,
                child: Text(
                  _importing ? 'RESTORING...' : 'RESTORE VAULT',
                  style: TidnbTheme.monoStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: TidnbColors.obsidian,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({required this.label, required this.value});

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
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: TidnbColors.offWhite,
          ),
        ),
      ],
    );
  }
}

class _RecalibrateBaselineSheet extends StatefulWidget {
  const _RecalibrateBaselineSheet({
    required this.baseline,
    required this.onSave,
  });

  final UserBaseline baseline;
  final Future<void> Function(
    double income,
    double commitments,
    double freeHours,
  )
  onSave;

  @override
  State<_RecalibrateBaselineSheet> createState() =>
      _RecalibrateBaselineSheetState();
}

class _RecalibrateBaselineSheetState extends State<_RecalibrateBaselineSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _incomeController;
  late final TextEditingController _commitmentsController;
  late final TextEditingController _freeHoursController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _incomeController = TextEditingController(
      text: widget.baseline.monthlyTakeHome.toStringAsFixed(0),
    );
    _commitmentsController = TextEditingController(
      text: widget.baseline.fixedCommitments.toStringAsFixed(0),
    );
    _freeHoursController = TextEditingController(
      text: widget.baseline.freeHoursPerWeek.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _incomeController.dispose();
    _commitmentsController.dispose();
    _freeHoursController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) return;
    setState(() => _saving = true);

    final income = double.parse(_incomeController.text.trim());
    final commitments = double.parse(_commitmentsController.text.trim());
    final freeHours = double.parse(_freeHoursController.text.trim());

    try {
      await widget.onSave(income, commitments, freeHours);
      if (mounted) {
        HapticFeedback.mediumImpact();
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'RECALIBRATE BASELINE',
                style: TidnbTheme.monoStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: TidnbColors.electricLime,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Update your 3 numbers to recalculate all life-energy rates.',
                style: TidnbTheme.monoStyle(
                  fontSize: 11,
                  color: TidnbColors.mutedText,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('recalibrate_income_field'),
                controller: _incomeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TidnbTheme.monoStyle(fontSize: 14),
                decoration: const InputDecoration(
                  labelText: 'MONTHLY TAKE-HOME INCOME (₹)',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  final parsed = double.tryParse(val?.trim() ?? '');
                  if (parsed == null || !parsed.isFinite || parsed <= 0) {
                    return 'Enter valid income';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('recalibrate_commitments_field'),
                controller: _commitmentsController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TidnbTheme.monoStyle(fontSize: 14),
                decoration: const InputDecoration(
                  labelText: 'FIXED MONTHLY COMMITMENTS (₹)',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  final parsed = double.tryParse(val?.trim() ?? '');
                  if (parsed == null || !parsed.isFinite || parsed < 0) {
                    return 'Enter valid commitments';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('recalibrate_free_hours_field'),
                controller: _freeHoursController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TidnbTheme.monoStyle(fontSize: 14),
                decoration: const InputDecoration(
                  labelText: 'FREE HOURS PER WEEK',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  final parsed = double.tryParse(val?.trim() ?? '');
                  if (parsed == null ||
                      !parsed.isFinite ||
                      parsed < 0 ||
                      parsed > 168) {
                    return 'Enter realistic free hours (0–168)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: const Key('save_recalibration_button'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TidnbColors.electricLime,
                    foregroundColor: TidnbColors.obsidian,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  onPressed: _saving ? null : _submit,
                  child: Text(
                    _saving ? 'SAVING...' : 'SAVE & RECALCULATE',
                    style: TidnbTheme.monoStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: TidnbColors.obsidian,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
