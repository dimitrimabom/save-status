import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/platform.dart';
import '../../app/router.dart';
import '../../app/theme/tokens.dart';
import '../../core/actions.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/media_widgets.dart';
import '../../core/widgets/state_view.dart';
import '../viewer/viewer_screen.dart';
import '../../core/l10n/l10n.dart';

/// "Shared to Save Status": files sent from other apps through the share sheet, waiting to be kept.
class SharedInboxScreen extends ConsumerWidget {
  const SharedInboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inbox = ref.watch(inboxProvider).value ?? const <InboxItem>[];
    final cols = SsLayout.gridColumns(MediaQuery.of(context).size.width);
    final c = context.ss;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: tr('Back'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go(Routes.start),
        ),
        title: Text(tr('Shared to Save Status')),
        actions: [
          if (inbox.isNotEmpty)
            IconButton(
              tooltip: tr('Delete'),
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                if (!await confirmDelete(context, inbox.length) || !context.mounted) return;
                ref.read(libraryServiceProvider).discardInbox(inbox);
                await ref.read(inboxProvider.notifier).refresh();
                if (!context.mounted) return;
                context.canPop() ? context.pop() : context.go(Routes.start);
              },
            ),
        ],
      ),
      body: inbox.isEmpty
          ? StateView(
              icon: Icons.move_to_inbox_outlined,
              title: tr('Nothing imported yet'),
              message: isIosUi
                  ? tr('Share a photo or video to Save Status, or pick one from Photos or Files.')
                  : tr('In any app, tap Share and pick Save Status to send media here.'),
            )
          : Column(children: [
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(SsLayout.screenMarginCompact - 4),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: SsLayout.gridGapAndroid,
                    crossAxisSpacing: SsLayout.gridGapAndroid,
                    childAspectRatio: SsLayout.mediaTileAspect,
                  ),
                  itemCount: inbox.length,
                  itemBuilder: (_, i) {
                    final it = inbox[i];
                    return MediaTile(
                      semanticLabel: (it.kind == MediaKind.video ? tr('Shared video') : tr('Shared photo')),
                      image: InboxImage(item: it, index: i),
                      topLeft: SourceBadge(icon: originIcon(MediaOrigin.shareSheet)),
                      bottomLeft: it.kind == MediaKind.video ? const DurationPill(ms: null) : null,
                      onTap: () => context.push(Routes.viewer,
                          extra: ViewerArgs(
                            entries: [for (final x in inbox) ViewerEntry.inbox(x)],
                            index: i,
                            backLabel: tr('Shared'),
                          )),
                    );
                  },
                ),
              ),
              Container(
                decoration: BoxDecoration(
                    color: c.surface, border: Border(top: BorderSide(color: c.outline))),
                padding: EdgeInsets.fromLTRB(SsSpace.m, SsSpace.s, SsSpace.m,
                    SsSpace.s + MediaQuery.of(context).padding.bottom),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: Text(inbox.length == 1 ? tr('Save 1 item') : tr('Save {n} items', {'n': inbox.length})),
                    onPressed: () async {
                      await saveInbox(context, ref, inbox);
                      // All kept: show them in Downloads rather than an empty screen.
                      final left = ref.read(inboxProvider).value ?? const <InboxItem>[];
                      if (context.mounted && left.isEmpty) context.go(Routes.downloads);
                    },
                  ),
                ),
              ),
            ]),
    );
  }
}
