import 'package:material_ui/material_ui.dart';

/// "Bold Look" editorial brutalist visual identity for TIDNB.
class TidnbColors {
  TidnbColors._();

  static const Color obsidian = Color(0xFF0D0D0D);
  static const Color surface = Color(0xFF161616);
  static const Color surfaceElevated = Color(0xFF1F1F1F);
  static const Color border = Color(0xFF2B2B2B);
  static const Color offWhite = Color(0xFFF5F5F0);
  static const Color mutedText = Color(0xFF9A9A92);
  static const Color safetyVermilion = Color(0xFFFF4500);
  static const Color electricLime = Color(0xFFCCFF00);
  static const Color amberWarning = Color(0xFFFFB000);
}

class TidnbTheme {
  TidnbTheme._();

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle monoStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    Color color = TidnbColors.offWhite,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Courier',
      fontFamilyFallback: const ['SF Mono', 'RobotoMono', 'monospace'],
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      fontFeatures: tabularFigures,
    );
  }

  static ThemeData darkTheme() {
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: TidnbColors.electricLime,
      onPrimary: TidnbColors.obsidian,
      secondary: TidnbColors.safetyVermilion,
      onSecondary: TidnbColors.offWhite,
      surface: TidnbColors.surface,
      onSurface: TidnbColors.offWhite,
      error: TidnbColors.safetyVermilion,
      onError: TidnbColors.offWhite,
      outline: TidnbColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: TidnbColors.obsidian,
      canvasColor: TidnbColors.obsidian,
      dividerColor: TidnbColors.border,
      appBarTheme: const AppBarTheme(
        backgroundColor: TidnbColors.obsidian,
        foregroundColor: TidnbColors.offWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.5,
          color: TidnbColors.offWhite,
          height: 1.0,
        ),
        displayMedium: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.0,
          color: TidnbColors.offWhite,
          height: 1.05,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: TidnbColors.offWhite,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: TidnbColors.offWhite,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: TidnbColors.offWhite,
        ),
        bodyMedium: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: TidnbColors.mutedText,
        ),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: TidnbColors.offWhite,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: TidnbColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
          borderSide: BorderSide(color: TidnbColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
          borderSide: BorderSide(color: TidnbColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
          borderSide: BorderSide(color: TidnbColors.electricLime, width: 1.5),
        ),
        labelStyle: TextStyle(color: TidnbColors.mutedText),
        hintStyle: TextStyle(color: TidnbColors.mutedText),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: TidnbColors.electricLime,
          foregroundColor: TidnbColors.obsidian,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}
