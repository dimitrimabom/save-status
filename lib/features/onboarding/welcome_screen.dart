import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/platform.dart';
import '../../app/router.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/state_view.dart';
import '../../core/l10n/l10n.dart';

/// State 1 · First launch: the only thing on screen is one clear next action.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: StateView(
              icon: Icons.bookmark_rounded,
              leading: const SaveStatusMark(size: 44),
              title: tr('Welcome to Save Status'),
              message: isIosUi
                  ? tr('Add photos and videos from WhatsApp and other apps to keep them in one clean gallery.')
                  : tr('Connect a source to see statuses already on this phone.'),
              primaryLabel: tr('Get started'),
              onPrimary: () => context.go(Routes.onboarding),
            ),
          ),
          const Padding(padding: EdgeInsets.only(bottom: 20), child: AltplusCredit()),
        ]),
      ),
    );
  }
}
