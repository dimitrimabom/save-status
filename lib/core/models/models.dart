/// Domain models shared by every feature. Pure Dart, no Flutter or plugin types.
library;

import '../l10n/l10n.dart';

enum MediaKind { photo, video }

/// Where a saved item came from (spec 02 §2).
enum MediaOrigin { whatsapp, whatsappBusiness, photos, files, shareSheet }

/// The two Android status sources.
enum StatusSource {
  whatsapp('com.whatsapp', 'WhatsApp',
      'Android/media/com.whatsapp/WhatsApp/Media/.Statuses'),
  whatsappBusiness('com.whatsapp.w4b', 'WhatsApp Business',
      'Android/media/com.whatsapp.w4b/WhatsApp Business/Media/.Statuses');

  const StatusSource(this.package, this.label, this.initialPath);
  final String package;
  final String label;

  /// Folder the system picker opens on (primary storage, Android 11+).
  final String initialPath;

  MediaOrigin get origin => this == whatsapp
      ? MediaOrigin.whatsapp
      : MediaOrigin.whatsappBusiness;
}

/// State of one source (spec 02 §2 SourceConnection + 03 states 2, 3, 4, 12, 13).
enum SourceState {
  /// Nothing checked yet.
  unknown,
  notInstalled,
  notConnected,
  connected,
  revoked,
  folderMissing,
}

class SourceConnection {
  const SourceConnection({
    required this.source,
    this.state = SourceState.unknown,
    this.treeUri,
    this.lastScanAt,
    this.count = 0,
    this.installed = true,
  });

  final StatusSource source;
  final SourceState state;
  final String? treeUri;
  final DateTime? lastScanAt;
  final int count;

  /// Whether the WhatsApp app itself is on this phone (optimistic until the first check).
  final bool installed;

  bool get isConnected => state == SourceState.connected;

  SourceConnection copyWith({
    SourceState? state,
    String? treeUri,
    bool clearTree = false,
    DateTime? lastScanAt,
    int? count,
  }) =>
      SourceConnection(
        source: source,
        state: state ?? this.state,
        treeUri: clearTree ? null : (treeUri ?? this.treeUri),
        lastScanAt: lastScanAt ?? this.lastScanAt,
        count: count ?? this.count,
      );
}

/// A status found in WhatsApp's folder. A *reference*, not a copy: it can vanish any time.
class DetectedStatus {
  const DetectedStatus({
    required this.documentUri,
    required this.source,
    required this.kind,
    required this.name,
    required this.sizeBytes,
    required this.modifiedAt,
    this.durationMs,
    this.thumbnailPath,
    this.savedId,
  });

  final String documentUri;
  final StatusSource source;
  final MediaKind kind;
  final String name;
  final int sizeBytes;
  final DateTime modifiedAt;
  final int? durationMs;
  final String? thumbnailPath;

  /// Set when a saved copy with the same content hash exists.
  final String? savedId;

  bool get isDownloaded => savedId != null;

  DetectedStatus copyWith({
    int? durationMs,
    String? thumbnailPath,
    String? savedId,
    bool clearSaved = false,
  }) =>
      DetectedStatus(
        documentUri: documentUri,
        source: source,
        kind: kind,
        name: name,
        sizeBytes: sizeBytes,
        modifiedAt: modifiedAt,
        durationMs: durationMs ?? this.durationMs,
        thumbnailPath: thumbnailPath ?? this.thumbnailPath,
        savedId: clearSaved ? null : (savedId ?? this.savedId),
      );
}

/// A saved copy living in Save Status storage.
class SavedItem {
  const SavedItem({
    required this.id,
    required this.kind,
    required this.origin,
    required this.fileName,
    required this.localPath,
    required this.sha1,
    required this.sizeBytes,
    required this.savedAt,
    this.width = 0,
    this.height = 0,
    this.durationMs,
    this.sourceDate,
    this.isFavorite = false,
    this.exportedAt,
    this.thumbnailPath,
    this.sourceKey,
  });

