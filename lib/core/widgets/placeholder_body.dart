import 'package:flutter/material.dart';

import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';

/// Temporary content for screens that are built in later milestones.
class PlaceholderBody extends StatelessWidget {
  const PlaceholderBody({
    super.key,
    required this.icon,
    required this.title,
    required this.milestone,
  });

  final IconData icon;
  final String title;
  final String milestone;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SsLayout.screenMargin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: c.surfaceSecondary, shape: BoxShape.circle),
              child: Icon(icon, size: 32, color: c.textPrimary),
            ),
            const SizedBox(height: SsSpace.m),
            Text(title,
                textAlign: TextAlign.center,
                style: ssStyle(SsFonts.brand, FontWeight.w700, 20, 26, color: c.textPrimary)),
            const SizedBox(height: SsSpace.xs),
            Text('Built in $milestone',
                textAlign: TextAlign.center,
                style: SsText.bodyS.copyWith(color: c.textSecondary)),
          ],
        ),
      ),
    );
  }
}
