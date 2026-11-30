import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tidnb_theme.dart';
import '../../../domain/models/urge_item.dart';

/// High-contrast editorial brutalist verdict stamp badge (`EMI TRAP`, `DUST COLLECTOR`, etc.).
/// Features razor-sharp borders, all-caps monospace typography, and optional tactile stamp tilt.
class VerdictStampBadge extends StatelessWidget {
  const VerdictStampBadge({
    super.key,
    required this.verdict,
    this.isHero = false,
    this.isSlanted = false,
  });

  final VerdictStamp verdict;
  final bool isHero;
  final bool isSlanted;

  Color get _accentColor {
    switch (verdict) {
      case VerdictStamp.emiTrap:
        return TidnbColors.safetyVermilion;
      case VerdictStamp.dustCollector:
        return TidnbColors.amberWarning;
      case VerdictStamp.fantasySelf:
        return TidnbColors.safetyVermilion;
      case VerdictStamp.legitNeed:
        return TidnbColors.electricLime;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _accentColor;
    final padding = isHero
        ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8)
        : const EdgeInsets.symmetric(horizontal: 8, vertical: 4);

    final textStyle = TidnbTheme.monoStyle(
      fontSize: isHero ? 14 : 10,
      fontWeight: FontWeight.w900,
      color: color,
      letterSpacing: isHero ? 2.0 : 1.2,
    );

    Widget badge = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isHero ? 0.18 : 0.12),
        border: Border.all(color: color, width: isHero ? 2.0 : 1.2),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(verdict.stampLabel, style: textStyle),
    );

    if (isSlanted) {
      badge = Transform.rotate(
        angle:
            -3.0 * (math.pi / 180.0), // -3 degrees subtle physical stamp tilt
        child: badge,
      );
    }

    return badge;
  }
}
