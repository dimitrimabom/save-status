// SAVE STATUS — Flutter theme generated from design/tokens/tokens.json.
// Starting point for the recommended Flutter stack. If you pick another stack,
// use tokens.json as the source of truth instead.
//
// Fonts: add Inter and Manrope (google_fonts package or bundled .ttf).

import 'package:flutter/material.dart';

class SsColors {
  const SsColors({
    required this.forest,
    required this.primary,
    required this.primary700,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.surfaceSecondary,
    required this.outline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.error,
    required this.warning,
    required this.info,
    required this.fill,
  });

  final Color forest, primary, primary700, onPrimary, background, surface,
      surfaceSecondary, outline, textPrimary, textSecondary, textDisabled,
      error, warning, info, fill;

  static const light = SsColors(
    forest: Color(0xFF142D24),
    primary: Color(0xFF168C55),
    primary700: Color(0xFF127A4A), // text + filled buttons (AA)
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFF5F7F6),
    surface: Color(0xFFFFFFFF),
    surfaceSecondary: Color(0xFFE8F2EC),
    outline: Color(0xFFDCE4DF),
    textPrimary: Color(0xFF18221C),
    textSecondary: Color(0xFF68746D),
    textDisabled: Color(0xFFA0AAA4),
    error: Color(0xFFBA1A1A),
    warning: Color(0xFFE5A000),
    info: Color(0xFF3278B7),
    fill: Color(0x1F76807A),
  );

  static const dark = SsColors(
    forest: Color(0xFF030504),
    primary: Color(0xFF4CC08A),
    primary700: Color(0xFF4CC08A),
    onPrimary: Color(0xFF06261A),
    background: Color(0xFF050807),
    surface: Color(0xFF0C1210),
    surfaceSecondary: Color(0xFF132019),
    outline: Color(0xFF1B2621),
    textPrimary: Color(0xFFE6EEE9),
    textSecondary: Color(0xFF97A59D),
    textDisabled: Color(0xFF55625B),
    error: Color(0xFFFFB4AB),
    warning: Color(0xFFF5C451),
    info: Color(0xFF9CC9F5),
    fill: Color(0x1FA0AFA6),
  );
}

class SsSpace {
  static const xxs = 4.0, xs = 8.0, s = 12.0, m = 16.0, l = 20.0, xl = 24.0,
      xxl = 32.0, xxxl = 40.0;
  static const screenMargin = 20.0, screenMarginCompact = 16.0;
  static const gridGapAndroid = 4.0, gridGapIos = 2.0;
}

class SsRadius {
  static const chip = 8.0, tile = 10.0, iosList = 12.0, card = 16.0,
      sheet = 28.0, dialog = 28.0;
}

class SsMotion {
  static const page = Duration(milliseconds: 300);
  static const selection = Duration(milliseconds: 150);
  static const downloadConfirm = Duration(milliseconds: 400);
  static const sourceConnected = Duration(milliseconds: 250);
  static const sheetEnter = Duration(milliseconds: 300);
  static const sheetExit = Duration(milliseconds: 200);
  static const standard = Cubic(0.2, 0, 0, 1);
  static const emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);
  static const emphasizedAccelerate = Cubic(0.3, 0, 0.8, 0.15);
}

TextTheme _textTheme(SsColors c) {
  TextStyle s(String f, FontWeight w, double size, double lh, double ls, [Color? col]) =>
      TextStyle(fontFamily: f, fontWeight: w, fontSize: size, height: lh / size,
          letterSpacing: ls, color: col ?? c.textPrimary);
  return TextTheme(
    displayMedium: s('Manrope', FontWeight.w800, 40, 48, -0.5),
    headlineMedium: s('Manrope', FontWeight.w800, 28, 34, -0.3),
    titleLarge: s('Manrope', FontWeight.w700, 22, 28, 0),
    titleMedium: s('Manrope', FontWeight.w700, 16, 24, 0),
    bodyLarge: s('Inter', FontWeight.w400, 16, 24, 0),
    bodyMedium: s('Inter', FontWeight.w400, 14, 20, 0),
    labelLarge: s('Inter', FontWeight.w600, 14, 20, 0.1),
    bodySmall: s('Inter', FontWeight.w500, 12, 16, 0.2, c.textSecondary),
  );
}

ThemeData ssTheme(Brightness b) {
  final c = b == Brightness.light ? SsColors.light : SsColors.dark;
  final scheme = ColorScheme(
    brightness: b,
    primary: c.primary700,
    onPrimary: c.onPrimary,
    primaryContainer: c.surfaceSecondary,
    onPrimaryContainer: c.textPrimary,
    secondary: c.primary,
    onSecondary: c.onPrimary,
    secondaryContainer: c.surfaceSecondary,
    onSecondaryContainer: c.textPrimary,
    error: c.error,
    onError: b == Brightness.light ? Colors.white : const Color(0xFF690005),
    surface: c.surface,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    surfaceContainerLowest: c.background,
    surfaceContainerHighest: c.surfaceSecondary,
    outline: c.outline,
    outlineVariant: c.outline,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    fontFamily: 'Inter',
    textTheme: _textTheme(c),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SsRadius.card),
        side: BorderSide(color: c.outline),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.primary700,
        foregroundColor: c.onPrimary,
        minimumSize: const Size(48, 48),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SsRadius.chip)),
      side: BorderSide(color: c.outline),
      selectedColor: c.surfaceSecondary,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 80,
      backgroundColor: c.surface,
      indicatorColor: c.surfaceSecondary,
      elevation: 0,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Color(0xFF18221C),
      contentTextStyle: TextStyle(color: Color(0xFFE4ECE7), fontSize: 14),
      behavior: SnackBarBehavior.floating,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(SsRadius.sheet)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SsRadius.dialog)),
    ),
    dividerColor: c.outline,
  );
}
