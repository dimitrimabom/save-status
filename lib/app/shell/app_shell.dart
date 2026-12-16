import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/services/settings.dart';
import '../../core/services/status_service.dart';
import '../../features/explorer/explorer_state.dart';

import '../platform.dart';
import '../theme/save_status_theme.dart';
import '../theme/tokens.dart';
import '../../core/l10n/l10n.dart';

class _Tab {
  _Tab(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

List<_Tab> get _androidTabs => [
  _Tab(tr('Status'), Icons.grid_view_outlined, Icons.grid_view_outlined),
  _Tab(tr('Downloads'), Icons.download_outlined, Icons.download_outlined),
];

List<_Tab> get _iosTabs => [
  _Tab(tr('Import'), Icons.add_box_outlined, Icons.add_box_outlined),
  _Tab(tr('Downloads'), Icons.download_outlined, Icons.download_outlined),
];

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  StatefulNavigationShell get shell => widget.shell;

  /// How often the status folders are checked while the app is on screen. WhatsApp's folder sits
  /// behind the Storage Access Framework, which gives no reliable change events, so a short, cheap
  /// listing is the dependable way to show a new status within a few seconds.
  static const _livePoll = Duration(seconds: 3);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final st = ref.read(statusSourcesProvider);
      if (!st.scannedOnce || ref.read(settingsProvider).autoScan) {
        ref.read(statusSourcesProvider.notifier).refresh();
      }
      _startLive();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _startLive() {
    _timer?.cancel();
    if (!ref.read(platformBridgeProvider).supportsStatusSources) return;
    _timer = Timer.periodic(_livePoll, (_) {
      if (ref.read(settingsProvider).autoScan) {
        ref.read(statusSourcesProvider.notifier).refresh(silent: true);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        // Back from WhatsApp: whatever was watched there shows up straight away.
        if (ref.read(settingsProvider).autoScan) {
          ref.read(statusSourcesProvider.notifier).refresh(silent: true);
        }
        _startLive();
      case AppLifecycleState.paused:
        _timer?.cancel();
        ref.read(settingsProvider.notifier).markVisit();
      default:
        break;
    }
  }

  void _go(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final hidden = ref.watch(chromeHiddenProvider);
    return Scaffold(
      body: shell,
      bottomNavigationBar: hidden
          ? null
          : isIosUi
          ? _IosTabBar(tabs: _iosTabs, index: shell.currentIndex, onTap: _go)
          : _AndroidNavBar(
              tabs: _androidTabs,
              index: shell.currentIndex,
              onTap: _go,
            ),
    );
  }
}

class _AndroidNavBar extends StatelessWidget {
  const _AndroidNavBar({
    required this.tabs,
    required this.index,
    required this.onTap,
  });

  final List<_Tab> tabs;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.ss.outline)),
      ),
      child: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: onTap,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          for (final t in tabs)
            NavigationDestination(
              icon: Icon(t.icon),
              selectedIcon: Icon(t.selectedIcon),
              label: t.label,
            ),
        ],
      ),
    );
  }
}

class _IosTabBar extends StatelessWidget {
  const _IosTabBar({
    required this.tabs,
    required this.index,
    required this.onTap,
  });

  final List<_Tab> tabs;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    final label = ssStyle(SsFonts.ui, FontWeight.w500, 10.5, 12);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.outline, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: SsLayout.iosTabBar,
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == index,
                    button: true,
                    label: tabs[i].label,
                    excludeSemantics: true,
                    child: InkResponse(
                      onTap: () => onTap(i),
                      highlightShape: BoxShape.rectangle,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              tabs[i].icon,
                              size: 25,
                              color: i == index
                                  ? c.primary700
                                  : c.textSecondary,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              tabs[i].label,
                              style: i == index
                                  ? label.copyWith(
                                      color: c.primary700,
                                      fontWeight: FontWeight.w600,
                                      fontVariations: const [
                                        FontVariation.weight(600),
                                      ],
                                    )
                                  : label.copyWith(color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