  final String id;
  final MediaKind kind;
  final MediaOrigin origin;
  final String fileName;
  final String localPath;
  final String sha1;
  final int sizeBytes;
  final int width;
  final int height;
  final int? durationMs;
  final DateTime? sourceDate;
  final DateTime savedAt;
  final bool isFavorite;
  final DateTime? exportedAt;
  final String? thumbnailPath;

  /// Key of the status it was saved from (name + size); drives the "downloaded" badge.
  final String? sourceKey;

  bool get isVideo => kind == MediaKind.video;
}

/// A file waiting in the share inbox ("Shared to Save Status").
class InboxItem {
  const InboxItem({required this.path, required this.name, required this.kind});

  final String path;
  final String name;
  final MediaKind kind;
}

/// Something the viewer can show, whether a live status or a saved copy.
class ViewerEntry {
  const ViewerEntry.status(DetectedStatus this.status)
      : saved = null,
        inbox = null;
  const ViewerEntry.saved(SavedItem this.saved)
      : status = null,
        inbox = null;
  const ViewerEntry.inbox(InboxItem this.inbox)
      : status = null,
        saved = null;

  final DetectedStatus? status;
  final SavedItem? saved;
  final InboxItem? inbox;

  bool get isVideo =>
      status?.kind == MediaKind.video ||
      saved?.kind == MediaKind.video ||
      inbox?.kind == MediaKind.video;
}

/// Result of a save batch (spec 02 §3.4).
class SaveResult {
  const SaveResult({
    this.saved = const [],
    this.failed = 0,
    this.skippedDuplicates = 0,
    this.noSpace = false,
    this.neededBytes = 0,
    this.galleryFailed = 0,
  });

  final List<SavedItem> saved;
  final int failed;
  final int skippedDuplicates;
  final bool noSpace;
  final int neededBytes;

  /// Saved in the app but not written to the phone's gallery (access refused, write error).
  final int galleryFailed;
}

/// Decimal comma in French.
String _dec(String s) => L10n.code == 'fr' ? s.replaceAll('.', ',') : s;

String formatBytes(int bytes) {
  if (bytes < 1024) return tr('{n} B', {'n': bytes});
  final kb = bytes / 1024;
  if (kb < 1024) return tr('{n} KB', {'n': kb.toStringAsFixed(0)});
  final mb = kb / 1024;
  if (mb < 1024) return tr('{n} MB', {'n': _dec(mb.toStringAsFixed(mb < 10 ? 1 : 0))});
  return tr('{n} GB', {'n': _dec((mb / 1024).toStringAsFixed(1))});
}

String formatDuration(int? ms) {
  if (ms == null) return '';
  final s = (ms / 1000).round();
  final m = s ~/ 60;
  return '$m:${(s % 60).toString().padLeft(2, '0')}';
}

/// "just now", "{n} min ago", "{n} h ago", "Yesterday", then date (spec 01 §4).
String relativeTime(DateTime? t, {DateTime? now}) {
  if (t == null) return tr('Never');
  final n = now ?? DateTime.now();
  final d = n.difference(t);
  if (d.inMinutes < 1) return tr('just now');
  if (d.inMinutes < 60) return tr('{n} min ago', {'n': d.inMinutes});
  if (d.inHours < 24 && n.day == t.day) return tr('{n} h ago', {'n': d.inHours});
  final y = DateTime(n.year, n.month, n.day).subtract(Duration(days: 1));
  if (DateTime(t.year, t.month, t.day) == y) return tr('Yesterday');
  if (d.inHours < 24) return tr('{n} h ago', {'n': d.inHours});
  final m = [tr('Jan'), tr('Feb'), tr('Mar'), tr('Apr'), tr('May'), tr('Jun'), tr('Jul'), tr('Aug'), tr('Sep'), tr('Oct'), tr('Nov'), tr('Dec')];
  return '${t.day} ${m[t.month - 1]} ${t.year}';
}

String greeting([DateTime? now]) {
  final h = (now ?? DateTime.now()).hour;
  if (h < 12) return tr('Good morning');
  if (h < 18) return tr('Good afternoon');
  return tr('Good evening');
}
