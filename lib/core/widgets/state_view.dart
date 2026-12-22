import 'package:flutter/material.dart';

import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';

enum StateTone { green, neutral, error, warning }

/// Disc behind a warning icon: pale yellow in light mode, a dim amber in dark mode.
Color warningTint(BuildContext context) => Theme.of(context).brightness == Brightness.dark
    ? context.ss.warning.withValues(alpha: 0.16)
    : const Color(0xFFFCEFCC);

/// The shared empty / error state (spec 03): icon in a 68 dp circle, title, message, one clear
/// next action and an optional secondary one. A state replaces only the area it concerns.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.tone = StateTone.green,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.leading,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final StateTone tone;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// Replaces the icon (e.g. the Save Status mark on first launch).
  final Widget? leading;
  final bool compact;

  (Color, Color) _colors(BuildContext context, SsColors c) => switch (tone) {
        StateTone.green => (c.surfaceSecondary, c.primary700),
        StateTone.neutral => (c.fill, c.textSecondary),
        StateTone.error => (c.error.withValues(alpha: 0.12), c.error),
        StateTone.warning => (warningTint(context), c.warningText),
      };

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    final (bg, fg) = _colors(context, c);
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
            horizontal: SsSpace.xl, vertical: compact ? SsSpace.l : SsSpace.x2l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: leading ?? Icon(icon, size: 30, color: fg),
            ),
            const SizedBox(height: SsSpace.m),
            Text(title,
                textAlign: TextAlign.center,
                style: SsText.titleL.copyWith(color: c.textPrimary)),
            const SizedBox(height: SsSpace.xs),
            Text(message,
                textAlign: TextAlign.center,
                style: SsText.body.copyWith(color: c.textSecondary)),
            if (primaryLabel != null) ...[
              const SizedBox(height: SsSpace.l),
              FilledButton(onPressed: onPrimary, child: Text(primaryLabel!)),
            ],
            if (secondaryLabel != null) ...[
              const SizedBox(height: SsSpace.xxs),
              TextButton(onPressed: onSecondary, child: Text(secondaryLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Section label used in lists ("Sources", "Recent statuses"…).
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.action, this.onAction, this.green = false});
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final bool green;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    return Row(children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(text,
              style: (green ? SsText.label : SsText.title)
                  .copyWith(color: green ? c.primary700 : c.textPrimary)),
        ),
      ),
      if (action != null)
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          child: Text(action!),
        ),
    ]);
  }
}
