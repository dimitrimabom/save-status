import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

import '../db/app_database.dart';
import '../models/models.dart';
import 'platform_bridge.dart';

/// What to do with a file whose content is already saved (spec 03 state 10).
enum DuplicateChoice { skip, keepBoth }

typedef DuplicateResolver = Future<DuplicateChoice> Function(SavedItem existing, MediaKind kind);

/// One thing to save, whatever its origin.
class SaveCandidate {
  const SaveCandidate({
    required this.source,
    required this.name,
    required this.kind,
    required this.origin,
    required this.sizeBytes,
    this.sourceDate,
    this.durationMs,
    this.isLocalFile = false,
    this.statusKey,
    this.deleteAfter = false,
  });

  /// `content://` URI (status) or a file path (import).
  final String source;
  final String name;
  final MediaKind kind;
  final MediaOrigin origin;
  final int sizeBytes;
  final DateTime? sourceDate;
  final int? durationMs;
  final bool isLocalFile;

  /// Stable key of the status (name + size) used to show the "downloaded" badge.
  final String? statusKey;

  /// Delete the local source afterwards (share inbox items).
  final bool deleteAfter;
}

const _freeSpaceMargin = 20 * 1024 * 1024;

/// Owns the saved library: save pipeline, export, share, delete (spec 02 §3.4, §5).
class LibraryService {
  LibraryService({
    required this.db,
    required this.bridge,
    required this.root,
    Future<bool> Function(SavedItem)? addToGallery,
  }) : _addToGallery = addToGallery ?? _writeToGallery;

  final Future<bool> Function(SavedItem) _addToGallery;

  final AppDatabase db;
  final PlatformBridge bridge;
  final Directory root;

  Directory get mediaDir => Directory('${root.path}/media');
  Directory get thumbsDir => Directory('${root.path}/thumbs');
  Directory get statusThumbsDir => Directory('${root.path}/cache/status');
  Directory get inboxDir => Directory('${root.path}/inbox');

  /// `SaveStatus_YYYYMMDD_HHMMSS[_n].ext`, local time of saving (spec 02 §5).
  String nextFileName(String original, {DateTime? now}) {
    final t = now ?? DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp = '${t.year}${two(t.month)}${two(t.day)}_${two(t.hour)}${two(t.minute)}${two(t.second)}';
    final dot = original.lastIndexOf('.');
    final ext = dot > 0 && original.length - dot <= 6 ? original.substring(dot).toLowerCase() : '.jpg';
    var name = 'SaveStatus_$stamp$ext';
    var n = 2;
    while (File('${mediaDir.path}/$name').existsSync()) {
      name = 'SaveStatus_${stamp}_$n$ext';
      n++;
    }
    return name;
  }

  Future<bool> hasSpaceFor(int bytes) async {
    await mediaDir.create(recursive: true);
    final free = await bridge.freeSpace(mediaDir.path);
    if (free == null) return true;
    return free >= bytes + _freeSpaceMargin;
  }

  /// Runs the pipeline: free-space check → stream copy + SHA-1 → duplicate check → insert.
  Future<SaveResult> save(
    List<SaveCandidate> items, {
    required DuplicateResolver onDuplicate,
    void Function(int done, int total)? onProgress,
  }) async {
    final total = items.fold<int>(0, (a, b) => a + b.sizeBytes);
    if (!await hasSpaceFor(total)) {
      return SaveResult(noSpace: true, neededBytes: total + _freeSpaceMargin);
    }
    await mediaDir.create(recursive: true);
    final saved = <SavedItem>[];
    var failed = 0;
    var galleryFailed = 0;
    var skipped = 0;
    var done = 0;
    for (final c in items) {
      File? tmp;
      try {
        final name = nextFileName(c.name);
        final dest = '${mediaDir.path}/$name';
        tmp = File(dest);
        final copy = c.isLocalFile ? await _copyLocal(c.source, dest) : await bridge.copyTo(c.source, dest);

        final existing = await db.bySha1(copy.sha1);
        if (existing != null) {
          final choice = await onDuplicate(existing, c.kind);
          if (choice == DuplicateChoice.skip) {
            await tmp.delete();
            skipped++;
            if (c.deleteAfter) _quietDelete(c.source);
            onProgress?.call(++done, items.length);
            continue;
          }
        }

        var info = const NativeMediaInfo();
        try {
          info = await bridge.mediaInfo('file://$dest', video: c.kind == MediaKind.video);
        } catch (_) {}
        final thumb = c.kind == MediaKind.video ? await _makeThumb(dest, name) : null;
        final item = SavedItem(
          id: _uuid(),
          kind: c.kind,
          origin: c.origin,
          fileName: name,
          localPath: dest,
          sha1: copy.sha1,
          sizeBytes: copy.size,
          width: info.width,
          height: info.height,
          durationMs: info.durationMs ?? c.durationMs,
          sourceDate: c.sourceDate,
          savedAt: DateTime.now(),
          thumbnailPath: thumb,
          sourceKey: c.statusKey,
        );
        await db.insertItem(item);
        saved.add(item);
        // Saving means "in my phone's gallery". The app copy above feeds the Downloads page.
        try {
          if (await _addToGallery(item)) {
            await db.markExported(item.id);
          } else {
            galleryFailed++;
          }
        } catch (_) {
          galleryFailed++;
        }
        if (c.deleteAfter) _quietDelete(c.source);
      } catch (_) {
        failed++;
        try {
          if (tmp != null && tmp.existsSync()) await tmp.delete();
        } catch (_) {}
      }
      onProgress?.call(++done, items.length);
    }
    return SaveResult(
        saved: saved, failed: failed, skippedDuplicates: skipped, galleryFailed: galleryFailed);
  }

