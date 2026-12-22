import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'models/models.dart';
import 'providers.dart';
import 'services/hidden_statuses.dart';
import 'services/library_service.dart';
import 'services/status_service.dart';
import 'widgets/app_toast.dart';
import 'widgets/feedback.dart';
import './l10n/l10n.dart';

/// Runs the save pipeline and reports the outcome the way the design asks: snackbars 8 and 9,
/// dialogs 10 and 11. Never blocks browsing.
Future<SaveResult> runSave(
  BuildContext context,
  WidgetRef ref,
  List<SaveCandidate> items, {
  bool offerPhotosOnly = true,
}) async {
  final lib = ref.read(libraryServiceProvider);
  final result = await lib.save(
    items,
    onDuplicate: (existing, kind) async {
      if (!context.mounted) return DuplicateChoice.skip;
      return showDuplicateDialog(context, kind);
    },
  );
  if (!context.mounted) return result;

  if (result.noSpace) {
    final hasPhotos = items.any((i) => i.kind == MediaKind.photo);
    final hasVideos = items.any((i) => i.kind == MediaKind.video);
    final choice = await showStorageFullDialog(
      context,
      neededBytes: result.neededBytes,
      items: items.length,
      canSavePhotosOnly: offerPhotosOnly && hasPhotos && hasVideos,
    );
    if (!context.mounted) return result;
    switch (choice) {
      case StorageFullChoice.manage:
        context.push('/settings/storage');
      case StorageFullChoice.photosOnly:
        return runSave(context, ref, items.where((i) => i.kind == MediaKind.photo).toList(),
            offerPhotosOnly: false);
      case StorageFullChoice.cancel:
        break;
    }
    return result;
  }

  if (result.failed > 0) {
    showFailedSnack(context, result.failed, () => runSave(context, ref, items));
  } else if (result.saved.isNotEmpty) {
    // The screen that saved may be closed by the time "View" is tapped: keep the router itself.
    final router = GoRouter.of(context);
    showSavedSnack(context, result.saved.length, () => router.go('/downloads'),
        inGallery: result.galleryFailed == 0);
  }
  return result;
}

SaveCandidate candidateFromStatus(DetectedStatus s) => SaveCandidate(
      source: s.documentUri,
      name: s.name,
      kind: s.kind,
      origin: s.source.origin,
      sizeBytes: s.sizeBytes,
      sourceDate: s.modifiedAt,
      durationMs: s.durationMs,
      statusKey: statusKey(s.name, s.sizeBytes),
    );

Future<SaveResult> saveStatuses(BuildContext context, WidgetRef ref, List<DetectedStatus> items) =>
    runSave(context, ref, [for (final s in items) candidateFromStatus(s)]);

/// Shares detected statuses: copies them to a temp folder first (they live behind SAF).
Future<void> shareStatuses(BuildContext context, WidgetRef ref, List<DetectedStatus> items) async {
  final lib = ref.read(libraryServiceProvider);
  final bridge = ref.read(platformBridgeProvider);
  try {
    final tmp = <SavedItem>[];
    for (final s in items) {
      final dest = '${lib.root.path}/cache/share/${s.name}';
      await bridge.copyTo(s.documentUri, dest);
      tmp.add(SavedItem(
        id: 'tmp',
        kind: s.kind,
        origin: s.source.origin,
        fileName: s.name,
        localPath: dest,
        sha1: '',
        sizeBytes: s.sizeBytes,
        savedAt: DateTime.now(),
      ));
    }
    await lib.share(tmp);
  } catch (_) {
    if (context.mounted) showInfoSnack(context, tr('Couldn’t share these items'));
  }
}

/// Saves everything waiting in "Shared to Save Status" and clears the inbox.
Future<SaveResult> saveInbox(BuildContext context, WidgetRef ref, List<InboxItem> items) async {
  final lib = ref.read(libraryServiceProvider);
  final r = await runSave(context, ref, [
    for (final i in items)
      SaveCandidate(
        source: i.path,
        name: i.name,
        kind: i.kind,
        origin: MediaOrigin.shareSheet,
        sizeBytes: lib.candidateFromFile(i.path, MediaOrigin.shareSheet).sizeBytes,
        isLocalFile: true,
        deleteAfter: true,
      ),
  ]);
  await ref.read(inboxProvider.notifier).refresh();
  return r;
}

/// Hides statuses from every list. Nothing is deleted: WhatsApp's files stay untouched and a saved
/// copy in Downloads stays too. Undo is one tap on the snackbar.
void hideStatuses(BuildContext context, WidgetRef ref, List<DetectedStatus> statuses) {
  if (statuses.isEmpty) return;
  final store = ref.read(hiddenStatusesProvider.notifier);
  final keys = [for (final s in statuses) statusKey(s.name, s.sizeBytes)];
  store.hide(statuses);
  HapticFeedback.selectionClick();
  AppToast.show(
    context,
    message: statuses.length == 1 ? tr('Status hidden') : tr('Hid {n} statuses', {'n': statuses.length}),
    actionLabel: tr('Undo'),
    onAction: () => store.unhide(keys),
  );
}
