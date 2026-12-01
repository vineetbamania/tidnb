import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tidnb_theme.dart';
import '../../state/tidnb_controller.dart';
import '../logging/log_urge_sheet.dart';
import '../settings/settings_screen.dart';
import '../vault_drawer/vault_trends_screen.dart';
import 'widgets/hero_metric_header.dart';
import 'widgets/vault_item_card.dart';

/// Surface 1: Home Screen (Single Focus View).
/// Editorial, distraction-free dashboard showing strictly 3 elements:
/// 1) Hero Metric (Top)
/// 2) Active Cooling-Off Vaults (Middle)
/// 3) Primary Action Button (Bottom)
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    this.now,
    this.onOpenLogUrge,
  });

  final TidnbController controller;
  final DateTime? now;
  final VoidCallback? onOpenLogUrge;

  void _openLogUrgeSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
    final externalOpen = onOpenLogUrge;
    if (externalOpen != null) {
      externalOpen();
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TidnbColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
      ),
      builder: (_) => LogUrgeSheet(controller: controller),
    );
  }

  void _openVaultDrawer(BuildContext context) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VaultTrendsScreen(controller: controller),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(controller: controller),
      ),
    );
  }

  Future<void> _handleMarkBought(BuildContext context, String urgeId) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await controller.markBought(urgeId);
    } on StateError {
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Clock discrepancy detected. Vault unlock is temporarily frozen.',
          ),
          backgroundColor: TidnbColors.surfaceElevated,
        ),
      );
    } catch (_) {
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Unable to mark urge as bought right now.'),
          backgroundColor: TidnbColors.surfaceElevated,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = this.now ?? DateTime.now();
    final vaults = controller.activeVaults;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'TIDNB',
          style: TidnbTheme.monoStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 3.0,
          ),
        ),
        actions: [
          IconButton(
            key: const Key('open_settings_button'),
            tooltip: 'Machine Config & Settings',
            onPressed: () => _openSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            key: const Key('open_vault_drawer_button'),
            tooltip: 'Vault & Trends',
            onPressed: () => _openVaultDrawer(context),
            icon: const Icon(Icons.layers_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (controller.isClockTampered) ...[
                Container(
                  key: const Key('clock_tamper_banner'),
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: TidnbColors.safetyVermilion.withValues(alpha: 0.14),
                    border: Border.all(color: TidnbColors.safetyVermilion),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    '⚠️ CLOCK DISCREPANCY DETECTED • VAULT UNLOCKS FROZEN',
                    style: TidnbTheme.monoStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: TidnbColors.safetyVermilion,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
              // 1. Hero Metric (Top)
              HeroMetricHeader(
                savedThisMonth: controller.savedThisMonth,
                freedomDays: controller.freedomDaysThisMonth,
                showFreedomDays: controller.showFreedomDays,
                onToggle: controller.toggleHeroMetric,
              ),
              const SizedBox(height: 24),
              // 2. Active Cooling-Off Vaults (Middle)
              Text(
                'ACTIVE COOLING-OFF VAULTS (${vaults.length})',
                style: TidnbTheme.monoStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: TidnbColors.mutedText,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: vaults.isEmpty
                    ? Center(
                        child: Text(
                          'VAULT CLEAR.\nLOG AN URGE BEFORE YOU BUY.',
                          textAlign: TextAlign.center,
                          style: TidnbTheme.monoStyle(
                            fontSize: 12,
                            color: TidnbColors.mutedText,
                            letterSpacing: 1.2,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: vaults.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = vaults[index];
                          return VaultItemCard(
                            item: item,
                            now: now,
                            isClockTampered: controller.isClockTampered,
                            onKillUrge: () => controller.killUrge(item.id),
                            onMarkBought: () =>
                                _handleMarkBought(context, item.id),
                            onIncrementCraving: () =>
                                controller.incrementCraving(item.id),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 16),
              // 3. Primary Action Button (Bottom thumb zone)
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  key: const Key('log_urge_button'),
                  onPressed: () => _openLogUrgeSheet(context),
                  child: const Text('+ Log an Urge'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
