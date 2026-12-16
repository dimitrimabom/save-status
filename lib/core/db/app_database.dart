import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../models/models.dart';

part 'app_database.g.dart';

/// Saved media library (spec 02 §2 `SavedMedia`). Local SQLite, never synced.
@DataClassName('SavedRow')
class SavedMedia extends Table {
  TextColumn get id => text()();
  IntColumn get kind => intEnum<MediaKind>()();
  IntColumn get origin => intEnum<MediaOrigin>()();
  TextColumn get fileName => text()();
  TextColumn get localPath => text()();
  TextColumn get sha1 => text()();
  IntColumn get sizeBytes => integer()();
  IntColumn get width => integer().withDefault(const Constant(0))();
  IntColumn get height => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().nullable()();
  DateTimeColumn get sourceDate => dateTime().nullable()();
  DateTimeColumn get savedAt => dateTime()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get exportedAt => dateTime().nullable()();
  TextColumn get thumbnailPath => text().nullable()();
  TextColumn get sourceKey => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [SavedMedia])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'save_status'));

  @override
  int get schemaVersion => 1;

  Stream<List<SavedItem>> watchAll() {
    final q = select(savedMedia)
      ..orderBy([(t) => OrderingTerm.desc(t.savedAt)]);
    return q.watch().map((rows) => rows.map(_toItem).toList());
  }

  Future<List<SavedItem>> all() async {
    final q = select(savedMedia)
      ..orderBy([(t) => OrderingTerm.desc(t.savedAt)]);
    return (await q.get()).map(_toItem).toList();
  }

  Future<SavedItem?> bySha1(String sha1) async {
    final r = await (select(savedMedia)..where((t) => t.sha1.equals(sha1)))
        .getSingleOrNull();
    return r == null ? null : _toItem(r);
  }

  Future<Set<String>> allHashes() async {
    final rows = await (selectOnly(savedMedia)..addColumns([savedMedia.sha1])).get();
    return rows.map((r) => r.read(savedMedia.sha1)!).toSet();
  }

  Future<void> insertItem(SavedItem i) => into(savedMedia).insert(SavedMediaCompanion.insert(
        id: i.id,
        kind: i.kind,
        origin: i.origin,
        fileName: i.fileName,
        localPath: i.localPath,
        sha1: i.sha1,
        sizeBytes: i.sizeBytes,
        width: Value(i.width),
        height: Value(i.height),
        durationMs: Value(i.durationMs),
        sourceDate: Value(i.sourceDate),
        savedAt: i.savedAt,
        isFavorite: Value(i.isFavorite),
        exportedAt: Value(i.exportedAt),
        thumbnailPath: Value(i.thumbnailPath),
        sourceKey: Value(i.sourceKey),
      ));


  Future<void> markExported(String id) => (update(savedMedia)
        ..where((t) => t.id.equals(id)))
      .write(SavedMediaCompanion(exportedAt: Value(DateTime.now())));

  Future<void> deleteById(String id) =>
      (delete(savedMedia)..where((t) => t.id.equals(id))).go();

  SavedItem _toItem(SavedRow r) => SavedItem(
        id: r.id,
        kind: r.kind,
        origin: r.origin,
        fileName: r.fileName,
        localPath: r.localPath,
        sha1: r.sha1,
        sizeBytes: r.sizeBytes,
        width: r.width,
        height: r.height,
        durationMs: r.durationMs,
        sourceDate: r.sourceDate,
        savedAt: r.savedAt,
        isFavorite: r.isFavorite,
        exportedAt: r.exportedAt,
        thumbnailPath: r.thumbnailPath,
        sourceKey: r.sourceKey,
      );
}
