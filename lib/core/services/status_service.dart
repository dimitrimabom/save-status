import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../providers.dart';
import 'hidden_statuses.dart';
import 'notification_service.dart';
import 'platform_bridge.dart';
import 'settings.dart';

class StatusesState {
  const StatusesState({
    required this.sources,
    this.all = const [],
    this.scanning = false,
    this.scannedOnce = false,
    this.updatedAt,
  });

  final Map<StatusSource, SourceConnection> sources;

  /// Every detected status, newest first (raw, without the downloaded badge).
  final List<DetectedStatus> all;
  final bool scanning;
  final bool scannedOnce;
  final DateTime? updatedAt;

  SourceConnection of(StatusSource s) => sources[s]!;

  bool get anyConnected => sources.values.any((c) => c.isConnected);

  StatusesState copyWith({
    Map<StatusSource, SourceConnection>? sources,
    List<DetectedStatus>? all,
    bool? scanning,
    bool? scannedOnce,
    DateTime? updatedAt,
  }) =>
      StatusesState(
        sources: sources ?? this.sources,
        all: all ?? this.all,
        scanning: scanning ?? this.scanning,
        scannedOnce: scannedOnce ?? this.scannedOnce,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

enum ConnectOutcome { connected, cancelled, wrongFolder }

String statusKey(String name, int size) => '$name:$size';

/// Android only. Detects the two sources, validates folder access and scans `.Statuses`.
class StatusSourcesController extends Notifier<StatusesState> {
  PlatformBridge get _bridge => ref.read(platformBridgeProvider);

  @override
  StatusesState build() => StatusesState(
        sources: {for (final s in StatusSource.values) s: SourceConnection(source: s)},
      );

  String _treeKey(StatusSource s) => 'tree.${s.name}';
  String _scanKey(StatusSource s) => 'scan.${s.name}';

  bool _busy = false;

  /// Re-reads every source and rebuilds the status list.
  ///
  /// [silent] is the live-update mode: no spinner/skeleton, no notification, and the state only
  /// changes when something actually changed, so lists do not rebuild every few seconds.
  Future<void> refresh({bool silent = false}) async {
    if (!_bridge.supportsStatusSources) {
      if (!state.scannedOnce) state = state.copyWith(scannedOnce: true);
      return;
    }
    if (_busy) return;
    _busy = true;
    try {
      await _refresh(silent);
    } finally {
      _busy = false;
    }
  }

  Future<void> _refresh(bool silent) async {
    if (!silent) state = state.copyWith(scanning: true);
    final prefs = ref.read(sharedPrefsProvider);
    final persisted = (await _bridge.persistedTrees()).toSet();
    final sources = <StatusSource, SourceConnection>{};
    final all = <DetectedStatus>[];

    for (final s in StatusSource.values) {
      final tree = prefs.getString(_treeKey(s));
      final scanMs = prefs.getInt(_scanKey(s));
      final lastScan = scanMs == null ? null : DateTime.fromMillisecondsSinceEpoch(scanMs);
      final installed = await _bridge.isInstalled(s.package);
      if (!installed) {
        // Uninstalled (or never installed): the source disappears from the app. A saved folder
        // grant is kept, so reinstalling WhatsApp brings it straight back.
        sources[s] = SourceConnection(
            source: s,
            state: SourceState.notInstalled,
            treeUri: tree,
            lastScanAt: lastScan,
            installed: false);
        continue;
      }
      if (tree == null) {
        sources[s] = SourceConnection(
            source: s, state: SourceState.notConnected, lastScanAt: lastScan);
        continue;
      }
      if (!persisted.contains(tree)) {
        sources[s] = SourceConnection(
            source: s, state: SourceState.revoked, treeUri: tree, lastScanAt: lastScan);
        continue;
      }
      List<NativeEntry>? entries;
      try {
        entries = await _bridge.listChildren(tree);
      } catch (_) {
        entries = null;
      }
      if (entries == null) {
        sources[s] = SourceConnection(
            source: s, state: SourceState.folderMissing, treeUri: tree, lastScanAt: lastScan);
        continue;
      }
      final now = DateTime.now();
      await prefs.setInt(_scanKey(s), now.millisecondsSinceEpoch);
      sources[s] = SourceConnection(
        source: s,
        state: SourceState.connected,
        treeUri: tree,
        lastScanAt: now,
        count: entries.length,
      );
      for (final e in entries) {
        all.add(DetectedStatus(
          documentUri: e.uri,
          source: s,
          kind: e.isVideo ? MediaKind.video : MediaKind.photo,
          name: e.name,
          sizeBytes: e.size,
          modifiedAt: e.modified,
        ));
      }
    }
    all.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    if (silent && state.scannedOnce && _sameResult(sources, all)) return;
    final previous = state.all.map((s) => s.documentUri).toSet();
    final hadScan = state.scannedOnce && state.sources.values.any((c) => c.isConnected);
    state = StatusesState(
      sources: sources,
      all: all,
      scannedOnce: true,
      updatedAt: DateTime.now(),
    );
    if (hadScan && !silent) {
      final hidden = ref.read(hiddenStatusesProvider);
      final added = all
          .where((s) =>
              !previous.contains(s.documentUri) && !hidden.containsKey(statusKey(s.name, s.sizeBytes)))
          .length;
      ref.read(notificationServiceProvider).newStatuses(added);
    }
  }

  bool _sameResult(Map<StatusSource, SourceConnection> sources, List<DetectedStatus> all) {
    for (final e in sources.entries) {
      final old = state.sources[e.key];
      if (old == null ||
          old.state != e.value.state ||
          old.treeUri != e.value.treeUri ||
          old.installed != e.value.installed) {
        return false;
      }
    }
    if (all.length != state.all.length) return false;
    for (var i = 0; i < all.length; i++) {
      if (all[i].documentUri != state.all[i].documentUri ||
          all[i].modifiedAt != state.all[i].modifiedAt) {
        return false;
      }
    }
    return true;
  }

  /// Opens the system picker on the `.Statuses` folder, validates the pick and stores it.
  Future<ConnectOutcome> connect(StatusSource s) async {
    final uri = await _bridge.pickTree(s.initialPath);
    if (uri == null) return ConnectOutcome.cancelled;
    final decoded = Uri.decodeFull(uri);
    var valid = decoded.endsWith('.Statuses');
    if (!valid) {
      final children = await _bridge.listChildren(uri);
      valid = children != null && children.isNotEmpty;
    }
    if (!valid) {
      await _bridge.releaseTree(uri);
      return ConnectOutcome.wrongFolder;
    }
    final old = ref.read(sharedPrefsProvider).getString(_treeKey(s));
    if (old != null && old != uri) await _bridge.releaseTree(old);
    await ref.read(sharedPrefsProvider).setString(_treeKey(s), uri);
    await refresh();
    return ConnectOutcome.connected;
  }

  Future<void> disconnect(StatusSource s) async {
    final prefs = ref.read(sharedPrefsProvider);
    final tree = prefs.getString(_treeKey(s));
    if (tree != null) await _bridge.releaseTree(tree);
    await prefs.remove(_treeKey(s));
    await prefs.remove(_scanKey(s));
    await refresh();
  }
}

final statusSourcesProvider =
    NotifierProvider<StatusSourcesController, StatusesState>(StatusSourcesController.new);

/// The sources worth showing: only the WhatsApp apps actually installed (both, one, or none).
/// Before the first check every source counts as available so the UI does not flicker.
final availableSourcesProvider = Provider<List<StatusSource>>((ref) {
  final st = ref.watch(statusSourcesProvider);
  if (!st.scannedOnce) return StatusSource.values;
  return [
    for (final s in StatusSource.values)
      if (st.of(s).installed) s,
  ];
});

/// Every detected status (hidden ones included) with the "downloaded" badge resolved.
final _resolvedStatusesProvider = Provider<List<DetectedStatus>>((ref) {
  final all = ref.watch(statusSourcesProvider.select((s) => s.all));
  final lib = ref.watch(libraryProvider).value ?? const <SavedItem>[];
  final keys = <String, String>{
    for (final i in lib)
      if (i.sourceKey != null) i.sourceKey!: i.id,
  };
  if (keys.isEmpty) return all;
  return [
    for (final s in all)
      keys.containsKey(statusKey(s.name, s.sizeBytes))
          ? s.copyWith(savedId: keys[statusKey(s.name, s.sizeBytes)])
          : s,
  ];
});

/// Statuses shown in lists: everything the user has not hidden.
final statusListProvider = Provider<List<DetectedStatus>>((ref) {
  final all = ref.watch(_resolvedStatusesProvider);
  final hidden = ref.watch(hiddenStatusesProvider);
  if (hidden.isEmpty) return all;
  return [
    for (final s in all)
      if (!hidden.containsKey(statusKey(s.name, s.sizeBytes))) s,
  ];
});

/// Hidden statuses that are still on the phone (the ones the "Hidden" screen can restore).
final hiddenStatusListProvider = Provider<List<DetectedStatus>>((ref) {
  final all = ref.watch(_resolvedStatusesProvider);
  final hidden = ref.watch(hiddenStatusesProvider);
  if (hidden.isEmpty) return const [];
  return [
    for (final s in all)
      if (hidden.containsKey(statusKey(s.name, s.sizeBytes))) s,
  ];
});

/// Visible statuses of one source: what the cards show, so counts always match the list.
final visibleCountProvider = Provider.family<int, StatusSource>(
    (ref, source) => ref.watch(statusListProvider).where((s) => s.source == source).length);

/// New (not hidden) statuses since the user's previous visit.
final newStatusCountProvider = Provider<int>((ref) {
  final last = ref.watch(settingsProvider.select((s) => s.lastVisit));
  final all = ref.watch(statusListProvider);
  if (last == null) return all.length;
  return all.where((s) => s.modifiedAt.isAfter(last)).length;
});

// ---- Thumbnails and durations (lazy, cached on disk) ---------------------------------------------

class StatusMeta {
  const StatusMeta({this.thumbnailPath, this.durationMs});
  final String? thumbnailPath;
  final int? durationMs;
}

typedef StatusMetaKey = ({String uri, bool video, int modified});

final statusMetaProvider = FutureProvider.family<StatusMeta, StatusMetaKey>((ref, key) async {
  final bridge = ref.read(platformBridgeProvider);
  final lib = ref.read(libraryServiceProvider);
  final hash = (key.uri.hashCode ^ key.modified).toRadixString(16);
  final dest = '${lib.statusThumbsDir.path}/$hash.jpg';
  final ok = await bridge.thumbnail(key.uri, video: key.video, dest: dest);
  int? duration;
  if (key.video) duration = (await bridge.mediaInfo(key.uri, video: true)).durationMs;
  return StatusMeta(thumbnailPath: ok ? dest : null, durationMs: duration);
});
