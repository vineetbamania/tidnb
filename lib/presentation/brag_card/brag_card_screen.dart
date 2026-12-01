import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme/tidnb_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/models/urge_item.dart';
import '../../domain/models/user_baseline.dart';

enum BragCardMode { freedom, lifeEnergy }

enum BragCardAspectRatio { story9x16, square1x1 }

typedef BragCardShareHandler = Future<void> Function(
  Uint8List pngBytes,
  String shareText,
  String fileBaseName,
  Rect? sharePositionOrigin,
);

typedef BragCardSaveHandler = Future<void> Function(
  Uint8List pngBytes,
  String fileBaseName,
);

/// Surface 4: "Survived the Urge" Social Brag Card Generator.
/// Generates privacy-safe, high-contrast Neo-Brutalist trophy receipts
/// celebrating defeated impulses without exposing bank balances.
class BragCardScreen extends StatefulWidget {
  const BragCardScreen({
    super.key,
    required this.item,
    this.baseline,
    this.onShareImage,
    this.onSaveImage,
    @visibleForTesting this.tempDirectoryProvider,
  });

  final UrgeItem item;
  final UserBaseline? baseline;
  final BragCardShareHandler? onShareImage;
  final BragCardSaveHandler? onSaveImage;
  final Future<Directory> Function()? tempDirectoryProvider;

  @override
  State<BragCardScreen> createState() => _BragCardScreenState();
}

class _BragCardScreenState extends State<BragCardScreen> {
  final GlobalKey _cardBoundaryKey = GlobalKey();
  final GlobalKey _shareButtonKey = GlobalKey();
  BragCardMode _mode = BragCardMode.freedom;
  BragCardAspectRatio _aspectRatio = BragCardAspectRatio.story9x16;
  bool _isExporting = false;

  double get _safePrice =>
      widget.item.price.isFinite ? math.max(0.0, widget.item.price) : 0.0;

  double get _freedomDays {
    final b = widget.baseline;
    if (b == null || b.dailyWalkAwayRate <= 0) {
      return _safePrice / 5000.0;
    }
    return _safePrice / b.dailyWalkAwayRate;
  }

  double get _workingHours {
    final b = widget.baseline;
    if (b == null || b.hourlyLifeEnergyRate <= 0) {
      return _safePrice / 625.0;
    }
    return _safePrice / b.hourlyLifeEnergyRate;
  }

  String _generateShareText() {
    final formattedPrice = CurrencyFormatter.formatExact(_safePrice);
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

  String _buildFileBaseName() {
    final sanitizedTitle = widget.item.title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final slug = sanitizedTitle.isEmpty ? 'item' : sanitizedTitle;
    return 'tidnb_trophy_${slug}_${widget.item.id}';
  }

  Rect? _getShareOrigin() {
    final renderObject = _shareButtonKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      final size = renderObject.size;
      if (size.width > 0 && size.height > 0) {
        return renderObject.localToGlobal(Offset.zero) & size;
      }
    }
    return null;
  }

  Future<Uint8List?> _captureCardPngBytes() async {
    final renderObject = _cardBoundaryKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) {
      return null;
    }
    final image = await renderObject.toImage(pixelRatio: 3.0);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        return null;
      }
      final bytes = byteData.buffer.asUint8List();
      return bytes.isEmpty ? null : bytes;
    } finally {
      image.dispose();
    }
  }

  Future<void> _defaultShareImage(
    Uint8List pngBytes,
    String shareText,
    String fileBaseName,
    Rect? sharePositionOrigin,
  ) async {
    final tempDir =
        await (widget.tempDirectoryProvider ?? getTemporaryDirectory)();
    final file = File('${tempDir.path}/$fileBaseName.png');
    try {
      for (final entity in tempDir.listSync()) {
        if (entity is File &&
            entity.path.contains('tidnb_trophy_') &&
            entity.path.endsWith('.png') &&
            entity.path != file.path) {
          entity.deleteSync();
        }
      }
    } catch (_) {
      // Non-fatal temp cache pruning failure.
    }
    await file.writeAsBytes(pngBytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(file.path, mimeType: 'image/png', name: '$fileBaseName.png'),
        ],
        text: shareText,
        subject: 'TIDNB Trophy: ${widget.item.title}',
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }

  Future<void> _defaultSaveImage(
    Uint8List pngBytes,
    String fileBaseName,
  ) async {
    await Gal.putImageBytes(pngBytes, name: fileBaseName);
  }

  void _showSnackBar(ScaffoldMessengerState messenger, String message) {
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: TidnbColors.surfaceElevated,
      ),
    );
  }

  Future<void> _shareCard(BuildContext context) async {
    if (_isExporting) return;
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isExporting = true);

    try {
      final bytes = await _captureCardPngBytes();
      if (bytes == null) {
        if (!mounted) return;
        _showSnackBar(messenger, 'Rendering trophy card... Please try again.');
        return;
      }

      final text = _generateShareText();
      await Clipboard.setData(ClipboardData(text: text));

      final shareHandler = widget.onShareImage ?? _defaultShareImage;
      await shareHandler(bytes, text, _buildFileBaseName(), _getShareOrigin());

      if (!mounted) return;
      _showSnackBar(
        messenger,
        'Trophy PNG ready to share! Caption copied to clipboard.',
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(messenger, 'Unable to open share sheet for Trophy PNG.');
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _savePng(BuildContext context) async {
    if (_isExporting) return;
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isExporting = true);

    try {
      final bytes = await _captureCardPngBytes();
      if (bytes == null) {
        if (!mounted) return;
        _showSnackBar(messenger, 'Rendering trophy card... Please try again.');
        return;
      }

      final saveHandler = widget.onSaveImage ?? _defaultSaveImage;
      await saveHandler(bytes, _buildFileBaseName());

      if (!mounted) return;
      final sizeKb = (bytes.lengthInBytes / 1024).toStringAsFixed(0);
      _showSnackBar(
        messenger,
        'Trophy PNG saved to Photos/Gallery! ($sizeKb KB)',
      );
    } on GalException catch (e) {
      if (!mounted) return;
      final message = e.type == GalExceptionType.permissionDenied
          ? 'Photo library permission denied. Allow Photos access or use SHARE STORY ↗.'
          : 'Could not save Trophy PNG (${e.type.name}). Try SHARE STORY ↗.';
      _showSnackBar(messenger, message);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        messenger,
        'Could not save Trophy PNG to gallery. Try SHARE STORY ↗.',
      );
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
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
                    safePrice: _safePrice,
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
                    child: Container(
                      key: _shareButtonKey,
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
                        onPressed: _isExporting
                            ? null
                            : () => _shareCard(context),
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
                      onPressed: _isExporting ? null : () => _savePng(context),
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
    required this.safePrice,
    required this.mode,
    required this.aspectRatio,
    required this.freedomDays,
    required this.workingHours,
  });

  final UrgeItem item;
  final double safePrice;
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
                      text: '${CurrencyFormatter.formatExact(safePrice)} ',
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
