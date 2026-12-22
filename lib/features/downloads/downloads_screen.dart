import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/platform.dart';
import '../../app/router.dart';
import '../../app/shell/edge_swipe.dart';
import '../../app/shell/settings_button.dart';
import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/services/settings.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/media_widgets.dart';
import '../../core/widgets/ss_card.dart';
import '../../core/widgets/selection_app_bar.dart';
import '../../core/widgets/ss_tab_bar.dart';
import '../../core/widgets/state_view.dart';
import '../../core/services/status_service.dart';
import '../explorer/explorer_state.dart';
import '../viewer/viewer_screen.dart';
import '../../core/l10n/l10n.dart';

/// Saved library: tabs, sort, grid / list, selection and the saved-media actions (spec 01 §3.11).
class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this)
    ..addListener(() => setState(() {}));
  bool _selecting = false;
  final Set<String> _selected = {};

  static List<String> get _tabLabels => [tr('All'), 'Photos', tr('Videos')];

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _backToStatus() {
    final pages = ref.read(availableSourcesProvider);
    // Land on the last Status page (Business when both apps exist).
    ref
        .read(sourceFilterProvider.notifier)
        .set(pages.isEmpty ? null : pages.last);
    StatefulNavigationShell.of(context).goBranch(0);
  }

  void _setSelecting(bool v) {
    setState(() {
      _selecting = v;
      if (!v) _selected.clear();
    });
    ref.read(chromeHiddenProvider.notifier).set(v);
  }

  void _toggle(SavedItem i) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_selected.add(i.id)) _selected.remove(i.id);
      if (_selected.isEmpty) {
        _selecting = false;
        ref.read(chromeHiddenProvider.notifier).set(false);
      }
    });
  }

  List<SavedItem> _filter(List<SavedItem> all, AppSettings s, int tab) {
    var list = all.where((i) {
      switch (tab) {
        case 1:
          if (i.isVideo) return false;
        case 2:
          if (!i.isVideo) return false;
      }
      return true;
    }).toList();
    switch (s.sort) {
      case DownloadsSort.dateSaved:
        list.sort((a, b) => b.savedAt.compareTo(a.savedAt));
      case DownloadsSort.dateOfStatus:
        list.sort(
          (a, b) =>
              (b.sourceDate ?? b.savedAt).compareTo(a.sourceDate ?? a.savedAt),
        );
      case DownloadsSort.size:
        list.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
    }
    return list;
  }

  /// Android: media shared from other apps and not saved yet. Without this row, leaving the
  /// "Shared to Save Status" screen would hide it until the next share.
  Widget _waitingShares(double margin) {
    final n = (ref.watch(inboxProvider).value ?? const <InboxItem>[]).length;
    if (n == 0) return const SizedBox.shrink();
    final c = context.ss;
    return Padding(
      padding: EdgeInsets.fromLTRB(margin, SsSpace.s, margin, 0),
      child: SsCard(
        onTap: () => context.push(Routes.shared),
        semanticLabel: tr('Shared to Save Status'),
        child: Row(children: [
          Icon(Icons.move_to_inbox_outlined, color: c.primary700),
          const SizedBox(width: SsSpace.m),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('Shared to Save Status'), style: SsText.body.copyWith(color: c.textPrimary)),
              Text(n == 1 ? tr('1 item to save') : tr('{n} items to save', {'n': n}),
                  style: SsText.bodyS.copyWith(color: c.textSecondary)),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, color: c.textDisabled),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(downloadsRewindProvider, (_, _) => _tabs.index = 0);
    final c = context.ss;
    final ios = isIosUi;
    final settings = ref.watch(settingsProvider);
    final lib = ref.watch(libraryProvider).value ?? const <SavedItem>[];
    final items = _filter(lib, settings, _tabs.index);
    final total = lib.fold<int>(0, (a, b) => a + b.sizeBytes);
    final subtitle =
        (lib.length == 1 ? tr('1 saved · {size} on this phone', {'size': formatBytes(total)}) : tr('{n} saved · {size} on this phone', {'n': lib.length, 'size': formatBytes(total)}));
    final width = MediaQuery.of(context).size.width;
    final margin = SsLayout.margin(width);

    final body = Column(
      children: [
        if (ios)
          Padding(
            padding: EdgeInsets.fromLTRB(margin, 0, margin, SsSpace.xs),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  for (var i = 0; i < _tabLabels.length; i++)
                    ButtonSegment(value: i, label: Text(_tabLabels[i])),
                ],
                selected: {_tabs.index},
                onSelectionChanged: (v) => _tabs.animateTo(v.first),
              ),
            ),
          )
        else
          SsTabBar(controller: _tabs, labels: _tabLabels),
        if (!ios && !_selecting) _waitingShares(margin),
        // Swipe left / right between All · Photos · Videos.
        Expanded(
          child: EdgeSwipe(
            // Past the first page → back to the Status tab, on its last page.
            onPastStart: _backToStatus,
            child: TabBarView(
              controller: _tabs,
              children: [
                for (var t = 0; t < _tabLabels.length; t++)
                  _content(lib, _filter(lib, settings, t), settings, margin, t),
              ],
            ),
          ),
        ),
        if (_selecting) _selectionBar(items),
      ],
    );

    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selecting) _setSelecting(false);
      },
      child: Scaffold(
        appBar: ios ? null : _androidBar(subtitle, items),
        body: ios
            ? SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        margin,
                        SsSpace.xs,
                        margin - 8,
                        0,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selecting
                                      ? selectedLabel(_selected.length)
                                      : tr('Downloads'),
                                  style: SsText.iosLargeTitle.copyWith(
                                    color: c.textPrimary,
                                  ),
                                ),
                                Text(
                                  subtitle,
                                  style: SsText.bodyS.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ..._actions(items),
                        ],
                      ),
                    ),
                    const SizedBox(height: SsSpace.xs),
                    Expanded(child: body),
                  ],
                ),
              )
            : body,
      ),
    );
  }

  List<Widget> _actions(List<SavedItem> items) {
    if (_selecting) {
      final allSelected = items.isNotEmpty && _selected.length == items.length;
      return [
        TextButton(
          onPressed: () => setState(() {
            if (allSelected) {
              _selected.clear();
            } else {
              _selected
                ..clear()
                ..addAll(items.map((e) => e.id));
            }
          }),
          child: Text(allSelected ? tr('Clear') : tr('Select all')),
        ),
        IconButton(
          tooltip: tr('Cancel selection'),
          icon: const Icon(Icons.close_rounded),
          onPressed: () => _setSelecting(false),
        ),
      ];
    }
    return [
      IconButton(
        tooltip: tr('Select'),
        icon: const Icon(Icons.check_circle_outline_rounded),
        onPressed: items.isEmpty ? null : () => _setSelecting(true),
      ),
      _viewMenu(),
      const SettingsButton(),
    ];
  }

  /// Sort and layout live in one menu instead of a permanent toolbar row.
  Widget _viewMenu() {
    final settings = ref.watch(settingsProvider);
    final ctl = ref.read(settingsProvider.notifier);
    return PopupMenuButton<Object>(
      tooltip: tr('Sort and view'),
      icon: const Icon(Icons.swap_vert_rounded),
      onSelected: (v) {
        if (v is DownloadsSort) ctl.setSort(v);
        if (v is LibraryLayout) ctl.setLayout(v);
      },
      itemBuilder: (_) => [
        for (final (v, label) in [
          (DownloadsSort.dateSaved, tr('Sort by date saved')),
          (DownloadsSort.dateOfStatus, tr('Sort by date of status')),
          (DownloadsSort.size, tr('Sort by size')),
        ])
          CheckedPopupMenuItem<Object>(
            value: v,
            checked: settings.sort == v,
            child: Text(label),
          ),
        if (!isIosUi) ...[
          const PopupMenuDivider(),
          CheckedPopupMenuItem<Object>(
            value: LibraryLayout.grid,
            checked: settings.layout == LibraryLayout.grid,
            child: Text(tr('Grid view')),
          ),
          CheckedPopupMenuItem<Object>(
            value: LibraryLayout.list,
            checked: settings.layout == LibraryLayout.list,
            child: Text(tr('List view')),
          ),
        ],
      ],
    );
  }

  PreferredSizeWidget _androidBar(String subtitle, List<SavedItem> items) {
    final c = context.ss;
    if (_selecting) {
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
              ..addAll(items.map((e) => e.id));
          }
        }),
      );
    }
    return AppBar(
      toolbarHeight: 72,
      titleSpacing: SsLayout.screenMargin,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_selecting ? selectedLabel(_selected.length) : tr('Downloads')),
          if (!_selecting)
            Text(
              subtitle,
              style: SsText.bodyS.copyWith(
                color: c.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
        ],
      ),
      actions: _actions(items),
    );
  }

  Widget _content(
    List<SavedItem> lib,
    List<SavedItem> items,
    AppSettings settings,
    double margin,
    int tab,
  ) {
    if (lib.isEmpty) {
      return StateView(
        icon: Icons.download_rounded,
        title: tr('Nothing saved yet'),
        message:
            tr('Tap Save on any status to keep it here, even after it expires.'),
        primaryLabel: isIosUi ? tr('Import media') : tr('Explore statuses'),
        onPrimary: () => context.go(isIosUi ? Routes.import : Routes.status),
      );
    }
    if (items.isEmpty) {
      return StateView(
        icon: Icons.search_off_rounded,
        tone: StateTone.neutral,
        title: tr('Nothing matches'),
        message: tr('Try another tab.'),
      );
    }
    final width = MediaQuery.of(context).size.width;
    final cols = SsLayout.gridColumns(width);
    final ios = isIosUi;

    void open(int i) => context.push(
      Routes.viewer,
      extra: ViewerArgs(
        entries: [for (final x in items) ViewerEntry.saved(x)],
        index: i,
        backLabel: tr('Downloads'),
      ),
    );

    if (settings.layout == LibraryLayout.list && !ios) {
      final c = context.ss;
      return ListView.separated(
        padding: EdgeInsets.fromLTRB(margin, SsSpace.s, margin, SsSpace.x2l * 2),
        itemCount: items.length,
        separatorBuilder: (_, _) => Divider(height: 1, color: c.outline),
        itemBuilder: (_, i) {
          final it = items[i];
          final sel = _selected.contains(it.id);
          return InkWell(
            onTap: () => _selecting ? _toggle(it) : open(i),
            onLongPress: () {
              if (!_selecting) {
                _setSelecting(true);
                _toggle(it);
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: SsSpace.xs),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    height: 64,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          SavedImage(item: it, index: i, cacheWidth: 160),
                          if (it.isVideo)
                            Positioned(
                              bottom: 3,
                              left: 3,
                              child: DurationPill(ms: it.durationMs),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: SsSpace.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          it.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SsText.label.copyWith(color: c.textPrimary),
                        ),
                        Text(
                          '${originLabel(it.origin)} · ${formatBytes(it.sizeBytes)} · ${relativeTime(it.savedAt)}',
                          style: SsText.caption.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_selecting)
                    Icon(
                      sel
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: sel ? c.primary700 : c.textDisabled,
                    )
                  else ...[
                    PopupMenuButton<String>(
                      tooltip: tr('More'),
                      onSelected: (v) async {
                        final svc = ref.read(libraryServiceProvider);
                        if (v == 'share') await svc.share([it]);
                        if (v == 'export') await _export([it]);
                        if (v == 'delete') await _delete([it]);
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'share', child: Text(tr('Share'))),
                        PopupMenuItem(
                          value: 'export',
                          child: Text(tr('Export to gallery')),
                        ),
                        PopupMenuItem(value: 'delete', child: Text(tr('Delete'))),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    }

    final gap = ios ? SsLayout.gridGapIos : SsLayout.gridGapAndroid;
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(
        ios ? 0 : margin,
        SsSpace.m,
        ios ? 0 : margin,
        SsSpace.x2l * 2,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisSpacing: gap,
        crossAxisSpacing: gap,
        childAspectRatio: SsLayout.mediaTileAspect,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final it = items[i];
        return MediaTile(
          radius: ios ? 0 : 8,
          semanticLabel:
              '${it.isVideo ? tr('Video') : 'Photo'}, ${originLabel(it.origin)}',
          image: SavedImage(item: it, index: i),
          topLeft: SourceBadge(icon: originIcon(it.origin)),
          bottomLeft: it.isVideo ? DurationPill(ms: it.durationMs) : null,
          selectionMode: _selecting,
          selected: _selected.contains(it.id),
          onTap: () => _selecting ? _toggle(it) : open(i),
          onLongPress: () {
            if (!_selecting) {
              _setSelecting(true);
              _toggle(it);
            }
          },
        );
      },
    );
  }

  Future<void> _export(List<SavedItem> items) async {
    final ok = await ref.read(libraryServiceProvider).exportToGallery(items);
    if (!mounted) return;
    showInfoSnack(
      context,
      ok
          ? (items.length == 1
                ? tr('Exported to your gallery')
                : tr('Exported {n} items to your gallery', {'n': items.length}))
          : tr('Allow Save Status to add to Photos in Settings.'),
    );
  }

  Future<void> _delete(List<SavedItem> items) async {
    if (!await confirmDelete(context, items.length)) return;
    final svc = ref.read(libraryServiceProvider);
    for (final i in items) {
      await svc.delete(i);
    }
    if (mounted && _selecting) _setSelecting(false);
  }

  Widget _selectionBar(List<SavedItem> items) {
    final chosen = items.where((i) => _selected.contains(i.id)).toList();
    final c = context.ss;
    final svc = ref.read(libraryServiceProvider);

    Widget action(
      IconData icon,
      String label,
      VoidCallback? onTap, {
      Color? color,
    }) => Expanded(
      child: InkWell(
        onTap: chosen.isEmpty ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: chosen.isEmpty
                    ? c.textDisabled
                    : (color ?? c.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: SsText.caption.copyWith(
                  color: chosen.isEmpty
                      ? c.textDisabled
                      : (color ?? c.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.outline)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: Row(
        children: [
          action(Icons.ios_share_rounded, tr('Share'), () => svc.share(chosen)),
          action(Icons.photo_library_outlined, tr('Export'), () => _export(chosen)),
          action(
            Icons.delete_outline_rounded,
            tr('Delete'),
            () => _delete(chosen),
            color: c.error,
          ),
        ],
      ),
    );
  }
}
