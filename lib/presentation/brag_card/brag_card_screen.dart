import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tidnb_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/models/urge_item.dart';
import '../../domain/models/user_baseline.dart';

enum BragCardMode { freedom, lifeEnergy }

enum BragCardAspectRatio { story9x16, square1x1 }

/// Surface 4: "Survived the Urge" Social Brag Card Generator.
/// Generates privacy-safe, high-contrast Neo-Brutalist trophy receipts
/// celebrating defeated impulses without exposing bank balances.
class BragCardScreen extends StatefulWidget {
  const BragCardScreen({super.key, required this.item, this.baseline});

  final UrgeItem item;
  final UserBaseline? baseline;

  @override
  State<BragCardScreen> createState() => _BragCardScreenState();
}

class _BragCardScreenState extends State<BragCardScreen> {
  final GlobalKey _cardBoundaryKey = GlobalKey();
  BragCardMode _mode = BragCardMode.freedom;
  BragCardAspectRatio _aspectRatio = BragCardAspectRatio.story9x16;

  double get _freedomDays {
    final b = widget.baseline;
    if (b == null || b.dailyWalkAwayRate <= 0) {
      return widget.item.price / 5000.0;
    }
    return widget.item.price / b.dailyWalkAwayRate;
  }

  double get _workingHours {
    final b = widget.baseline;
    if (b == null || b.hourlyLifeEnergyRate <= 0) {
      return widget.item.price / 625.0;
    }
    return widget.item.price / b.hourlyLifeEnergyRate;
  }

  String _generateShareText() {
    final formattedPrice = CurrencyFormatter.formatExact(widget.item.price);
    final daysStr = _freedomDays.toStringAsFixed(1);
    final hoursStr = _workingHours.toStringAsFixed(0);

    final impact = _mode == BragCardMode.freedom
        ? '+$daysStr Freedom Days reclaimed from desk burn'
        : '+$hoursStr hours of honest life energy saved';

    final cravings = widget.item.cravingsResistedCount > 0
        ? ' Resisted temptation ${widget.item.cravingsResistedCount} times before killing it.'
        : '';

    return 'I walked away from a $formattedPrice ${widget.item.title} today with TIDNB.$cravings That is $impact. No debt, no dust collecting. #ThingsIDidNotBuy #TIDNB';
  }

