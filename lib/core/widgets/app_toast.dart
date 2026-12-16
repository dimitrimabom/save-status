import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/save_status_theme.dart';

/// The app's toast: it fades in, waits, then fades out (no slide, no hard cut). One at a time;
/// a new toast replaces the current one. Replaces the stock SnackBar, which can only slide.
class AppToast {
  AppToast._();

  static const _fadeIn = Duration(milliseconds: 220);
  static const _fadeOut = Duration(milliseconds: 280);

  static _ToastHandle? _current;

  static void show(
    BuildContext context, {
    required String message,
    IconData? icon,
    Color? iconColor,
    String? actionLabel,
    Color? actionColor,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 2),
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    _current?.dismiss(immediately: true);

    late final _ToastHandle handle;
    final entry = OverlayEntry(
      builder: (_) => _ToastView(
        handle: handle,
        message: message,
        icon: icon,
        iconColor: iconColor,
        actionLabel: actionLabel,
        actionColor: actionColor,
        onAction: onAction,
      ),
    );
    handle = _ToastHandle(entry, duration);
    _current = handle;
    overlay.insert(entry);
  }
}

class _ToastHandle {
  _ToastHandle(this.entry, this.duration);

  final OverlayEntry entry;
  final Duration duration;
  VoidCallback? _fadeOutNow;
  bool _removed = false;

  void dismiss({bool immediately = false}) {
    if (immediately) {
      remove();
    } else {
      _fadeOutNow?.call();
    }
  }

  void remove() {
    if (_removed) return;
    _removed = true;
    entry.remove();
    entry.dispose();
    if (AppToast._current == this) AppToast._current = null;
  }
}

class _ToastView extends StatefulWidget {
  const _ToastView({
    required this.handle,
    required this.message,
    this.icon,
    this.iconColor,
    this.actionLabel,
    this.actionColor,
    this.onAction,
  });

  final _ToastHandle handle;
  final String message;
  final IconData? icon;
  final Color? iconColor;
  final String? actionLabel;
  final Color? actionColor;
  final VoidCallback? onAction;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(
    vsync: this,
    duration: AppToast._fadeIn,
    reverseDuration: AppToast._fadeOut,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.handle._fadeOutNow = _out;
    _ctl.forward();
    _timer = Timer(widget.handle.duration, _out);
  }

  Future<void> _out() async {
    _timer?.cancel();
    if (!mounted) return;
    await _ctl.reverse();
    widget.handle.remove();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Positioned(
      left: SsLayout.screenMargin,
      right: SsLayout.screenMargin,
      // Clears the bottom bar (80) with a comfortable gap.
      bottom: media.padding.bottom + SsLayout.androidNavBar + SsSpace.m,
      child: FadeTransition(
        opacity: CurvedAnimation(parent: _ctl, curve: Curves.easeOut, reverseCurve: Curves.easeIn),
        child: Align(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Material(
              color: SsSnackbarColors.background,
              elevation: 6,
              borderRadius: BorderRadius.circular(SsRadius.card),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: SsSpace.m, vertical: SsSpace.s),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: widget.iconColor, size: 20),
                      const SizedBox(width: SsSpace.s),
                    ],
                    Flexible(
                      child: Text(
                        widget.message,
                        style: SsText.bodyS.copyWith(color: SsSnackbarColors.text),
                      ),
                    ),
                    if (widget.actionLabel != null) ...[
                      const SizedBox(width: SsSpace.m),
                      InkWell(
                        borderRadius: BorderRadius.circular(SsRadius.chip),
                        onTap: () {
                          widget.onAction?.call();
                          _out();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: SsSpace.xs, vertical: SsSpace.xs),
                          child: Text(
                            widget.actionLabel!,
                            style: SsText.label.copyWith(
                              color: widget.actionColor ?? SsSnackbarColors.actionSuccess,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