  Future<CopyResult> _copyLocal(String from, String dest) async {
    final out = File(dest).openWrite();
    final sink = _HashSink();
    final hasher = sha1.startChunkedConversion(sink);
    var size = 0;
    try {
      await for (final chunk in File(from).openRead()) {
        hasher.add(chunk);
        out.add(chunk);
        size += chunk.length;
      }
    } finally {
      hasher.close();
      await out.close();
    }
    return CopyResult(sink.digest.toString(), size);
  }

  Future<String?> _makeThumb(String path, String name) async {
    await thumbsDir.create(recursive: true);
    final dest = '${thumbsDir.path}/$name.jpg';
    final ok = await bridge.thumbnail('file://$path', video: true, dest: dest);
    return ok ? dest : null;
  }

  void _quietDelete(String path) {
    try {
      File(path).deleteSync();
    } catch (_) {}
  }


  /// Deletes the file and the row. Exported gallery copies are not touched.
  Future<void> delete(SavedItem item) async {
    for (final p in [item.localPath, item.thumbnailPath]) {
      if (p == null) continue;
      try {
        await File(p).delete();
      } catch (_) {}
    }
    await db.deleteById(item.id);
  }

  Future<int> deleteWhere(bool Function(SavedItem) test) async {
    var n = 0;
    for (final i in await db.all()) {
      if (test(i)) {
        await delete(i);
        n++;
      }
    }
    return n;
  }

  /// Exports to `Pictures/SaveStatus` or `Movies/SaveStatus` (Android) / Photos album (iOS).
  /// Returns false when the user refused access.
  Future<bool> exportToGallery(List<SavedItem> items) async {
    for (final i in items) {
      if (!await _addToGallery(i)) return false;
      await db.markExported(i.id);
    }
    return true;
  }

  static Future<bool> _writeToGallery(SavedItem i) async {
    if (!await Gal.hasPermission(toAlbum: true)) {
      if (!await Gal.requestPermission(toAlbum: true)) return false;
    }
    if (i.isVideo) {
      await Gal.putVideo(i.localPath, album: 'SaveStatus');
    } else {
      await Gal.putImage(i.localPath, album: 'SaveStatus');
    }
    return true;
  }

  Future<void> share(List<SavedItem> items) => SharePlus.instance.share(
        ShareParams(files: [for (final i in items) XFile(i.localPath)]),
      );

  /// Bytes used by saved media.
  Future<int> usedBytes() async => (await db.all()).fold<int>(0, (a, b) => a + b.sizeBytes);

  /// Clears thumbnails and status caches without touching saved media.
  Future<void> clearCache() async {
    for (final d in [statusThumbsDir, Directory('${root.path}/cache')]) {
      try {
        if (d.existsSync()) await d.delete(recursive: true);
      } catch (_) {}
    }
  }

  // ---- Share inbox ---------------------------------------------------------------------------

  static const _photoExt = {'jpg', 'jpeg', 'png', 'webp', 'gif', 'heic', 'heif', 'bmp'};

  static MediaKind kindOfName(String name) {
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    return _photoExt.contains(ext) ? MediaKind.photo : MediaKind.video;
  }

  Future<List<InboxItem>> inbox() async {
    if (!inboxDir.existsSync()) return const [];
    final files = inboxDir.listSync().whereType<File>().toList()
      ..sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    return [
      for (final f in files)
        InboxItem(
          path: f.path,
          name: f.path.split(RegExp(r'[\\/]')).last,
          kind: kindOfName(f.path),
        ),
    ];
  }

  /// Drops received files the user does not want to keep. The originals are not touched.
  void discardInbox(List<InboxItem> items) {
    for (final i in items) {
      _quietDelete(i.path);
    }
  }

  /// Copies a picked file (Photos / Files) into the inbox-free import path.
  SaveCandidate candidateFromFile(String path, MediaOrigin origin, {bool deleteAfter = false}) {
    final f = File(path);
    final name = path.split(RegExp(r'[\\/]')).last;
    return SaveCandidate(
      source: path,
      name: name,
      kind: kindOfName(name),
      origin: origin,
      sizeBytes: f.existsSync() ? f.lengthSync() : 0,
      sourceDate: f.existsSync() ? f.lastModifiedSync() : null,
      isLocalFile: true,
      deleteAfter: deleteAfter,
    );
  }
}

class _HashSink implements Sink<Digest> {
  late Digest digest;
  @override
  void add(Digest data) => digest = data;
  @override
  void close() {}
}

int _counter = 0;
String _uuid() {
  final t = DateTime.now().microsecondsSinceEpoch.toRadixString(16);
  final r = (DateTime.now().microsecond * 7919 + (_counter++) * 104729).toRadixString(16);
  return '$t-$r';
}