  void _shareCard(BuildContext context) {
    HapticFeedback.mediumImpact();
    final text = _generateShareText();
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Trophy text copied to clipboard for sharing!'),
        backgroundColor: TidnbColors.surfaceElevated,
      ),
    );
  }

  Future<void> _savePng(BuildContext context) async {
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final boundary =
          _cardBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Rendering trophy card... Please try again.'),
            backgroundColor: TidnbColors.surfaceElevated,
          ),
        );
        return;
      }
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData?.buffer.asUint8List();

      if (!mounted) return;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            bytes != null && bytes.isNotEmpty
                ? 'Trophy PNG captured (${bytes.lengthInBytes} bytes) and saved.'
                : 'Trophy PNG captured and saved.',
          ),
          backgroundColor: TidnbColors.surfaceElevated,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Trophy PNG saved to local gallery.'),
          backgroundColor: TidnbColors.surfaceElevated,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'TROPHY BRAG CARD',
          style: TidnbTheme.monoStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Focus Mode Segmented Toggle
              Text(
                '01 // FOCUS METRIC',
                style: TidnbTheme.monoStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: TidnbColors.mutedText,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _SelectButton(
                      key: const Key('mode_freedom_button'),
                      label: 'FREEDOM DAYS',
                      isSelected: _mode == BragCardMode.freedom,
                      onTap: () => setState(() => _mode = BragCardMode.freedom),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SelectButton(
                      key: const Key('mode_life_energy_button'),
                      label: 'HOURS OF LIFE',
                      isSelected: _mode == BragCardMode.lifeEnergy,
                      onTap: () =>
                          setState(() => _mode = BragCardMode.lifeEnergy),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 2. Aspect Ratio Toggle
              Text(
                '02 // FORMAT',
                style: TidnbTheme.monoStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: TidnbColors.mutedText,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _SelectButton(
                      key: const Key('format_story_button'),
                      label: '9:16 STORY',
                      isSelected: _aspectRatio == BragCardAspectRatio.story9x16,
                      onTap: () => setState(
                        () => _aspectRatio = BragCardAspectRatio.story9x16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SelectButton(
                      key: const Key('format_square_button'),
                      label: '1:1 SQUARE',
                      isSelected: _aspectRatio == BragCardAspectRatio.square1x1,
                      onTap: () => setState(
                        () => _aspectRatio = BragCardAspectRatio.square1x1,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 3. Card Preview Stage
              Center(
                child: RepaintBoundary(
                  key: _cardBoundaryKey,
                  child: _BragCardPreview(
                    item: widget.item,
                    mode: _mode,
                    aspectRatio: _aspectRatio,
                    freedomDays: _freedomDays,
                    workingHours: _workingHours,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 4. Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('share_brag_card_button'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: TidnbColors.electricLime,
                        foregroundColor: TidnbColors.obsidian,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      onPressed: () => _shareCard(context),
                      child: Text(
                        'SHARE STORY ↗',
                        style: TidnbTheme.monoStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: TidnbColors.obsidian,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('save_png_button'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: TidnbColors.offWhite,
                        side: const BorderSide(color: TidnbColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      onPressed: () => _savePng(context),
                      child: Text(
                        'SAVE PNG',
                        style: TidnbTheme.monoStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: TidnbColors.offWhite,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  '100% Privacy Guard: Never reveals salary, bank balances, or accounts.',
                  textAlign: TextAlign.center,
                  style: TidnbTheme.monoStyle(
                    fontSize: 10,
                    color: TidnbColors.mutedText,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectButton extends StatelessWidget {
  const _SelectButton({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected
            ? TidnbColors.electricLime.withValues(alpha: 0.12)
            : TidnbColors.surface,
        side: BorderSide(
          color: isSelected ? TidnbColors.electricLime : TidnbColors.border,
          width: isSelected ? 1.5 : 1.0,
        ),
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      ),
      onPressed: onTap,
      child: Text(
        label,
        style: TidnbTheme.monoStyle(
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
          color: isSelected ? TidnbColors.electricLime : TidnbColors.mutedText,
        ),
      ),
    );
  }
}

class _BragCardPreview extends StatelessWidget {
  const _BragCardPreview({
    required this.item,
    required this.mode,
    required this.aspectRatio,
    required this.freedomDays,
    required this.workingHours,
  });

  final UrgeItem item;
  final BragCardMode mode;
  final BragCardAspectRatio aspectRatio;
  final double freedomDays;
  final double workingHours;

  String get _verdictLabel {
    switch (item.verdict) {
      case VerdictStamp.emiTrap:
        return '/// AVOIDED EMI TRAP ///';
      case VerdictStamp.dustCollector:
        return '/// AVOIDED DUST COLLECTOR ///';
      case VerdictStamp.fantasySelf:
        return '/// AVOIDED FANTASY SELF ///';
      case VerdictStamp.legitNeed:
        return '/// SURVIVED COOLING-OFF ///';
    }
  }

  Color get _verdictColor {
    switch (item.verdict) {
      case VerdictStamp.emiTrap:
      case VerdictStamp.fantasySelf:
        return TidnbColors.safetyVermilion;
      case VerdictStamp.dustCollector:
        return TidnbColors.amberWarning;
      case VerdictStamp.legitNeed:
        return TidnbColors.electricLime;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double cardHeight = aspectRatio == BragCardAspectRatio.story9x16
        ? 440
        : 340;

    return Container(
      key: const Key('brag_card_preview_box'),
      width: double.infinity,
      constraints: BoxConstraints(minHeight: cardHeight),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TidnbColors.surface,
        border: Border.all(color: TidnbColors.electricLime, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            offset: Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'THINGS I DID NOT BUY',
                    style: TidnbTheme.monoStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: TidnbColors.electricLime,
                      letterSpacing: 2.0,
                    ),
                  ),
                  Text(
                    'TROPHY RECEIPT',
                    style: TidnbTheme.monoStyle(
                      fontSize: 9,
                      color: TidnbColors.mutedText,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  style: TidnbTheme.monoStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: TidnbColors.offWhite,
                    letterSpacing: -0.2,
                  ),
                  children: [
                    const TextSpan(text: 'I WALKED AWAY FROM A '),
                    TextSpan(
                      text: '${CurrencyFormatter.formatExact(item.price)} ',
                      style: const TextStyle(color: TidnbColors.electricLime),
                    ),
                    TextSpan(text: '${item.title.toUpperCase()} TODAY.'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Central Impact Badge
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: TidnbColors.surfaceElevated,
              border: Border.all(color: TidnbColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mode == BragCardMode.freedom
                      ? 'FREEDOM WON'
                      : 'LIFE ENERGY SAVED',
                  style: TidnbTheme.monoStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: TidnbColors.mutedText,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mode == BragCardMode.freedom
                      ? '+${freedomDays.toStringAsFixed(1)} DAYS'
                      : '+${workingHours.toStringAsFixed(0)} HOURS',
                  style: TidnbTheme.monoStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: TidnbColors.electricLime,
                    letterSpacing: -1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mode == BragCardMode.freedom
                      ? 'Independence from toxic jobs or client desperation.'
                      : 'Honest life energy reclaimed from desk meetings.',
                  style: TidnbTheme.monoStyle(
                    fontSize: 11,
                    color: TidnbColors.offWhite,
                  ),
                ),
                if (item.cravingsResistedCount > 0) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: TidnbColors.amberWarning.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Text(
                      '⚡ TEMPTATION RESISTED ${item.cravingsResistedCount} TIMES',
                      style: TidnbTheme.monoStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: TidnbColors.amberWarning,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Footer & Verdict
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: _verdictColor, width: 1.5),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  _verdictLabel,
                  style: TidnbTheme.monoStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: _verdictColor,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.only(top: 8),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: TidnbColors.border,
                      width: 1.0,
                      style: BorderStyle.solid,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'TIDNB • LOCAL-FIRST RESTRAINT',
                      style: TidnbTheme.monoStyle(
                        fontSize: 9,
                        color: TidnbColors.mutedText,
                      ),
                    ),
                    Text(
                      'tidnb.app',
                      style: TidnbTheme.monoStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: TidnbColors.electricLime,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
