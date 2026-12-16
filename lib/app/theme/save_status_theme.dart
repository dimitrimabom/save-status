import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'tokens.dart';

abstract final class SsFonts {
  static const brand = 'Manrope';
  static const ui = 'Inter';
}

// Both fonts ship as variable fonts: the weight is applied through the 'wght' axis.
TextStyle ssStyle(
  String family,
  FontWeight weight,
  double size,
  double lineHeight, {
  double letterSpacing = 0,
  Color? color,
}) =>
    TextStyle(
      fontFamily: family,
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      fontSize: size,
      height: lineHeight / size,
      letterSpacing: letterSpacing,
      color: color,
    );

abstract final class SsText {
  static final display = ssStyle(SsFonts.brand, FontWeight.w800, 40, 48, letterSpacing: -0.5);
  static final headline = ssStyle(SsFonts.brand, FontWeight.w800, 28, 34, letterSpacing: -0.3);
  static final titleL = ssStyle(SsFonts.brand, FontWeight.w700, 22, 28);
  static final title = ssStyle(SsFonts.brand, FontWeight.w700, 16, 24);
  static final body = ssStyle(SsFonts.ui, FontWeight.w400, 16, 24);
  static final bodyS = ssStyle(SsFonts.ui, FontWeight.w400, 14, 20);
  static final label = ssStyle(SsFonts.ui, FontWeight.w600, 14, 20, letterSpacing: 0.1);
  static final caption = ssStyle(SsFonts.ui, FontWeight.w500, 12, 16, letterSpacing: 0.2);
  static final iosLargeTitle = ssStyle(SsFonts.brand, FontWeight.w800, 34, 41, letterSpacing: -0.3);

  /// Two words, as written: "Save Status".
  static final wordmark = ssStyle(SsFonts.brand, FontWeight.w800, 17, 22, letterSpacing: -0.2);
  static final button = ssStyle(SsFonts.ui, FontWeight.w600, 15, 20);
}

TextTheme _textTheme(SsColors c) => TextTheme(
      displayMedium: SsText.display.copyWith(color: c.textPrimary),
      headlineMedium: SsText.headline.copyWith(color: c.textPrimary),
      titleLarge: SsText.titleL.copyWith(color: c.textPrimary),
      titleMedium: SsText.title.copyWith(color: c.textPrimary),
      bodyLarge: SsText.body.copyWith(color: c.textPrimary),
      bodyMedium: SsText.bodyS.copyWith(color: c.textPrimary),
      labelLarge: SsText.label.copyWith(color: c.textPrimary),
      bodySmall: SsText.caption.copyWith(color: c.textSecondary),
      labelMedium: SsText.caption.copyWith(color: c.textSecondary),
    );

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
    scrim: c.scrim,
  );

  final navLabel = SsText.caption.copyWith(letterSpacing: 0);

  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    extensions: [c],
    scaffoldBackgroundColor: c.background,
    fontFamily: SsFonts.ui,
    textTheme: _textTheme(c),
    dividerColor: c.outline,
    appBarTheme: AppBarTheme(
      toolbarHeight: SsLayout.androidTopAppBar,
      backgroundColor: c.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: c.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: SsText.titleL.copyWith(color: c.textPrimary),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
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
        padding: const EdgeInsets.symmetric(horizontal: SsSpace.xl),
        shape: const StadiumBorder(),
        textStyle: SsText.button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.textPrimary,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: SsSpace.xl),
        side: BorderSide(color: c.outline),
        shape: const StadiumBorder(),
        textStyle: SsText.button,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.primary700,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: SsSpace.s),
        textStyle: SsText.button,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: c.surfaceSecondary,
        selectedForegroundColor: c.textPrimary,
        foregroundColor: c.textPrimary,
        side: BorderSide(color: c.outline),
        minimumSize: const Size(0, 40),
        textStyle: SsText.label,
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SsRadius.chip)),
      side: BorderSide(color: c.outline),
      backgroundColor: c.surface,
      selectedColor: c.surfaceSecondary,
      labelStyle: ssStyle(SsFonts.ui, FontWeight.w500, 14, 20, color: c.textPrimary),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: SsLayout.androidNavBar,
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: c.surfaceSecondary,
      indicatorShape: const StadiumBorder(),
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? navLabel.copyWith(
                color: c.textPrimary,
                fontWeight: FontWeight.w700,
                fontVariations: const [FontVariation.weight(700)],
              )
            : navLabel.copyWith(color: c.textSecondary),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 24,
          color: s.contains(WidgetState.selected) ? c.textPrimary : c.textSecondary,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: SsSnackbarColors.background,
      contentTextStyle: SsText.bodyS.copyWith(color: SsSnackbarColors.text),
      actionTextColor: SsSnackbarColors.actionSuccess,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SsRadius.chip)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleSize: const Size(32, 4),
      dragHandleColor: c.outline,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(SsRadius.sheet)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: SsText.titleL.copyWith(color: c.textPrimary),
      contentTextStyle: SsText.bodyS.copyWith(color: c.textSecondary),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SsRadius.dialog)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.onPrimary : c.textSecondary,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.primary700 : c.surface,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.transparent : c.textSecondary,
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
