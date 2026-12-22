import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Result of a native stream-copy: content hash + bytes written.
class CopyResult {
  const CopyResult(this.sha1, this.size);
  final String sha1;
  final int size;
}

class NativeEntry {
  const NativeEntry({
    required this.uri,
    required this.name,
    required this.mime,
    required this.size,
    required this.modified,
  });
  final String uri;
  final String name;
  final String mime;
  final int size;
  final DateTime modified;
  bool get isVideo => mime.startsWith('video/');
}

class NativeMediaInfo {
  const NativeMediaInfo({this.durationMs, this.width = 0, this.height = 0});
  final int? durationMs;
  final int width;
  final int height;
}

/// Everything that needs native code. Android-only features resolve to harmless
/// defaults elsewhere so the UI never has to special-case a missing channel.
abstract class PlatformBridge {
  bool get supportsStatusSources;
  Future<bool> isInstalled(String package);
  Future<bool> launchApp(String package);

  /// Opens the system folder picker on [initialPath]. Returns the persisted tree URI.
  Future<String?> pickTree(String initialPath);
  Future<List<String>> persistedTrees();
  Future<void> releaseTree(String uri);

  /// `null` when the folder can no longer be read.
  Future<List<NativeEntry>?> listChildren(String treeUri);
  Future<CopyResult> copyTo(String uri, String dest);
  Future<Uint8List?> readBytes(String uri);
  Future<bool> thumbnail(String uri, {required bool video, required String dest, int size});
  Future<NativeMediaInfo> mediaInfo(String uri, {required bool video});
  Future<int?> freeSpace(String path);

  /// Fires when a share intent finished copying into the inbox.
  Stream<void> get inboxChanged;

  /// True once after a share: the "Shared to Save Status" screen must open. A share can start the
  /// app, in which case the event above is sent before anything listens to it.
  Future<bool> takeShare();

  /// Turns the periodic look for new statuses (app closed) on or off.
  Future<void> setBackgroundScan(bool enabled);
}

class MethodChannelBridge implements PlatformBridge {
  MethodChannelBridge() {
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'inboxChanged') _inbox.add(null);
      return null;
    });
  }

  static const _ch = MethodChannel('com.altplus.savestatus/platform');
  final _inbox = StreamController<void>.broadcast();

  bool get _android => defaultTargetPlatform == TargetPlatform.android;

  @override
  bool get supportsStatusSources => _android;

  @override
  Stream<void> get inboxChanged => _inbox.stream;

  Future<T?> _call<T>(String m, [Map<String, Object?>? args]) async {
    if (!_android) return null;
    try {
      return await _ch.invokeMethod<T>(m, args);
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<bool> isInstalled(String package) async =>
      await _call<bool>('isInstalled', {'package': package}) ?? false;

  @override
  Future<bool> launchApp(String package) async =>
      await _call<bool>('launchApp', {'package': package}) ?? false;

  @override
  Future<String?> pickTree(String initialPath) =>
      _call<String>('pickTree', {'initialPath': initialPath});

  @override
  Future<List<String>> persistedTrees() async =>
      (await _call<List<Object?>>('persistedTrees'))?.cast<String>() ?? const [];

  @override
  Future<void> releaseTree(String uri) async => _call('releaseTree', {'uri': uri});

  @override
  Future<List<NativeEntry>?> listChildren(String treeUri) async {
    final raw = await _call<List<Object?>>('listChildren', {'treeUri': treeUri});
    if (raw == null) return null;
    return [
      for (final e in raw.cast<Map<Object?, Object?>>())
        NativeEntry(
          uri: e['uri']! as String,
          name: e['name']! as String,
          mime: e['mime']! as String,
          size: (e['size'] as num?)?.toInt() ?? 0,
          modified: DateTime.fromMillisecondsSinceEpoch((e['modified'] as num?)?.toInt() ?? 0),
        ),
    ];
  }

  @override
  Future<CopyResult> copyTo(String uri, String dest) async {
    final r = await _call<Map<Object?, Object?>>('copyTo', {'uri': uri, 'dest': dest});
    if (r == null) throw StateError('copy failed');
    return CopyResult(r['sha1']! as String, (r['size']! as num).toInt());
  }

  @override
  Future<Uint8List?> readBytes(String uri) => _call<Uint8List>('readBytes', {'uri': uri});

  @override
  Future<bool> thumbnail(String uri,
          {required bool video, required String dest, int size = 360}) async =>
      await _call<bool>('thumbnail', {'uri': uri, 'video': video, 'dest': dest, 'size': size}) ??
      false;

  @override
  Future<NativeMediaInfo> mediaInfo(String uri, {required bool video}) async {
    final r = await _call<Map<Object?, Object?>>('mediaInfo', {'uri': uri, 'video': video});
    if (r == null) return const NativeMediaInfo();
    return NativeMediaInfo(
      durationMs: (r['durationMs'] as num?)?.toInt(),
      width: (r['width'] as num?)?.toInt() ?? 0,
      height: (r['height'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<int?> freeSpace(String path) async =>
      (await _call<num>('freeSpace', {'path': path}))?.toInt();

  @override
  Future<bool> takeShare() async => await _call<bool>('takeShare') ?? false;

  @override
  Future<void> setBackgroundScan(bool enabled) async =>
      _call<bool>('setBackgroundScan', {'enabled': enabled});
}
