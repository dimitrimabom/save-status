import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/actions.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/widgets/feedback.dart';
import '../../core/l10n/l10n.dart';

/// Photo picker (no permission needed on Android 13+, PHPicker on iOS). Picked items are copied
/// into Downloads; the originals stay untouched.
Future<void> importFromPhotos(BuildContext context, WidgetRef ref) async {
  try {
    final picked = await ImagePicker().pickMultipleMedia();
    if (picked.isEmpty || !context.mounted) return;
    final lib = ref.read(libraryServiceProvider);
    await runSave(context, ref, [
      for (final f in picked) lib.candidateFromFile(f.path, MediaOrigin.photos),
    ]);
  } catch (_) {
    if (context.mounted) showInfoSnack(context, tr('Couldn’t open the photo picker'));
  }
}

/// Document picker for images and videos (Phone storage, SD card, Drive and other providers).
Future<void> importFromFiles(BuildContext context, WidgetRef ref) async {
  try {
    final picked = await FilePicker.pickFiles(type: FileType.media);
    if (picked.isEmpty || !context.mounted) return;
    final lib = ref.read(libraryServiceProvider);
    await runSave(context, ref, [
      for (final f in picked)
        if (f.path != null) lib.candidateFromFile(f.path!, MediaOrigin.files),
    ]);
  } catch (_) {
    if (context.mounted) showInfoSnack(context, tr('Couldn’t open the file picker'));
  }
}
