import 'package:flutter/material.dart';
import '../../app/shell/settings_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/platform.dart';
import '../../app/router.dart';
import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/widgets/media_widgets.dart';
import '../../core/widgets/ss_card.dart';
import '../../core/widgets/state_view.dart';
import '../viewer/viewer_screen.dart';
import 'import_actions.dart';
import '../../core/l10n/l10n.dart';

final _importOrigins = {MediaOrigin.photos, MediaOrigin.files, MediaOrigin.shareSheet};

/// Items brought in by the user (share sheet, pickers), newest first.
final recentImportsProvider = Provider<List<SavedItem>>((ref) {
  final lib = ref.watch(libraryProvider).value ?? <SavedItem>[];
  return lib.where((i) => _importOrigins.contains(i.origin)).toList();
});

/// "Recent imports" grid with origin badges, shared by the iOS tab and the Android screen.
class RecentImportsGrid extends ConsumerWidget {
  const RecentImportsGrid({super.key, this.gap = 4, this.max = 12, String? backLabel})
      // ignore: prefer_initializing_formals
      : _backLabel = backLabel;
  final double gap;
  final int max;
  final String? _backLabel;
  String get backLabel => _backLabel ?? tr('Import');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(recentImportsProvider);
    final items = all.take(max).toList();
    if (items.isEmpty) {
      return StateView(
        compact: true,
        icon: Icons.move_to_inbox_outlined,
        title: tr('Nothing imported yet'),
        message: tr('Share a photo or video to Save Status, or pick one from Photos or Files.'),
        primaryLabel: tr('Import from Photos'),
        onPrimary: () => importFromPhotos(context, ref),
        secondaryLabel: isIosUi ? tr('How it works') : null,
        onSecondary: isIosUi ? () => context.push(Routes.addStatuses) : null,
      );
    }
    final cols = SsLayout.gridColumns(MediaQuery.of(context).size.width);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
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
          radius: isIosUi ? 0 : 8,
          semanticLabel: '${originLabel(it.origin)} ${it.isVideo ? tr('video') : 'photo'}',
          image: SavedImage(item: it, index: i),
          topLeft: SourceBadge(icon: originIcon(it.origin)),
          bottomLeft: it.isVideo ? DurationPill(ms: it.durationMs) : null,
          onTap: () => context.push(Routes.viewer,
              extra: ViewerArgs(
                entries: [for (final x in all) ViewerEntry.saved(x)],
                index: i,
                backLabel: backLabel,
              )),
        );
      },
    );
  }
}

/// iOS "Import" tab: where media is *added*, never discovered (spec 01 §3.7).
class ImportScreen extends ConsumerWidget {
  const ImportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.ss;
    final inbox = ref.watch(inboxProvider).value ?? const <InboxItem>[];
    final recent = ref.watch(recentImportsProvider);

    Widget row(IconData icon, Color color, String title, String subtitle,
        {int? badge, required VoidCallback onTap, bool last = false}) {
      return Column(children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SsSpace.m, vertical: SsSpace.s),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: Colors.white, size: 19),
                ),
                const SizedBox(width: SsSpace.s),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: SsText.body.copyWith(color: c.textPrimary)),
                    Text(subtitle, style: SsText.caption.copyWith(color: c.textSecondary)),
                  ]),
                ),
                if (badge != null && badge > 0) CountBadge(badge),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, color: c.textDisabled),
              ]),
            ),
          ),
        ),
        if (!last) Divider(height: 1, indent: 60, color: c.outline),
      ]);
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: SsSpace.x2l),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, SsSpace.xs, SsSpace.xs, 0),
              child: Row(children: [
                Expanded(child: Text(tr('Import'), style: SsText.iosLargeTitle.copyWith(color: c.textPrimary))),
                TextButton(
                  onPressed: () => context.push(Routes.addStatuses),
                  child: Text(tr('How it works')),
                ),
                const SettingsButton(),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, SsSpace.s, SsLayout.screenMargin, SsSpace.xs),
              child: Text(tr('ADD FROM'),
                  style: SsText.caption.copyWith(color: c.textSecondary, letterSpacing: 0.6)),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: SsLayout.screenMargin),
              decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(SsRadius.iosList)),
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                row(Icons.move_to_inbox_rounded, c.primary700, tr('Shared to Save Status'),
                    (inbox.length == 1 ? tr('1 item from the share sheet') : tr('{n} items from the share sheet', {'n': inbox.length})),
                    badge: inbox.length, onTap: () => context.push(Routes.shared)),
                row(Icons.photo_outlined, const Color(0xFF3B7DB8), tr('Photos & Videos'), tr('Pick from your library'),
                    onTap: () => importFromPhotos(context, ref)),
                row(Icons.folder_outlined, const Color(0xFF66756D), tr('Files'), tr('iCloud Drive, On My iPhone and more'),
                    onTap: () => importFromFiles(context, ref), last: true),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, SsSpace.s, SsLayout.screenMargin, 0),
              child: Text(
                tr('iPhone doesn’t let apps read WhatsApp’s storage. Statuses arrive only when you share or import them.'),
                style: SsText.caption.copyWith(color: c.textSecondary),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, SsSpace.l, SsSpace.xs, SsSpace.xs),
              child: SectionLabel(tr('Recent imports'),
                  action: recent.isEmpty ? null : tr('See all'), onAction: () => context.go(Routes.downloads)),
            ),
            RecentImportsGrid(gap: SsLayout.gridGapIos),
          ],
        ),
      ),
    );
  }
}
