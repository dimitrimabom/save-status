import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/shell/edge_swipe.dart';
import '../../app/shell/settings_button.dart';
import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/actions.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/services/status_service.dart';
import '../../core/widgets/media_widgets.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/selection_app_bar.dart';
import '../../core/widgets/ss_tab_bar.dart';
import '../../core/widgets/state_view.dart';
import '../viewer/viewer_screen.dart';
import 'explorer_state.dart';
import '../../core/l10n/l10n.dart';

enum _TypeFilter { all, photos, videos }

/// Android "Status" tab: live gallery of detected statuses (spec 01 §3.6).
class StatusExplorerScreen extends ConsumerStatefulWidget {
  const StatusExplorerScreen({super.key});

  @override
  ConsumerState<StatusExplorerScreen> createState() =>
      _StatusExplorerScreenState();
}

class _StatusExplorerScreenState extends ConsumerState<StatusExplorerScreen>
    with TickerProviderStateMixin {
  _TypeFilter _type = _TypeFilter.all;
  bool _newestFirst = true;
  bool _selecting = false;
  final Set<String> _selected = {};

  @override
  void dispose() {
    _tabs?.dispose();
    super.dispose();
  }

  void _setSelecting(bool v) {
    setState(() {
      _selecting = v;
      if (!v) _selected.clear();
    });
    ref.read(chromeHiddenProvider.notifier).set(v);
  }

  void _toggle(DetectedStatus s) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_selected.add(s.documentUri)) _selected.remove(s.documentUri);
      if (_selected.isEmpty) {
        _selecting = false;
        ref.read(chromeHiddenProvider.notifier).set(false);
      }
    });
  }

  TabController? _tabs;
  int _pageCount = -1;
  List<StatusSource?> _pageList = const [null];

  /// Swiping or tapping a tab updates the source filter, and the reverse.
  void _onTabChanged() {
    final t = _tabs;
    if (t == null || t.indexIsChanging) return;
    final src = _pageList[t.index];
    if (ref.read(sourceFilterProvider) != src) {
      ref.read(sourceFilterProvider.notifier).set(src);
    }
  }

  /// What the swipeable pages are: All + each installed app when both exist, otherwise just the one
  /// installed app (no pointless "All"), or a single page that explains nothing is installed.
  static List<StatusSource?> _pageSources(List<StatusSource> avail) {
    if (avail.length >= 2) {
      return [null, ...avail];
    }
    return avail.length == 1 ? [avail.first] : [null];
  }

  List<DetectedStatus> _visible(
    List<DetectedStatus> all,
    StatusSource? source,
  ) {
    var list = all.where((s) {
      if (source != null && s.source != source) return false;
      if (_type == _TypeFilter.photos && s.kind != MediaKind.photo) {
        return false;
      }
      if (_type == _TypeFilter.videos && s.kind != MediaKind.video) {
        return false;
      }
      return true;
    }).toList();
    if (!_newestFirst) list = list.reversed.toList();
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(statusSourcesProvider);
    final all = ref.watch(statusListProvider);
    final avail = ref.watch(availableSourcesProvider);
    final pages = _pageSources(avail);
    final rawSource = ref.watch(sourceFilterProvider);
    final source = pages.contains(rawSource) ? rawSource : pages.first;
    final items = _visible(all, source);
    if (pages.length != _pageCount) {
      // A WhatsApp app was installed or removed: rebuild the pages around the current choice.
      final old = _tabs;
      old?.removeListener(_onTabChanged);
      _tabs = TabController(
        length: pages.length,
        vsync: this,
        initialIndex: pages.indexOf(source),
      )..addListener(_onTabChanged);
      _pageCount = pages.length;
      if (old != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      }
    }
    _pageList = pages;
    ref.listen(sourceFilterProvider, (_, next) {
      final i = pages.indexOf(next);
      final ctl = _tabs;
      if (i >= 0 &&
          ctl != null &&
          ctl.index != i &&
          ctl.length == pages.length) {
        ctl.animateTo(i);
      }
    });
    final width = MediaQuery.of(context).size.width;
    final cols = SsLayout.gridColumns(width);
    final margin = SsLayout.margin(width);

    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selecting) _setSelecting(false);
      },
      child: Scaffold(
        appBar: _selecting ? _selectionBar(items) : _normalBar(),
        body: Column(
          children: [
            if (pages.length >= 2)
              SsTabBar(
                controller: _tabs!,
                labels: [
                  for (final p in pages)
                    switch (p) {
                      null => tr('All'),
                      StatusSource.whatsapp => 'WhatsApp',
                      StatusSource.whatsappBusiness => 'Business',
                    },
                ],
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(margin, SsSpace.m, margin - 8, SsSpace.s),
              child: Row(
                children: [
                  Expanded(child: _typeChips(all, source)),
                  _filterMenu(),
                ],
              ),
            ),
            // Swipe left / right between All · WhatsApp · Business.
            Expanded(
              child: EdgeSwipe(
                // Past the last page → on to the Downloads tab.
                onPastEnd: () {
                  ref.read(downloadsRewindProvider.notifier).rewind();
                  StatefulNavigationShell.of(context).goBranch(1);
                },
                child: TabBarView(
                  key: ValueKey(pages.length),
                  controller: _tabs,
                  children: [
                    for (final src in pages)
                      _content(st, _visible(all, src), src, cols, margin),
                  ],
                ),
              ),
            ),
            if (_selecting) _selectionBottom(items),
          ],
        ),
      ),
    );
  }

  /// Type and sort share one menu instead of two permanent rows.
  /// All · Photos · Videos as compact pills with live counts; same filter as the old menu entries.
  Widget _typeChips(List<DetectedStatus> all, StatusSource? source) {
    final base = all.where((s) => source == null || s.source == source);
    final photos = base.where((s) => s.kind == MediaKind.photo).length;
    final videos = base.where((s) => s.kind == MediaKind.video).length;
    final counts = {
      _TypeFilter.all: photos + videos,
      _TypeFilter.photos: photos,
      _TypeFilter.videos: videos,
    };
    final labels = {
      _TypeFilter.all: tr('All'),
      _TypeFilter.photos: 'Photos',
      _TypeFilter.videos: tr('Videos'),
    };
    final c = context.ss;
    // Natural-width pills, a step larger than a default chip, in the app's own green/outline style.
    // Scales down on very narrow screens instead of overflowing.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final t in _TypeFilter.values) ...[
            if (t != _TypeFilter.all) const SizedBox(width: 8),
            Material(
              color: _type == t
                  ? c.primary700.withValues(alpha: 0.14)
                  : Colors.transparent,
              shape: StadiumBorder(
                side: BorderSide(color: _type == t ? c.primary700 : c.outline),
              ),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => setState(() => _type = t),
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  child: Text(
                    '${labels[t]} ${counts[t]}',
                    style: SsText.label.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _type == t ? c.primary700 : c.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _filterMenu() {
    final c = context.ss;
    final active = !_newestFirst;
    final hiddenCount = ref.watch(hiddenStatusListProvider).length;
    return PopupMenuButton<Object>(
      tooltip: tr('Sort and hidden statuses'),
      onSelected: (v) => setState(() {
        if (v is _TypeFilter) _type = v;
        if (v is bool) _newestFirst = v;
        if (v == 'hidden') context.push(Routes.hidden);
      }),
      itemBuilder: (_) => [
        CheckedPopupMenuItem<Object>(
          value: true,
          checked: _newestFirst,
          child: Text(tr('Newest first')),
        ),
        CheckedPopupMenuItem<Object>(
          value: false,
          checked: !_newestFirst,
          child: Text(tr('Oldest first')),
        ),
        if (hiddenCount > 0) ...[
          const PopupMenuDivider(),
          PopupMenuItem<Object>(
            value: 'hidden',
            child: Text(tr('Hidden statuses ({n})', {'n': hiddenCount})),
          ),
        ],
      ],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.tune_rounded,
              size: 18,
              color: active ? c.primary700 : c.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  /// Manual refresh with visible feedback: spinner in the app bar, then a short result message.
  Future<void> _refreshNow() async {
    final before = {
      for (final s in ref.read(statusListProvider)) s.documentUri,
    };
    final started = DateTime.now();
    await ref.read(statusSourcesProvider.notifier).refresh();
    // Keep the spinner on screen long enough to be seen on a fast scan.
    final left =
        const Duration(milliseconds: 700) - DateTime.now().difference(started);
    if (left > Duration.zero) await Future<void>.delayed(left);
    if (!mounted) return;
    final now = ref.read(statusListProvider);
    final fresh = now.where((s) => !before.contains(s.documentUri)).length;
    final gone = before.length - (now.length - fresh);
    showInfoSnack(
      context,
      fresh > 0
          ? (fresh == 1 ? tr('{n} new status', {'n': fresh}) : tr('{n} new statuses', {'n': fresh}))
          : gone > 0
          ? tr('Up to date · {n} expired', {'n': gone})
          : tr('Already up to date'),
    );
  }

  PreferredSizeWidget _normalBar() {
    return AppBar(
      title: Text(tr('Status')),
      titleSpacing: SsLayout.screenMargin,
      actions: [
        Consumer(
          builder: (context, ref, _) {
            final scanning = ref.watch(
              statusSourcesProvider.select((s) => s.scanning),
            );
            return IconButton(
              tooltip: tr('Refresh'),
              onPressed: scanning ? null : _refreshNow,
              icon: scanning
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Icon(Icons.refresh_rounded),
            );
          },
        ),
        IconButton(
          tooltip: tr('Select'),
          icon: const Icon(Icons.check_circle_outline_rounded),
          onPressed: () => _setSelecting(true),
        ),
        const SettingsButton(),
      ],
    );
  }

  PreferredSizeWidget _selectionBar(List<DetectedStatus> items) {
    final allSelected = items.isNotEmpty && _selected.length == items.length;
    return SelectionAppBar(
      count: _selected.length,
      allSelected: allSelected,
      onCancel: () => _setSelecting(false),
      onToggleAll: () => setState(() {
        if (allSelected) {
          _selected.clear();
        } else {
          _selected
            ..clear()
            ..addAll(items.map((e) => e.documentUri));
        }
      }),
    );
  }

  Widget _selectionBottom(List<DetectedStatus> items) {
    final chosen = items
        .where((s) => _selected.contains(s.documentUri))
        .toList();
    final c = context.ss;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.outline)),
      ),
      padding: EdgeInsets.fromLTRB(
        SsSpace.m,
        SsSpace.s,
        SsSpace.m,
        SsSpace.s + MediaQuery.of(context).padding.bottom,
      ),
      child: Row(
        children: [
          OutlinedButton.icon(
            onPressed: chosen.isEmpty
                ? null
                : () => shareStatuses(context, ref, chosen),
            icon: const Icon(Icons.ios_share_rounded, size: 18),
            label: Text(tr('Share')),
          ),
          const SizedBox(width: SsSpace.xs),
          IconButton.outlined(
            tooltip: tr('Hide from list'),
            onPressed: chosen.isEmpty
                ? null
                : () {
                    hideStatuses(context, ref, chosen);
                    _setSelecting(false);
                  },
            icon: const Icon(Icons.visibility_off_outlined, size: 20),
          ),
          const SizedBox(width: SsSpace.xs),
          Expanded(
            child: FilledButton.icon(
              onPressed: chosen.isEmpty
                  ? null
                  : () async {
                      await saveStatuses(context, ref, chosen);
                      if (mounted) _setSelecting(false);
                    },
              icon: const Icon(Icons.download_rounded, size: 18),
              label: Text(
                (chosen.length == 1 ? tr('Save 1 item') : tr('Save {n} items', {'n': chosen.length})),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The area below the filters: skeleton, a state, or the grid.
  Widget _content(
    StatusesState st,
    List<DetectedStatus> items,
    StatusSource? source,
    int cols,
    double margin,
  ) {
    if (st.scanning && st.all.isEmpty) {
      return SkeletonGrid(
        columns: cols,
        gap: SsLayout.gridGapAndroid,
        padding: EdgeInsets.symmetric(horizontal: margin),
        count: cols * 5,
      );
    }

    // Which sources matter for the current selector.
    final avail = ref.read(availableSourcesProvider);
    final relevant = source != null
        ? [source]
        : (avail.isEmpty ? StatusSource.values : avail);
    final conns = [for (final s in relevant) st.of(s)];

    if (items.isEmpty) {
      // Blocking states: only when nothing can be shown for this selector.
      final anyConnected = conns.any((c) => c.isConnected);
      if (!anyConnected && st.scannedOnce) {
        return _blockingState(conns, source);
      }
      final hiddenHere = ref
          .watch(hiddenStatusListProvider)
          .where((h) => source == null || h.source == source)
          .length;
      if (hiddenHere > 0 && _type == _TypeFilter.all) {
        return StateView(
          icon: Icons.visibility_off_outlined,
          tone: StateTone.neutral,
          title: tr('All statuses are hidden'),
          message:
              (hiddenHere == 1 ? tr('1 hidden status. New ones will show up here.') : tr('{n} hidden statuses. New ones will show up here.', {'n': hiddenHere})),
          primaryLabel: tr('Show hidden statuses'),
          onPrimary: () => context.push(Routes.hidden),
        );
      }
      if (_type != _TypeFilter.all) {
        return StateView(
          icon: Icons.search_off_rounded,
          tone: StateTone.neutral,
          title: tr('Nothing matches'),
          message: tr('Try another filter.'),
        );
      }
      return StateView(
        icon: Icons.image_outlined,
        title: tr('No statuses yet'),
        message: tr('Statuses appear after you view them in WhatsApp. Watch a few, then refresh.'),
        primaryLabel: tr('Refresh'),
        onPrimary: () => ref.read(statusSourcesProvider.notifier).refresh(),
        secondaryLabel: tr('Open WhatsApp'),
        onSecondary: () => ref
            .read(platformBridgeProvider)
            .launchApp(StatusSource.whatsapp.package),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshNow,
      child: GridView.builder(
        padding: EdgeInsets.fromLTRB(margin, 0, margin, SsSpace.x2l),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: SsLayout.gridGapAndroid,
          crossAxisSpacing: SsLayout.gridGapAndroid,
          childAspectRatio: SsLayout.mediaTileAspect,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final s = items[i];
          return MediaTile(
            semanticLabel:
                '${s.source.label} ${s.kind == MediaKind.video ? tr('video') : 'photo'}${s.isDownloaded ? tr(', saved') : ''}',
            image: StatusImage(status: s, index: i),
            topLeft: SourceBadge(icon: originIcon(s.source.origin)),
            topRight: s.isDownloaded ? const DownloadedBadge() : null,
            bottomLeft: s.kind == MediaKind.video
                ? StatusDuration(status: s)
                : null,
            selectionMode: _selecting,
            selected: _selected.contains(s.documentUri),
            onTap: () {
              if (_selecting) {
                _toggle(s);
              } else {
                context.push(
                  Routes.viewer,
                  extra: ViewerArgs(
                    entries: [for (final x in items) ViewerEntry.status(x)],
                    index: i,
                    backLabel: tr('Status'),
                  ),
                );
              }
            },
            onLongPress: () {
              if (!_selecting) {
                _setSelecting(true);
                _toggle(s);
              }
            },
          );
        },
      ),
    );
  }

  Widget _blockingState(List<SourceConnection> conns, StatusSource? source) {
    final notifier = ref.read(statusSourcesProvider.notifier);
    final first = conns.firstWhere(
      (c) =>
          c.state == SourceState.revoked ||
          c.state == SourceState.folderMissing,
      orElse: () => conns.firstWhere(
        (c) => c.state == SourceState.notConnected,
        orElse: () => conns.first,
      ),
    );
    final s = first.source;
    final business = s == StatusSource.whatsappBusiness;
    switch (first.state) {
      case SourceState.notInstalled:
        // States 3 and 4.
        final otherInstalled =
            source != null &&
            ref.read(statusSourcesProvider).of(StatusSource.whatsapp).state !=
                SourceState.notInstalled;
        return StateView(
          icon: business
              ? Icons.work_outline_rounded
              : Icons.chat_bubble_outline_rounded,
          tone: StateTone.neutral,
          title: business
              ? tr('Business isn’t installed')
              : tr('WhatsApp isn’t installed'),
          message: business
              ? tr('You can still browse statuses from WhatsApp.')
              : tr('Install WhatsApp and view some statuses, then come back.'),
          primaryLabel: business && otherInstalled
              ? tr('Switch to WhatsApp')
              : tr('Check again'),
          onPrimary: business && otherInstalled
              ? () => ref
                    .read(sourceFilterProvider.notifier)
                    .set(StatusSource.whatsapp)
              : notifier.refresh,
        );
      case SourceState.revoked:
        return StateView(
          icon: Icons.lock_outline_rounded,
          tone: StateTone.error,
          title: tr('Access was turned off'),
          message:
              tr('Android removed folder access. Grant it again to keep browsing.'),
          primaryLabel: tr('Grant again'),
          onPrimary: () => context.push(Routes.connect),
        );
      case SourceState.folderMissing:
        return StateView(
          icon: Icons.folder_outlined,
          tone: StateTone.error,
          title: tr('Folder not found'),
          message: tr('WhatsApp may have moved it after an update. Pick it again.'),
          primaryLabel: tr('Select folder'),
          onPrimary: () => context.push(Routes.connect),
        );
      default:
        return StateView(
          icon: Icons.lock_outline_rounded,
          title: tr('Folder access needed'),
          message:
              tr('Allow access to the status folder. Nothing leaves your phone.'),
          primaryLabel: tr('Grant access'),
          onPrimary: () => context.push(Routes.connect),
          secondaryLabel: tr('Learn more'),
          onSecondary: () => context.push(Routes.connect),
        );
    }
  }
}
