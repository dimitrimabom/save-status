import 'package:flutter/material.dart';

import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../l10n/l10n.dart';

/// Outlined surface card (radius 16, no shadow), the base of most list content.
class SsCard extends StatelessWidget {
  const SsCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(SsSpace.m),
    this.onTap,
    this.dashed = false,
    this.highlight = false,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final bool dashed;

  /// Green outline for a connected source.
  final bool highlight;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    final border = highlight ? c.primary700 : c.outline;
    final box = Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(SsRadius.card),
        border: dashed ? null : Border.all(color: border),
      ),
      padding: padding,
      child: child,
    );
    final body = dashed
        ? CustomPaint(
            foregroundPainter: _DashedBorder(color: c.textDisabled, radius: SsRadius.card),
            child: box,
          )
        : box;
    if (onTap == null) return Semantics(label: semanticLabel, child: body);
    return Semantics(
      label: semanticLabel,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(SsRadius.card),
          onTap: onTap,
          child: body,
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color, required this.radius});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 5), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorder old) => old.color != color;
}

/// Round icon holder used on source and option cards.
class IconChip extends StatelessWidget {
  const IconChip({super.key, required this.icon, this.size = 44, this.color, this.background});
  final IconData icon;
  final double size;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? c.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: size * 0.5, color: color ?? c.primary700),
    );
  }
}

/// Small count bubble ("2" on Shared to Save Status).
class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {super.key});
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    return Container(
      constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(color: c.primary700, borderRadius: BorderRadius.circular(SsRadius.full)),
      alignment: Alignment.center,
      child: Text('$count', style: SsText.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
    );
  }
}

/// Tinted info strip ("Saved media stays here…", "In any app, tap Share…").
class InfoStrip extends StatelessWidget {
  const InfoStrip({super.key, required this.icon, required this.child, this.onClose});
  final IconData icon;
  final Widget child;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: SsSpace.m, vertical: SsSpace.s),
      decoration: BoxDecoration(
        color: c.surfaceSecondary,
        borderRadius: BorderRadius.circular(SsRadius.card - 4),
      ),
      child: Row(children: [
        Icon(icon, size: 18, color: c.primary700),
        const SizedBox(width: SsSpace.s),
        Expanded(child: DefaultTextStyle.merge(style: SsText.bodyS.copyWith(color: c.textPrimary), child: child)),
        if (onClose != null)
          InkWell(
            onTap: onClose,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Semantics(
                  button: true, label: tr('Dismiss'), child: Icon(Icons.close_rounded, size: 18, color: c.textSecondary)),
            ),
          ),
      ]),
    );
  }
}
