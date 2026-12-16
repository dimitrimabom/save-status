import 'package:flutter/material.dart';

/// Shows the tab branches side by side. A tab change glides, and a drag that runs past the edge of
/// an inner page row (see `EdgeSwipe`) drags the neighbouring branch in under the finger.
class BranchSlider extends StatefulWidget {
  const BranchSlider({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  /// The pager above [context], if any (null in screens built outside the shell, e.g. tests).
  static BranchSliderState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<BranchSliderState>();

  @override
  State<BranchSlider> createState() => BranchSliderState();
}

class BranchSliderState extends State<BranchSlider> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 260))
        ..addListener(_tick);

  /// Position in branch units (0 = first branch, 1 = second…); fractional while moving.
  late double _pos = widget.index.toDouble();
  double _from = 0;
  double _to = 0;
  double _width = 1;

  void _tick() {
    final t = Curves.easeOutCubic.transform(_ctl.value);
    setState(() => _pos = _from + (_to - _from) * t);
  }

  void _animateTo(double target) {
    _from = _pos;
    _to = target;
    _ctl.forward(from: 0);
  }

  /// Follows the finger: [pixels] > 0 drags towards the next branch, < 0 towards the previous one.
  void drag(double pixels) {
    if (_ctl.isAnimating) _ctl.stop();
    final lo = (widget.index - 1).clamp(0, widget.children.length - 1).toDouble();
    final hi = (widget.index + 1).clamp(0, widget.children.length - 1).toDouble();
    setState(() => _pos = (widget.index + pixels / _width).clamp(lo, hi));
  }

  /// Finger lifted. Returns the branch to go to, or null when the drag was too short and the page
  /// springs back.
  int? release(double velocity) {
    final delta = _pos - widget.index;
    final fling = velocity.abs() > 500 && velocity.sign == -delta.sign;
    if (delta.abs() > 0.3 || (delta != 0 && fling)) {
      return (widget.index + delta.sign.toInt()).clamp(0, widget.children.length - 1);
    }
    _animateTo(widget.index.toDouble());
    return null;
  }

  @override
  void didUpdateWidget(BranchSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) _animateTo(widget.index.toDouble());
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      _width = box.maxWidth <= 0 ? 1 : box.maxWidth;
      return ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < widget.children.length; i++)
              Offstage(
                offstage: (i - _pos).abs() >= 1,
                child: TickerMode(
                  enabled: (i - _pos).abs() < 1,
                  child: IgnorePointer(
                    ignoring: i != widget.index || _pos != widget.index,
                    child: FractionalTranslation(
                      translation: Offset(i - _pos, 0),
                      child: RepaintBoundary(child: widget.children[i]),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}
