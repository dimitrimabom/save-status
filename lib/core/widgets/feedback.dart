import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/tokens.dart';
import '../models/models.dart';
import '../services/library_service.dart';
import 'app_toast.dart';
import 'state_view.dart' show warningTint;
import '../l10n/l10n.dart';

/// Toast: download successful (about 2 s, "View" → Downloads).
void showSavedSnack(BuildContext context, int count, VoidCallback onView, {bool inGallery = true}) {
  HapticFeedback.mediumImpact();
  AppToast.show(
    context,
    message: !inGallery
        ? tr('Saved in the app, but not in your gallery')
        : count == 1
            ? tr('Saved to your gallery')
            : tr('{n} items saved to your gallery', {'n': count}),
    icon: Icons.check_circle_rounded,
    iconColor: SsSnackbarColors.actionSuccess,
    actionLabel: tr('View'),
    onAction: onView,
  );
}

/// Toast: download failed (a little longer so "Retry" can be reached).
void showFailedSnack(BuildContext context, int count, VoidCallback onRetry) {
  AppToast.show(
    context,
    message: count == 1 ? tr('Couldn’t save 1 item') : tr('Couldn’t save {n} items', {'n': count}),
    icon: Icons.error_outline_rounded,
    iconColor: SsSnackbarColors.actionError,
    actionLabel: tr('Retry'),
    actionColor: SsSnackbarColors.actionError,
    onAction: onRetry,
    duration: const Duration(seconds: 5),
  );
}

void showInfoSnack(BuildContext context, String message) =>
    AppToast.show(context, message: message);

Widget _dialogIcon(BuildContext context, IconData icon, Color fg, Color bg) => Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, color: fg, size: 26),
    );

/// State 10: duplicate detected. Default = Skip.
Future<DuplicateChoice> showDuplicateDialog(BuildContext context, MediaKind kind) async {
  final c = context.ss;
  final r = await showDialog<DuplicateChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: _dialogIcon(ctx, Icons.copy_rounded, c.primary700, c.surfaceSecondary),
      title: Text(tr('Already saved')),
      content: Text(
          kind == MediaKind.video ? tr('This video is already in Downloads. Save another copy?') : tr('This photo is already in Downloads. Save another copy?')),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, DuplicateChoice.keepBoth),
            child: Text(tr('Keep both'))),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, DuplicateChoice.skip), child: Text(tr('Skip'))),
      ],
    ),
  );
  return r ?? DuplicateChoice.skip;
}

enum StorageFullChoice { manage, photosOnly, cancel }

/// State 11: storage full.
Future<StorageFullChoice> showStorageFullDialog(
  BuildContext context, {
  required int neededBytes,
  required int items,
  required bool canSavePhotosOnly,
}) async {
  final c = context.ss;
  final mb = (neededBytes / (1024 * 1024)).ceil();
  final r = await showDialog<StorageFullChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: _dialogIcon(ctx, Icons.storage_rounded, c.warningText, warningTint(ctx)),
      title: Text(tr('Not enough space')),
      content: Text(items == 1 ? tr('Free at least {mb} MB to save these {n} item.', {'mb': mb, 'n': items}) : tr('Free at least {mb} MB to save these {n} items.', {'mb': mb, 'n': items})),
      actions: [
        if (canSavePhotosOnly)
          TextButton(
              onPressed: () => Navigator.pop(ctx, StorageFullChoice.photosOnly),
              child: Text(tr('Save photos only'))),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, StorageFullChoice.manage),
            child: Text(tr('Manage storage'))),
      ],
    ),
  );
  return r ?? StorageFullChoice.cancel;
}

Future<bool> confirmDelete(BuildContext context, int count) async {
  final c = context.ss;
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: _dialogIcon(ctx, Icons.delete_outline_rounded, c.error, c.error.withValues(alpha: 0.12)),
      title: Text(count == 1 ? tr('Delete this item?') : tr('Delete {n} items?', {'n': count})),
      content: Text(
          tr('This removes it from Save Status. The copy in your gallery is not touched.')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Cancel'))),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: c.error, foregroundColor: Theme.of(ctx).colorScheme.onError),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(tr('Delete')),
        ),
      ],
    ),
  );
  return r ?? false;
}

Future<void> showInfoDialog(BuildContext context, String title, String message) => showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ),
    );
