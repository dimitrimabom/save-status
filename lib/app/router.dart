import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/downloads/downloads_screen.dart';
import '../features/explorer/status_explorer_screen.dart';
import '../features/import/import_screen.dart';
import '../features/import/shared_inbox_screen.dart';
import '../features/info/info_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/storage_screen.dart';
import '../features/sources/add_statuses_screen.dart';
import '../features/sources/connect_sources_screen.dart';
import '../features/explorer/hidden_statuses_screen.dart';
import '../features/viewer/viewer_screen.dart';
import '../core/services/settings.dart';
import 'platform.dart';
import 'shell/app_shell.dart';
import 'shell/branch_slider.dart';

abstract final class Routes {
  /// First screen once onboarding is done: Status on Android, Import on iOS.
  static String get start => isIosUi ? import : status;

  static const welcome = '/welcome';
  static const onboarding = '/onboarding';
  static const home = '/home'; // retired: kept only so old deep links do not crash
  static const status = '/status';
  static const import = '/import';
  static final downloads = '/downloads';
  static final settings = '/settings';

  // Secondary screens (pushed over the shell).
  static final connect = '/connect';
  static final addStatuses = '/add-statuses';
  static final shared = '/shared';
  static final viewer = '/viewer';
  static final storage = '/settings/storage';
  static final info = '/info';
  static final hidden = '/hidden';
}

final routerProvider = Provider<GoRouter>((ref) {
  final ios = isIosUi;
  return GoRouter(
    // The system splash stays up until this first screen is drawn: no splash screen in Flutter.
    initialLocation: ref.read(settingsProvider).onboardingDone ? Routes.start : Routes.welcome,
    routes: [
      GoRoute(path: Routes.welcome, builder: (_, _) => WelcomeScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: Routes.connect, builder: (_, _) => const ConnectSourcesScreen()),
      GoRoute(path: Routes.addStatuses, builder: (_, _) => const AddStatusesScreen()),
      GoRoute(path: Routes.shared, builder: (_, _) => const SharedInboxScreen()),
      GoRoute(path: Routes.storage, builder: (_, _) => const StorageScreen()),
      GoRoute(path: Routes.hidden, builder: (_, _) => const HiddenStatusesScreen()),
      GoRoute(path: Routes.settings, builder: (_, _) => SettingsScreen()),
      GoRoute(path: Routes.home, redirect: (_, _) => Routes.start),
      GoRoute(
        path: Routes.info,
        builder: (_, s) => InfoScreen(page: s.extra! as InfoPage),
      ),
      GoRoute(
        path: Routes.viewer,
        builder: (_, s) => ViewerScreen(args: s.extra! as ViewerArgs),
      ),
      StatefulShellRoute(
        builder: (_, _, shell) => AppShell(shell: shell),
        navigatorContainerBuilder: (_, shell, children) =>
            BranchSlider(index: shell.currentIndex, children: children),
        branches: [
          StatefulShellBranch(preload: true, routes: [
            ios
                ? GoRoute(path: Routes.import, builder: (_, _) => ImportScreen())
                : GoRoute(
                    path: Routes.status,
                    builder: (_, _) => StatusExplorerScreen(),
                  ),
          ]),
          StatefulShellBranch(preload: true, routes: [
            GoRoute(path: Routes.downloads, builder: (_, _) => const DownloadsScreen()),
          ]),
        ],
      ),
    ],
  );
});
