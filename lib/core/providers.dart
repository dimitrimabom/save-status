import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db/app_database.dart';
import 'models/models.dart';
import 'services/library_service.dart';
import 'services/platform_bridge.dart';

/// App-private storage root (set at startup, overridden in tests).
final rootDirProvider = Provider<Directory>(
  (ref) => throw UnimplementedError('rootDirProvider must be overridden'),
);

final platformBridgeProvider = Provider<PlatformBridge>((ref) => MethodChannelBridge());

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final libraryServiceProvider = Provider<LibraryService>((ref) => LibraryService(
      db: ref.watch(appDatabaseProvider),
      bridge: ref.watch(platformBridgeProvider),
      root: ref.watch(rootDirProvider),
    ));

/// Saved media, newest saved first.
final libraryProvider = StreamProvider<List<SavedItem>>(
  (ref) => ref.watch(appDatabaseProvider).watchAll(),
);

/// "Shared to Save Status": files received through the share sheet, waiting to be kept.
class InboxController extends AsyncNotifier<List<InboxItem>> {
  @override
  Future<List<InboxItem>> build() async {
    final sub = ref.read(platformBridgeProvider).inboxChanged.listen((_) => refresh());
    ref.onDispose(sub.cancel);
    return ref.read(libraryServiceProvider).inbox();
  }

  Future<void> refresh() async {
    state = AsyncData(await ref.read(libraryServiceProvider).inbox());
  }
}

final inboxProvider = AsyncNotifierProvider<InboxController, List<InboxItem>>(InboxController.new);
