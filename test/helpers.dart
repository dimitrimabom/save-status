import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:save_status/core/db/app_database.dart';
import 'package:save_status/core/models/models.dart';
import 'package:save_status/core/providers.dart';
import 'package:save_status/core/services/platform_bridge.dart';
import 'package:save_status/core/services/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory native layer: no channel, fully scriptable.
class FakeBridge implements PlatformBridge {
  FakeBridge({
    this.installed = const {'com.whatsapp', 'com.whatsapp.w4b'},
    this.persisted = const [],
    this.entries = const {},
    this.free,
  });

  Set<String> installed;
  List<String> persisted;

  /// treeUri → children (`null` value = folder gone).
  Map<String, List<NativeEntry>?> entries;
  int? free;
  String? nextPick;

  @override
  bool get supportsStatusSources => true;
  @override
  Future<bool> isInstalled(String package) async => installed.contains(package);
  @override
  Future<bool> launchApp(String package) async => installed.contains(package);
  @override
  Future<String?> pickTree(String initialPath) async => nextPick;
  @override
  Future<List<String>> persistedTrees() async => persisted;
  @override
  Future<void> releaseTree(String uri) async => persisted = persisted.where((u) => u != uri).toList();
  @override
  Future<List<NativeEntry>?> listChildren(String treeUri) async => entries[treeUri];
  @override
  Future<CopyResult> copyTo(String uri, String dest) async => throw UnimplementedError();
  @override
  Future<Uint8List?> readBytes(String uri) async => null;
  @override
  Future<bool> thumbnail(String uri, {required bool video, required String dest, int size = 360}) async => false;
  @override
  Future<NativeMediaInfo> mediaInfo(String uri, {required bool video}) async => const NativeMediaInfo();
  @override
  Future<int?> freeSpace(String path) async => free;
  @override
  Stream<void> get inboxChanged => shares.stream;

  final shares = StreamController<void>.broadcast();
  bool pendingShare = false;
  bool? backgroundScan;

  @override
  Future<bool> takeShare() async {
    final v = pendingShare;
    pendingShare = false;
    return v;
  }

  @override
  Future<void> setBackgroundScan(bool enabled) async => backgroundScan = enabled;
}

class TestEnv {
  TestEnv._(this.prefs, this.root, this.db, this.bridge, this.library);
  final SharedPreferences prefs;
  final Directory root;
  final AppDatabase db;
  final FakeBridge bridge;

  /// Fixed library for UI tests: drift's query streams need a real event loop, which
  /// `testWidgets` (fake async) does not give. The pipeline is covered by unit tests.
  final List<SavedItem> library;

  static Future<TestEnv> create({
    Map<String, Object> prefs = const {},
    FakeBridge? bridge,
    List<SavedItem> library = const [],
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final p = await SharedPreferences.getInstance();
    final root = await Directory.systemTemp.createTemp('save_status_test_');
    return TestEnv._(p, root, AppDatabase(NativeDatabase.memory()), bridge ?? FakeBridge(), library);
  }

  List<Override> get overrides => [
        sharedPrefsProvider.overrideWithValue(prefs),
        rootDirProvider.overrideWithValue(root),
        appDatabaseProvider.overrideWithValue(db),
        platformBridgeProvider.overrideWithValue(bridge),
        libraryProvider.overrideWith((ref) => Stream.value(library)),
      ];

  Future<void> dispose() async {
    await db.close();
    try {
      await root.delete(recursive: true);
    } catch (_) {}
  }
}

SavedItem fakeSaved(String id,
        {MediaKind kind = MediaKind.photo, bool favorite = false, int size = 1000, String? sha}) =>
    SavedItem(
      id: id,
      kind: kind,
      origin: MediaOrigin.whatsapp,
      fileName: 'SaveStatus_$id.jpg',
      localPath: '/nowhere/$id.jpg',
      sha1: sha ?? 'sha_$id',
      sizeBytes: size,
      savedAt: DateTime(2026, 12, 9, 10, int.parse(id.replaceAll(RegExp(r'\D'), '0').padLeft(1, '0')) % 60),
      isFavorite: favorite,
    );
