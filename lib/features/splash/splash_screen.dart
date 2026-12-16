import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/tokens.dart';
import '../../core/services/settings.dart';
import '../../core/widgets/brand.dart';
import '../../core/l10n/l10n.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  // Long enough for the mark to finish assembling (1.1 s) and be seen.
  static const _minVisible = Duration(milliseconds: 1400);

  late final _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else if (_intro.isDismissed) {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    await Future<void>.delayed(_minVisible);
    if (!mounted) return;
    context.go(ref.read(settingsProvider).onboardingDone ? Routes.start : Routes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SsBrandColors.splashBackground,
      body: Stack(
        children: [
          // Exact centre: the same spot as the front card of the native splash.
          Center(
            child: Semantics(
              label: tr('Save Status logo'),
              image: true,
              child: CustomPaint(size: const Size.square(128), painter: _MarkPainter(_intro)),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: SafeArea(top: false, child: Center(child: AltplusCredit(onDark: true, stacked: true))),
          ),
        ],
      ),
    );
  }
}

/// The mark on its 64-unit grid: the back card slides in, then the bookmark drops into place.
class _MarkPainter extends CustomPainter {
  _MarkPainter(this.t) : super(repaint: t);

  final Animation<double> t;

  static const _ease = Cubic(0.2, 0, 0, 1);
  static const _decelerate = Cubic(0.05, 0.7, 0.1, 1);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    final seconds = t.value * 1.1;

    RRect card(double x, double y) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 38, 44), const Radius.circular(10));

    final back = _decelerate.transform((seconds / 0.7).clamp(0.0, 1.0));
    canvas.drawRRect(card(18 + 14 * (1 - back), 6 - 6 * (1 - back)),
        Paint()..color = SsViewerColors.accent.withValues(alpha: back));
    canvas.drawRRect(card(8, 14), Paint()..color = const Color(0xFFF5F7F6));

    // Falls from -22, overshoots to +2 at 55 %, settles at 0.
    final p = ((seconds - 0.2) / 0.9).clamp(0.0, 1.0);
    final fall = p < 0.55 ? _ease.transform(p / 0.55) : 1.0;
    final dy = p < 0.55 ? -22 + 24 * fall : 2 - 2 * _ease.transform((p - 0.55) / 0.45);
    final ribbon = Path()
      ..moveTo(19, 14)
      ..relativeLineTo(16, 0)
      ..relativeLineTo(0, 21)
      ..relativeLineTo(-8, -5.5)
      ..relativeLineTo(-8, 5.5)
      ..close();
    canvas.drawPath(ribbon.shift(Offset(0, dy)),
        Paint()..color = SsBrandColors.splashBackground.withValues(alpha: fall));
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.t != t;
}
