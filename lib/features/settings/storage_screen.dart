import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/services/status_service.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/ss_card.dart';
import '../../core/l10n/l10n.dart';

/// Settings › Storage: what saved media uses, clear cache, delete by type (spec 01 §3.12).
class StorageScreen extends ConsumerWidget {
  const StorageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.ss;
    final lib = ref.watch(libraryProvider).value ?? const <SavedItem>[];
    final photos = lib.where((i) => !i.isVideo).toList();
    final videos = lib.where((i) => i.isVideo).toList();
    int sum(List<SavedItem> l) => l.fold(0, (a, b) => a + b.sizeBytes);
    final svc = ref.read(libraryServiceProvider);

    Future<void> deleteAll(String label, List<SavedItem> items) async {
      if (items.isEmpty) return;
      final ok = await confirmDelete(context, items.length);
      if (!ok) return;
      for (final i in items) {
        await svc.delete(i);
      }
      if (context.mounted) showInfoSnack(context, tr('Deleted {n} {label}', {'n': items.length, 'label': label}));
    }

    Widget stat(String label, int count, int bytes) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SsSpace.xs),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(formatBytes(bytes), style: SsText.titleL.copyWith(color: c.textPrimary)),
              Text('$label · $count', style: SsText.bodyS.copyWith(color: c.textSecondary)),
            ]),
          ),
        );

    Widget action(IconData icon, String title, String subtitle, VoidCallback onTap, {Color? color}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: SsSpace.s),
          child: SsCard(
            onTap: onTap,
            semanticLabel: title,
            child: Row(children: [
              Icon(icon, color: color ?? c.textSecondary),
              const SizedBox(width: SsSpace.m),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: SsText.body.copyWith(color: color ?? c.textPrimary)),
                  Text(subtitle, style: SsText.bodyS.copyWith(color: c.textSecondary)),
                ]),
              ),
            ]),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: tr('Back'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(tr('Storage')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, SsSpace.xs, SsLayout.screenMargin, SsSpace.x2l),
        children: [
          SsCard(
            padding: const EdgeInsets.symmetric(vertical: SsSpace.m),
            child: Row(children: [
              stat('Photos', photos.length, sum(photos)),
              Container(width: 1, height: 40, color: c.outline),
              stat(tr('Videos'), videos.length, sum(videos)),
            ]),
          ),
          const SizedBox(height: SsSpace.s),
          Text(tr('{size} used by saved media', {'size': formatBytes(sum(lib))}),
              style: SsText.bodyS.copyWith(color: c.textSecondary)),
          const SizedBox(height: SsSpace.l),
          action(Icons.cleaning_services_outlined, tr('Clear cache'),
              tr('Removes thumbnails and temporary files. Saved media is not touched.'), () async {
            await svc.clearCache();
            // The status thumbnails were just deleted: make them again when they are next shown.
            ref.invalidate(statusMetaProvider);
            if (context.mounted) showInfoSnack(context, tr('Cache cleared'));
          }),
          action(Icons.photo_outlined, tr('Delete all photos'), tr('{n} saved · {size}', {'n': photos.length, 'size': formatBytes(sum(photos))}),
              () => deleteAll(tr('photos'), photos),
              color: c.error),
          action(Icons.videocam_outlined, tr('Delete all videos'), tr('{n} saved · {size}', {'n': videos.length, 'size': formatBytes(sum(videos))}),
              () => deleteAll(tr('videos'), videos),
              color: c.error),
        ],
      ),
    );
  }
}
