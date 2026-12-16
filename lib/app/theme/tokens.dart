// Save Status design tokens. Source of truth: design/tokens/tokens.json.
import 'package:flutter/material.dart';

@immutable
class SsColors extends ThemeExtension<SsColors> {
  const SsColors({
    required this.forest,
    required this.primary,
    required this.primary700,
    required this.secondary,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.surfaceSecondary,
    required this.outline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.success,
    required this.error,
    required this.warning,
    required this.warningText,
    required this.info,
    required this.fill,
    required this.scrim,
  });

  final Color forest,
      primary,
      primary700,
      secondary,
      onPrimary,
      background,
      surface,
      surfaceSecondary,
      outline,
      textPrimary,
      textSecondary,
      textDisabled,
      success,
      error,
      warning,
      warningText,
      info,
      fill,
      scrim;

  static const light = SsColors(
    forest: Color(0xFF142D24),
    primary: Color(0xFF168C55),
    primary700: Color(0xFF127A4A),
    secondary: Color(0xFF23865A),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFF5F7F6),
    surface: Color(0xFFFFFFFF),
    surfaceSecondary: Color(0xFFE8F2EC),
    outline: Color(0xFFDCE4DF),
    textPrimary: Color(0xFF18221C),
    textSecondary: Color(0xFF68746D),
    textDisabled: Color(0xFFA0AAA4),
    success: Color(0xFF168C55),
    error: Color(0xFFBA1A1A),
    warning: Color(0xFFE5A000),
    warningText: Color(0xFF8A5F00),
    info: Color(0xFF3278B7),
    fill: Color(0x1F76807A),
    scrim: Color(0x66142D24),
  );

  static const dark = SsColors(
    forest: Color(0xFF030504),
    primary: Color(0xFF4CC08A),
    primary700: Color(0xFF4CC08A),
    secondary: Color(0xFF4CC08A),
    onPrimary: Color(0xFF06261A),
    background: Color(0xFF050807),
    surface: Color(0xFF0C1210),
    surfaceSecondary: Color(0xFF132019),
    outline: Color(0xFF1B2621),
    textPrimary: Color(0xFFE6EEE9),
    textSecondary: Color(0xFF97A59D),
    textDisabled: Color(0xFF55625B),
    success: Color(0xFF4CC08A),
    error: Color(0xFFFFB4AB),
    warning: Color(0xFFF5C451),
    warningText: Color(0xFFF5C451),
    info: Color(0xFF9CC9F5),
    fill: Color(0x1FA0AFA6),
    scrim: Color(0x8C000000),
  );

  @override
  SsColors copyWith() => this;

  @override
  SsColors lerp(ThemeExtension<SsColors>? other, double t) {
    if (other is! SsColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return SsColors(
      forest: l(forest, other.forest),
      primary: l(primary, other.primary),
      primary700: l(primary700, other.primary700),
      secondary: l(secondary, other.secondary),
      onPrimary: l(onPrimary, other.onPrimary),
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceSecondary: l(surfaceSecondary, other.surfaceSecondary),
      outline: l(outline, other.outline),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textDisabled: l(textDisabled, other.textDisabled),
      success: l(success, other.success),
      error: l(error, other.error),
      warning: l(warning, other.warning),
      warningText: l(warningText, other.warningText),
      info: l(info, other.info),
      fill: l(fill, other.fill),
      scrim: l(scrim, other.scrim),
    );
  }
}

abstract final class SsViewerColors {
  static const background = Color(0xFF050806);
  static const iosBackground = Color(0xFF000000);
  static const controlFill = Color(0x1AFFFFFF);
  static const overlay = Color(0x8C0A100D);
  static const accent = Color(0xFF4CC08A);
}

abstract final class SsSnackbarColors {
  static const background = Color(0xFF18221C);
  static const text = Color(0xFFE4ECE7);
  static const actionSuccess = Color(0xFF4CC08A);
  static const actionError = Color(0xFFFFB4AB);
}

abstract final class SsBrandColors {
  static const splashBackground = Color(0xFF142D24);
  static const splashSubtle = Color(0xFFA9C7B6);
  static const savedBadge = Color(0xFF127A4A);
  static const mediaPlaceholderTones = [
    Color(0xFFC9D9CF),
    Color(0xFFDCCFBF),
    Color(0xFFC3CEDA),
    Color(0xFFD9C8D0),
    Color(0xFFCAD5C0),
    Color(0xFFD3D1BE),
    Color(0xFFBFCCC7),
    Color(0xFFDAD3C6),
  ];
}

abstract final class SsSpace {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const s = 12.0;
  static const m = 16.0;
  static const l = 20.0;
  static const xl = 24.0;
  static const x2l = 32.0;
  static const x3l = 40.0;
  static const x4l = 48.0;
  static const x5l = 64.0;
}

abstract final class SsLayout {
  static const screenMargin = 24.0;
  static const screenMarginCompact = 20.0;
  static const compactWidth = 360.0;
  static const gridGapAndroid = 8.0;
  static const gridGapIos = 2.0;
  static const mediaTileAspect = 3 / 4;
  static const maxContentWidth = 840.0;
  static const touchTargetAndroid = 48.0;
  static const touchTargetIos = 44.0;
  static const androidTopAppBar = 64.0;
  static const androidNavBar = 80.0;
  static const iosTabBar = 49.0;
  static const iosNavBar = 44.0;

  static int gridColumns(double width) => width >= 840
      ? 5
      : width >= 600
          ? 4
          : 3;

  static double margin(double width) =>
      width <= compactWidth ? screenMarginCompact : screenMargin;
}

abstract final class SsRadius {
  static const chip = 8.0;
  static const tile = 10.0;
  static const iosList = 12.0;
  static const card = 16.0;
  static const sheet = 28.0;
  static const dialog = 28.0;
  static const full = 999.0;
}

abstract final class SsElevation {
  static const level1 = [
    BoxShadow(color: Color(0x2E142D24), offset: Offset(0, 1), blurRadius: 3),
  ];
  static const level3 = [
    BoxShadow(color: Color(0x29142D24), offset: Offset(0, 8), blurRadius: 24),
  ];
}

abstract final class SsMotion {
  static const page = Duration(milliseconds: 300);
  static const selection = Duration(milliseconds: 150);
  static const downloadConfirm = Duration(milliseconds: 400);
  static const sourceConnected = Duration(milliseconds: 250);
  static const sheetEnter = Duration(milliseconds: 300);
  static const sheetExit = Duration(milliseconds: 200);
  static const skeletonPulse = Duration(milliseconds: 1400);
  static const skeletonStagger = Duration(milliseconds: 80);
  static const reducedMotionFade = Duration(milliseconds: 150);

  static const standard = Cubic(0.2, 0, 0, 1);
  static const emphasized = Cubic(0.2, 0, 0, 1);
  static const emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);
  static const emphasizedAccelerate = Cubic(0.3, 0, 0.8, 0.15);
}

extension SsThemeContext on BuildContext {
  SsColors get ss => Theme.of(this).extension<SsColors>()!;
}
