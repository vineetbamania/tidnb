import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tidnb_theme.dart';
import '../../../domain/models/urge_item.dart';

/// High-contrast verdict stamp pill (`EMI TRAP`, `DUST COLLECTOR`, `FANTASY SELF`, `LEGIT NEED`).
class VerdictStampBadge extends StatelessWidget {
  const VerdictStampBadge({super.key, required this.verdict});

  final VerdictStamp verdict;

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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color, width: 1.2),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        verdict.stampLabel,
        style: TidnbTheme.monoStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
