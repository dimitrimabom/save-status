import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/save_status_theme.dart';

/// The one tab style used everywhere (Status sources, Downloads types): labels with a green
/// underline, evenly spaced, swipeable through a matching [TabBarView].
class SsTabBar extends StatelessWidget {
  const SsTabBar({super.key, required this.controller, required this.labels});

  final TabController controller;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    return TabBar(
      controller: controller,
      labelStyle: SsText.label,
      unselectedLabelStyle: SsText.label,
      labelColor: c.primary700,
      unselectedLabelColor: c.textSecondary,
      indicatorColor: c.primary700,
      dividerColor: c.outline,
      tabs: [for (final t in labels) Tab(text: t)],
    );
  }
}
