import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router.dart';
import '../../core/l10n/l10n.dart';

/// The three dots at the top right of every main screen: opens Settings.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tr('Settings'),
    icon: const Icon(Icons.more_vert_rounded),
    onPressed: () => context.push(Routes.settings),
  );
}
