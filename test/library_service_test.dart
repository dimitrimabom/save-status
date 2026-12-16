import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:save_status/core/models/models.dart';
import 'package:save_status/core/services/library_service.dart';

import 'helpers.dart';

void main() {
  late TestEnv env;
  late LibraryService svc;

  setUp(() async {
    env = await TestEnv.create();
    svc = LibraryService(db: env.db, bridge: env.bridge, root: env.root);
  });
  tearDown(() => env.dispose());

  Future<SaveCandidate> file(String name, String content,
      {MediaKind kind = MediaKind.photo, MediaOrigin origin = MediaOrigin.files}) async {
    final f = File('${env.root.path}/src_$name')..writeAsStringSync(content);
    return svc.candidateFromFile(f.path, origin);
  }

  Future<DuplicateChoice> skip(SavedItem a, MediaKind k) async => DuplicateChoice.skip;
  Future<DuplicateChoice> keep(SavedItem a, MediaKind k) async => DuplicateChoice.keepBoth;

  test('saves a file: copy, SHA-1, naming and DB row', () async {
    final r = await svc.save([await file('a.jpg', 'hello')], onDuplicate: skip);
    expect(r.saved, hasLength(1));
    final item = r.saved.single;
    expect(item.fileName, matches(RegExp(r'^SaveStatus_\d{8}_\d{6}\.jpg$')));
    expect(File(item.localPath).readAsStringSync(), 'hello');
    // SHA-1("hello")
    expect(item.sha1, 'aaf4c61ddcc5e8a2dabede0f3b482cd9aea9434d');
    expect(item.sizeBytes, 5);
    expect((await env.db.all()), hasLength(1));
  });

  test('duplicate: Skip keeps one copy, Keep both saves another', () async {
    await svc.save([await file('a.jpg', 'same')], onDuplicate: skip);
    final skipped = await svc.save([await file('b.jpg', 'same')], onDuplicate: skip);
    expect(skipped.saved, isEmpty);
    expect(skipped.skippedDuplicates, 1);
    expect(await env.db.all(), hasLength(1));

    final both = await svc.save([await file('c.jpg', 'same')], onDuplicate: keep);
    expect(both.saved, hasLength(1));
    expect(await env.db.all(), hasLength(2));
    // Collisions get _2, _3 (two saves within the same second).
    final names = (await env.db.all()).map((i) => i.fileName).toSet();
    expect(names, hasLength(2));
  });

  test('saving writes the file to the phone gallery', () async {
    final written = <String>[];
    final s = LibraryService(
        db: env.db,
        bridge: env.bridge,
        root: env.root,
        addToGallery: (i) async {
          written.add(i.fileName);
          return true;
        });
    final r = await s.save([await file('a.jpg', 'hello')], onDuplicate: skip);
    expect(written, [r.saved.single.fileName]);
    expect(r.galleryFailed, 0);
  });

  test('gallery refused: the app copy is kept and the failure is reported', () async {
    final s = LibraryService(
        db: env.db, bridge: env.bridge, root: env.root, addToGallery: (i) async => false);
    final r = await s.save([await file('a.jpg', 'hello')], onDuplicate: skip);
    expect(r.saved, hasLength(1));
    expect(r.galleryFailed, 1);
    expect(r.failed, 0);
  });

  test('storage full: nothing is written and the needed size is reported', () async {
    env.bridge.free = 1024; // far below content + 20 MB margin
    final r = await svc.save([await file('a.jpg', 'x' * 100)], onDuplicate: skip);
    expect(r.noSpace, isTrue);
    expect(r.neededBytes, greaterThan(20 * 1024 * 1024));
    expect(await env.db.all(), isEmpty);
  });

  test('failed copy is counted and leaves no row behind', () async {
    final missing = svc.candidateFromFile('${env.root.path}/does_not_exist.jpg', MediaOrigin.files);
    final r = await svc.save([missing], onDuplicate: skip);
    expect(r.failed, 1);
    expect(r.saved, isEmpty);
    expect(await env.db.all(), isEmpty);
  });

  test('delete removes file and row', () async {
    final r = await svc.save([await file('a.jpg', 'fav')], onDuplicate: skip);
    final item = r.saved.single;
    await svc.delete(item);
    expect(await env.db.all(), isEmpty);
    expect(File(item.localPath).existsSync(), isFalse);
  });

  test('inbox items are removed after saving', () async {
    await svc.inboxDir.create(recursive: true);
    final f = File('${svc.inboxDir.path}/shared.jpg')..writeAsStringSync('shared');
    final c = svc.candidateFromFile(f.path, MediaOrigin.shareSheet, deleteAfter: true);
    expect(await svc.inbox(), hasLength(1));
    await svc.save([c], onDuplicate: skip);
    expect(await svc.inbox(), isEmpty);
    expect(await env.db.all(), hasLength(1));
  });

  test('kind is read from the extension', () {
    expect(LibraryService.kindOfName('a.JPG'), MediaKind.photo);
    expect(LibraryService.kindOfName('a.webp'), MediaKind.photo);
    expect(LibraryService.kindOfName('a.mp4'), MediaKind.video);
    expect(LibraryService.kindOfName('a.3gp'), MediaKind.video);
  });

  test('relative time and formatting', () {
    final now = DateTime(2026, 12, 9, 12);
    expect(relativeTime(now.subtract(const Duration(seconds: 20)), now: now), 'just now');
    expect(relativeTime(now.subtract(const Duration(minutes: 5)), now: now), '5 min ago');
    expect(relativeTime(now.subtract(const Duration(hours: 2)), now: now), '2 h ago');
    expect(relativeTime(DateTime(2026, 12, 8, 20), now: now), 'Yesterday');
    expect(formatBytes(412 * 1024 * 1024), '412 MB');
    expect(formatDuration(24000), '0:24');
  });
}
