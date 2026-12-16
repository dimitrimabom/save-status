import 'package:flutter/material.dart';

import '../../app/platform.dart';
import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../l10n/l10n.dart';

/// Tab-level page: Material top app bar on Android, large title on iOS.
class SsPage extends StatelessWidget {
  const SsPage({super.key, required this.title, required this.body, this.header});

  final String title;
  final Widget body;

  /// Replaces the title (e.g. the wordmark header on Home).
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    if (isIosUi) {
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    SsLayout.screenMargin, SsSpace.xs, SsLayout.screenMargin, SsSpace.xs),
                child: Row(children: [
                  if (Navigator.of(context).canPop())
                    IconButton(
                      tooltip: tr('Back'),
                      icon: Icon(Icons.chevron_left_rounded, color: c.primary700, size: 30),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  Expanded(
                    child: header ??
                        Text(title, style: SsText.iosLargeTitle.copyWith(color: c.textPrimary)),
                  ),
                ]),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: header ?? Text(title),
        titleSpacing: SsLayout.screenMargin,
      ),
      body: body,
    );
  }
}
