import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:save_status/core/providers.dart';
import 'package:save_status/core/models/models.dart';
import 'package:save_status/core/services/hidden_statuses.dart';
import 'package:save_status/core/services/platform_bridge.dart';
import 'package:save_status/core/services/status_service.dart';

import 'helpers.dart';

NativeEntry entry(String name, {bool video = false, int size = 100}) => NativeEntry(
      uri: 'content://tree/doc/$name',
      name: name,
      mime: video ? 'video/mp4' : 'image/jpeg',
      size: size,
      modified: DateTime(2026, 12, 9, 10),
    );

void main() {
  Future<(ProviderContainer, TestEnv)> setup({
    required FakeBridge bridge,
    Map<String, Object> prefs = const {},
    List<SavedItem> library = const [],
  }) async {
    final env = await TestEnv.create(prefs: prefs, bridge: bridge, library: library);
    final c = ProviderContainer(overrides: env.overrides);
    addTearDown(() async {
      c.dispose();
      await env.dispose();
    });
    return (c, env);
  }

  test('source states: not installed, not connected, connected, revoked, folder missing', () async {
    const tree = 'content://tree/wa';
    const tree2 = 'content://tree/biz';
    final bridge = FakeBridge(
      installed: {'com.whatsapp'},
      persisted: [tree],
      entries: {tree: [entry('a.jpg'), entry('b.mp4', video: true)]},
    );
    final (c, _) = await setup(bridge: bridge, prefs: {'tree.whatsapp': tree});
    await c.read(statusSourcesProvider.notifier).refresh();
    var st = c.read(statusSourcesProvider);
    expect(st.of(StatusSource.whatsapp).state, SourceState.connected);
    expect(st.of(StatusSource.whatsapp).count, 2);
    expect(st.of(StatusSource.whatsappBusiness).state, SourceState.notInstalled); // state 4
    expect(st.all, hasLength(2));

    // Android removed the permission (state 13).
    bridge.persisted = [];
    await c.read(statusSourcesProvider.notifier).refresh();
    st = c.read(statusSourcesProvider);
    expect(st.of(StatusSource.whatsapp).state, SourceState.revoked);

    // Folder gone (state 12).
    bridge.persisted = [tree];
    bridge.entries = {tree: null};
    await c.read(statusSourcesProvider.notifier).refresh();
    expect(c.read(statusSourcesProvider).of(StatusSource.whatsapp).state, SourceState.folderMissing);

    // Never granted but installed (state 2).
    bridge.installed = {'com.whatsapp', 'com.whatsapp.w4b'};
    expect(tree2, isNotEmpty);
    expect(c.read(statusSourcesProvider).of(StatusSource.whatsappBusiness).state, SourceState.notInstalled);
    await c.read(statusSourcesProvider.notifier).refresh();
    expect(c.read(statusSourcesProvider).of(StatusSource.whatsappBusiness).state, SourceState.notConnected);
  });

  test('connect validates the picked folder', () async {
    final bridge = FakeBridge(entries: {
      'content://x/tree/primary%3AAndroid%2Fmedia%2Fcom.whatsapp%2FWhatsApp%2FMedia%2F.Statuses': [entry('a.jpg')],
      'content://x/tree/primary%3ADownload': [],
    });
    final (c, env) = await setup(bridge: bridge);
    final ctl = c.read(statusSourcesProvider.notifier);

    bridge.nextPick = 'content://x/tree/primary%3ADownload';
    expect(await ctl.connect(StatusSource.whatsapp), ConnectOutcome.wrongFolder);
    expect(env.prefs.getString('tree.whatsapp'), isNull);

    bridge.nextPick = null;
    expect(await ctl.connect(StatusSource.whatsapp), ConnectOutcome.cancelled);

    const good = 'content://x/tree/primary%3AAndroid%2Fmedia%2Fcom.whatsapp%2FWhatsApp%2FMedia%2F.Statuses';
    bridge.nextPick = good;
    bridge.persisted = [good];
    expect(await ctl.connect(StatusSource.whatsapp), ConnectOutcome.connected);
    expect(env.prefs.getString('tree.whatsapp'), good);
    expect(c.read(statusSourcesProvider).of(StatusSource.whatsapp).isConnected, isTrue);

    await ctl.disconnect(StatusSource.whatsapp);
    expect(env.prefs.getString('tree.whatsapp'), isNull);
  });

  test('downloaded badge follows the library', () async {
    const tree = 'content://tree/wa';
    final bridge = FakeBridge(
        persisted: [tree], entries: {tree: [entry('a.jpg', size: 10), entry('b.jpg', size: 20)]});
    final saved = fakeSaved('1');
    final withKey = SavedItem(
      id: saved.id, kind: saved.kind, origin: saved.origin, fileName: saved.fileName,
      localPath: saved.localPath, sha1: saved.sha1, sizeBytes: saved.sizeBytes,
      savedAt: saved.savedAt, sourceKey: statusKey('a.jpg', 10),
    );
    final (c, _) = await setup(bridge: bridge, prefs: {'tree.whatsapp': tree}, library: [withKey]);
    c.listen(libraryProvider, (_, _) {});
    await c.read(statusSourcesProvider.notifier).refresh();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(c.read(statusListProvider).where((s) => s.isDownloaded).map((s) => s.name), ['a.jpg']);
  });

  group('hidden statuses', () {
    const tree = 'content://tree/wa';
    FakeBridge bridge() => FakeBridge(
        persisted: [tree],
        entries: {tree: [entry('a.jpg', size: 10), entry('b.jpg', size: 20), entry('c.jpg', size: 30)]});
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    test('hiding removes a status from the list and the counts; undo brings it back', () async {
      final (c, env) = await setup(bridge: bridge(), prefs: {'tree.whatsapp': tree});
      await c.read(statusSourcesProvider.notifier).refresh();
      expect(c.read(statusListProvider), hasLength(3));

      final b = c.read(statusListProvider).firstWhere((s) => s.name == 'b.jpg');
      c.read(hiddenStatusesProvider.notifier).hide([b]);
      expect(c.read(statusListProvider).map((s) => s.name), ['a.jpg', 'c.jpg']);
      expect(c.read(visibleCountProvider(StatusSource.whatsapp)), 2);
      expect(c.read(hiddenStatusListProvider).map((s) => s.name), ['b.jpg']);
      expect(env.prefs.getString('hiddenStatuses'), contains('b.jpg:20'));

      c.read(hiddenStatusesProvider.notifier).unhide([statusKey('b.jpg', 20)]);
      expect(c.read(statusListProvider), hasLength(3));
      expect(c.read(hiddenStatusListProvider), isEmpty);
    });

    test('the choice survives a restart and a rescan', () async {
      final (c, env) = await setup(
          bridge: bridge(),
          prefs: {'tree.whatsapp': tree, 'hiddenStatuses': '{"a.jpg:10":$nowMs}'});
      await c.read(statusSourcesProvider.notifier).refresh();
      await c.read(statusSourcesProvider.notifier).refresh();
      expect(c.read(statusListProvider).map((s) => s.name), ['b.jpg', 'c.jpg']);
      expect(env.prefs.getString('hiddenStatuses'), isNotNull);
    });

    test('entries for long-expired statuses are pruned, corrupt data is ignored', () async {
      final old = DateTime.now().subtract(const Duration(days: 45)).millisecondsSinceEpoch;
      final (c, env) = await setup(
          bridge: bridge(), prefs: {'hiddenStatuses': '{"gone.jpg:1":$old,"x.jpg:2":$nowMs}'});
      expect(c.read(hiddenStatusesProvider).keys, ['x.jpg:2']);
      expect(env.prefs.getString('hiddenStatuses'), isNot(contains('gone.jpg')));

      final (c2, _) = await setup(bridge: bridge(), prefs: {'hiddenStatuses': 'not json'});
      expect(c2.read(hiddenStatusesProvider), isEmpty);
    });

    test('hidden statuses do not count as new', () async {
      final (c, _) = await setup(bridge: bridge(), prefs: {'tree.whatsapp': tree});
      await c.read(statusSourcesProvider.notifier).refresh();
      expect(c.read(newStatusCountProvider), 3);
      c.read(hiddenStatusesProvider.notifier).hide(c.read(statusListProvider).take(2));
      expect(c.read(newStatusCountProvider), 1);
    });
  });

  group('live updates', () {
    const tree = 'content://tree/wa';

    test('a new status shows up on a silent refresh, without a scanning flash', () async {
      final bridge = FakeBridge(persisted: [tree], entries: {tree: [entry('a.jpg', size: 10)]});
      final (c, _) = await setup(bridge: bridge, prefs: {'tree.whatsapp': tree});
      final ctl = c.read(statusSourcesProvider.notifier);
      await ctl.refresh();
      expect(c.read(statusListProvider), hasLength(1));

      final seenScanning = <bool>[];
      c.listen(statusSourcesProvider, (_, next) => seenScanning.add(next.scanning));
      bridge.entries[tree] = [entry('a.jpg', size: 10), entry('b.jpg', size: 20)];
      await ctl.refresh(silent: true);
      expect(c.read(statusListProvider).map((s) => s.name), containsAll(['a.jpg', 'b.jpg']));
      expect(seenScanning, everyElement(isFalse));
    });

    test('nothing changed → the state is left alone (no rebuild every few seconds)', () async {
      final bridge = FakeBridge(persisted: [tree], entries: {tree: [entry('a.jpg', size: 10)]});
      final (c, _) = await setup(bridge: bridge, prefs: {'tree.whatsapp': tree});
      final ctl = c.read(statusSourcesProvider.notifier);
      await ctl.refresh();
      var changes = 0;
      c.listen(statusSourcesProvider, (_, _) => changes++);
      await ctl.refresh(silent: true);
      await ctl.refresh(silent: true);
      expect(changes, 0);
    });

    test('an expired status disappears on the next silent refresh', () async {
      final bridge = FakeBridge(
          persisted: [tree], entries: {tree: [entry('a.jpg', size: 10), entry('b.jpg', size: 20)]});
      final (c, _) = await setup(bridge: bridge, prefs: {'tree.whatsapp': tree});
      final ctl = c.read(statusSourcesProvider.notifier);
      await ctl.refresh();
      bridge.entries[tree] = [entry('b.jpg', size: 20)];
      await ctl.refresh(silent: true);
      expect(c.read(statusListProvider).map((s) => s.name), ['b.jpg']);
    });
  });
}
