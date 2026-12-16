// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SavedMediaTable extends SavedMedia
    with TableInfo<$SavedMediaTable, SavedRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedMediaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MediaKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<MediaKind>($SavedMediaTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<MediaOrigin, int> origin =
      GeneratedColumn<int>(
        'origin',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<MediaOrigin>($SavedMediaTable.$converterorigin);
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha1Meta = const VerificationMeta('sha1');
  @override
  late final GeneratedColumn<String> sha1 = GeneratedColumn<String>(
    'sha1',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceDateMeta = const VerificationMeta(
    'sourceDate',
  );
  @override
  late final GeneratedColumn<DateTime> sourceDate = GeneratedColumn<DateTime>(
    'source_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _exportedAtMeta = const VerificationMeta(
    'exportedAt',
  );
  @override
  late final GeneratedColumn<DateTime> exportedAt = GeneratedColumn<DateTime>(
    'exported_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceKeyMeta = const VerificationMeta(
    'sourceKey',
  );
  @override
  late final GeneratedColumn<String> sourceKey = GeneratedColumn<String>(
    'source_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    origin,
    fileName,
    localPath,
    sha1,
    sizeBytes,
    width,
    height,
    durationMs,
    sourceDate,
    savedAt,
    isFavorite,
    exportedAt,
    thumbnailPath,
    sourceKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_media';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('sha1')) {
      context.handle(
        _sha1Meta,
        sha1.isAcceptableOrUnknown(data['sha1']!, _sha1Meta),
      );
    } else if (isInserting) {
      context.missing(_sha1Meta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('source_date')) {
      context.handle(
        _sourceDateMeta,
        sourceDate.isAcceptableOrUnknown(data['source_date']!, _sourceDateMeta),
      );
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('exported_at')) {
      context.handle(
        _exportedAtMeta,
        exportedAt.isAcceptableOrUnknown(data['exported_at']!, _exportedAtMeta),
      );
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('source_key')) {
      context.handle(
        _sourceKeyMeta,
        sourceKey.isAcceptableOrUnknown(data['source_key']!, _sourceKeyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: $SavedMediaTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      origin: $SavedMediaTable.$converterorigin.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}origin'],
        )!,
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      sha1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha1'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      sourceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}source_date'],
      ),
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      exportedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}exported_at'],
      ),
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
      sourceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_key'],
      ),
    );
  }

  @override
  $SavedMediaTable createAlias(String alias) {
    return $SavedMediaTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MediaKind, int, int> $converterkind =
      const EnumIndexConverter<MediaKind>(MediaKind.values);
  static JsonTypeConverter2<MediaOrigin, int, int> $converterorigin =
      const EnumIndexConverter<MediaOrigin>(MediaOrigin.values);
}

class SavedRow extends DataClass implements Insertable<SavedRow> {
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
  final String? sourceKey;
  const SavedRow({
    required this.id,
    required this.kind,
    required this.origin,
    required this.fileName,
    required this.localPath,
    required this.sha1,
    required this.sizeBytes,
    required this.width,
    required this.height,
    this.durationMs,
    this.sourceDate,
    required this.savedAt,
    required this.isFavorite,
    this.exportedAt,
    this.thumbnailPath,
    this.sourceKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['kind'] = Variable<int>($SavedMediaTable.$converterkind.toSql(kind));
    }
    {
      map['origin'] = Variable<int>(
        $SavedMediaTable.$converterorigin.toSql(origin),
      );
    }
    map['file_name'] = Variable<String>(fileName);
    map['local_path'] = Variable<String>(localPath);
    map['sha1'] = Variable<String>(sha1);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || sourceDate != null) {
      map['source_date'] = Variable<DateTime>(sourceDate);
    }
    map['saved_at'] = Variable<DateTime>(savedAt);
    map['is_favorite'] = Variable<bool>(isFavorite);
    if (!nullToAbsent || exportedAt != null) {
      map['exported_at'] = Variable<DateTime>(exportedAt);
    }
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    if (!nullToAbsent || sourceKey != null) {
      map['source_key'] = Variable<String>(sourceKey);
    }
    return map;
  }

  SavedMediaCompanion toCompanion(bool nullToAbsent) {
    return SavedMediaCompanion(
      id: Value(id),
      kind: Value(kind),
      origin: Value(origin),
      fileName: Value(fileName),
      localPath: Value(localPath),
      sha1: Value(sha1),
      sizeBytes: Value(sizeBytes),
      width: Value(width),
      height: Value(height),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      sourceDate: sourceDate == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceDate),
      savedAt: Value(savedAt),
      isFavorite: Value(isFavorite),
      exportedAt: exportedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(exportedAt),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      sourceKey: sourceKey == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceKey),
    );
  }

  factory SavedRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedRow(
      id: serializer.fromJson<String>(json['id']),
      kind: $SavedMediaTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      origin: $SavedMediaTable.$converterorigin.fromJson(
        serializer.fromJson<int>(json['origin']),
      ),
      fileName: serializer.fromJson<String>(json['fileName']),
      localPath: serializer.fromJson<String>(json['localPath']),
      sha1: serializer.fromJson<String>(json['sha1']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      sourceDate: serializer.fromJson<DateTime?>(json['sourceDate']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      exportedAt: serializer.fromJson<DateTime?>(json['exportedAt']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      sourceKey: serializer.fromJson<String?>(json['sourceKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<int>(
        $SavedMediaTable.$converterkind.toJson(kind),
      ),
      'origin': serializer.toJson<int>(
        $SavedMediaTable.$converterorigin.toJson(origin),
      ),
      'fileName': serializer.toJson<String>(fileName),
      'localPath': serializer.toJson<String>(localPath),
      'sha1': serializer.toJson<String>(sha1),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'durationMs': serializer.toJson<int?>(durationMs),
      'sourceDate': serializer.toJson<DateTime?>(sourceDate),
      'savedAt': serializer.toJson<DateTime>(savedAt),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'exportedAt': serializer.toJson<DateTime?>(exportedAt),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'sourceKey': serializer.toJson<String?>(sourceKey),
    };
  }

  SavedRow copyWith({
    String? id,
    MediaKind? kind,
    MediaOrigin? origin,
    String? fileName,
    String? localPath,
    String? sha1,
    int? sizeBytes,
    int? width,
    int? height,
    Value<int?> durationMs = const Value.absent(),
    Value<DateTime?> sourceDate = const Value.absent(),
    DateTime? savedAt,
    bool? isFavorite,
    Value<DateTime?> exportedAt = const Value.absent(),
    Value<String?> thumbnailPath = const Value.absent(),
    Value<String?> sourceKey = const Value.absent(),
  }) => SavedRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    origin: origin ?? this.origin,
    fileName: fileName ?? this.fileName,
    localPath: localPath ?? this.localPath,
    sha1: sha1 ?? this.sha1,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    width: width ?? this.width,
    height: height ?? this.height,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    sourceDate: sourceDate.present ? sourceDate.value : this.sourceDate,
    savedAt: savedAt ?? this.savedAt,
    isFavorite: isFavorite ?? this.isFavorite,
    exportedAt: exportedAt.present ? exportedAt.value : this.exportedAt,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
    sourceKey: sourceKey.present ? sourceKey.value : this.sourceKey,
  );
  SavedRow copyWithCompanion(SavedMediaCompanion data) {
    return SavedRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      origin: data.origin.present ? data.origin.value : this.origin,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      sha1: data.sha1.present ? data.sha1.value : this.sha1,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      sourceDate: data.sourceDate.present
          ? data.sourceDate.value
          : this.sourceDate,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      exportedAt: data.exportedAt.present
          ? data.exportedAt.value
          : this.exportedAt,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      sourceKey: data.sourceKey.present ? data.sourceKey.value : this.sourceKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('origin: $origin, ')
          ..write('fileName: $fileName, ')
          ..write('localPath: $localPath, ')
          ..write('sha1: $sha1, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('durationMs: $durationMs, ')
          ..write('sourceDate: $sourceDate, ')
          ..write('savedAt: $savedAt, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('exportedAt: $exportedAt, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('sourceKey: $sourceKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    origin,
    fileName,
    localPath,
    sha1,
    sizeBytes,
    width,
    height,
    durationMs,
    sourceDate,
    savedAt,
    isFavorite,
    exportedAt,
    thumbnailPath,
    sourceKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.origin == this.origin &&
          other.fileName == this.fileName &&
          other.localPath == this.localPath &&
          other.sha1 == this.sha1 &&
          other.sizeBytes == this.sizeBytes &&
          other.width == this.width &&
          other.height == this.height &&
          other.durationMs == this.durationMs &&
          other.sourceDate == this.sourceDate &&
          other.savedAt == this.savedAt &&
          other.isFavorite == this.isFavorite &&
          other.exportedAt == this.exportedAt &&
          other.thumbnailPath == this.thumbnailPath &&
          other.sourceKey == this.sourceKey);
}

class SavedMediaCompanion extends UpdateCompanion<SavedRow> {
  final Value<String> id;
  final Value<MediaKind> kind;
  final Value<MediaOrigin> origin;
  final Value<String> fileName;
  final Value<String> localPath;
  final Value<String> sha1;
  final Value<int> sizeBytes;
  final Value<int> width;
  final Value<int> height;
  final Value<int?> durationMs;
  final Value<DateTime?> sourceDate;
  final Value<DateTime> savedAt;
  final Value<bool> isFavorite;
  final Value<DateTime?> exportedAt;
  final Value<String?> thumbnailPath;
  final Value<String?> sourceKey;
  final Value<int> rowid;
  const SavedMediaCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.origin = const Value.absent(),
    this.fileName = const Value.absent(),
    this.localPath = const Value.absent(),
    this.sha1 = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sourceDate = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.exportedAt = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.sourceKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedMediaCompanion.insert({
    required String id,
    required MediaKind kind,
    required MediaOrigin origin,
    required String fileName,
    required String localPath,
    required String sha1,
    required int sizeBytes,
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sourceDate = const Value.absent(),
    required DateTime savedAt,
    this.isFavorite = const Value.absent(),
    this.exportedAt = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.sourceKey = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       origin = Value(origin),
       fileName = Value(fileName),
       localPath = Value(localPath),
       sha1 = Value(sha1),
       sizeBytes = Value(sizeBytes),
       savedAt = Value(savedAt);
  static Insertable<SavedRow> custom({
    Expression<String>? id,
    Expression<int>? kind,
    Expression<int>? origin,
    Expression<String>? fileName,
    Expression<String>? localPath,
    Expression<String>? sha1,
    Expression<int>? sizeBytes,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? durationMs,
    Expression<DateTime>? sourceDate,
    Expression<DateTime>? savedAt,
    Expression<bool>? isFavorite,
    Expression<DateTime>? exportedAt,
    Expression<String>? thumbnailPath,
    Expression<String>? sourceKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (origin != null) 'origin': origin,
      if (fileName != null) 'file_name': fileName,
      if (localPath != null) 'local_path': localPath,
      if (sha1 != null) 'sha1': sha1,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (durationMs != null) 'duration_ms': durationMs,
      if (sourceDate != null) 'source_date': sourceDate,
      if (savedAt != null) 'saved_at': savedAt,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (exportedAt != null) 'exported_at': exportedAt,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (sourceKey != null) 'source_key': sourceKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedMediaCompanion copyWith({
    Value<String>? id,
    Value<MediaKind>? kind,
    Value<MediaOrigin>? origin,
    Value<String>? fileName,
    Value<String>? localPath,
    Value<String>? sha1,
    Value<int>? sizeBytes,
    Value<int>? width,
    Value<int>? height,
    Value<int?>? durationMs,
    Value<DateTime?>? sourceDate,
    Value<DateTime>? savedAt,
    Value<bool>? isFavorite,
    Value<DateTime?>? exportedAt,
    Value<String?>? thumbnailPath,
    Value<String?>? sourceKey,
    Value<int>? rowid,
  }) {
    return SavedMediaCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      origin: origin ?? this.origin,
      fileName: fileName ?? this.fileName,
      localPath: localPath ?? this.localPath,
      sha1: sha1 ?? this.sha1,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      width: width ?? this.width,
      height: height ?? this.height,
      durationMs: durationMs ?? this.durationMs,
      sourceDate: sourceDate ?? this.sourceDate,
      savedAt: savedAt ?? this.savedAt,
      isFavorite: isFavorite ?? this.isFavorite,
      exportedAt: exportedAt ?? this.exportedAt,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      sourceKey: sourceKey ?? this.sourceKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $SavedMediaTable.$converterkind.toSql(kind.value),
      );
    }
    if (origin.present) {
      map['origin'] = Variable<int>(
        $SavedMediaTable.$converterorigin.toSql(origin.value),
      );
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (sha1.present) {
      map['sha1'] = Variable<String>(sha1.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (sourceDate.present) {
      map['source_date'] = Variable<DateTime>(sourceDate.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (exportedAt.present) {
      map['exported_at'] = Variable<DateTime>(exportedAt.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (sourceKey.present) {
      map['source_key'] = Variable<String>(sourceKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedMediaCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('origin: $origin, ')
          ..write('fileName: $fileName, ')
          ..write('localPath: $localPath, ')
          ..write('sha1: $sha1, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('durationMs: $durationMs, ')
          ..write('sourceDate: $sourceDate, ')
          ..write('savedAt: $savedAt, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('exportedAt: $exportedAt, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SavedMediaTable savedMedia = $SavedMediaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [savedMedia];
}

typedef $$SavedMediaTableCreateCompanionBuilder = SavedMediaCompanion Function({
  required String id,
  required MediaKind kind,
  required MediaOrigin origin,
  required String fileName,
  required String localPath,
  required String sha1,
  required int sizeBytes,
  Value<int> width,
  Value<int> height,
  Value<int?> durationMs,
  Value<DateTime?> sourceDate,
  required DateTime savedAt,
  Value<bool> isFavorite,
  Value<DateTime?> exportedAt,
  Value<String?> thumbnailPath,
  Value<String?> sourceKey,
  Value<int> rowid,
});
typedef $$SavedMediaTableUpdateCompanionBuilder = SavedMediaCompanion Function({
  Value<String> id,
  Value<MediaKind> kind,
  Value<MediaOrigin> origin,
  Value<String> fileName,
  Value<String> localPath,
  Value<String> sha1,
  Value<int> sizeBytes,
  Value<int> width,
  Value<int> height,
  Value<int?> durationMs,
  Value<DateTime?> sourceDate,
  Value<DateTime> savedAt,
  Value<bool> isFavorite,
  Value<DateTime?> exportedAt,
  Value<String?> thumbnailPath,
  Value<String?> sourceKey,
  Value<int> rowid,
});

class $$SavedMediaTableFilterComposer
    extends Composer<_$AppDatabase, $SavedMediaTable> {
  $$SavedMediaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MediaKind, MediaKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<MediaOrigin, MediaOrigin, int> get origin =>
      $composableBuilder(
        column: $table.origin,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha1 => $composableBuilder(
    column: $table.sha1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sourceDate => $composableBuilder(
    column: $table.sourceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get exportedAt => $composableBuilder(
    column: $table.exportedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedMediaTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedMediaTable> {
  $$SavedMediaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha1 => $composableBuilder(
    column: $table.sha1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sourceDate => $composableBuilder(
    column: $table.sourceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get exportedAt => $composableBuilder(
    column: $table.exportedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedMediaTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedMediaTable> {
  $$SavedMediaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MediaKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MediaOrigin, int> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get sha1 =>
      $composableBuilder(column: $table.sha1, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get sourceDate => $composableBuilder(
    column: $table.sourceDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get exportedAt => $composableBuilder(
    column: $table.exportedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceKey =>
      $composableBuilder(column: $table.sourceKey, builder: (column) => column);
}

class $$SavedMediaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedMediaTable,
          SavedRow,
          $$SavedMediaTableFilterComposer,
          $$SavedMediaTableOrderingComposer,
          $$SavedMediaTableAnnotationComposer,
          $$SavedMediaTableCreateCompanionBuilder,
          $$SavedMediaTableUpdateCompanionBuilder,
          (SavedRow, BaseReferences<_$AppDatabase, $SavedMediaTable, SavedRow>),
          SavedRow,
          PrefetchHooks Function()
        > {
  $$SavedMediaTableTableManager(_$AppDatabase db, $SavedMediaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedMediaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedMediaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedMediaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<MediaKind> kind = const Value.absent(),
                Value<MediaOrigin> origin = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<String> sha1 = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<DateTime?> sourceDate = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime?> exportedAt = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<String?> sourceKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedMediaCompanion(
                id: id,
                kind: kind,
                origin: origin,
                fileName: fileName,
                localPath: localPath,
                sha1: sha1,
                sizeBytes: sizeBytes,
                width: width,
                height: height,
                durationMs: durationMs,
                sourceDate: sourceDate,
                savedAt: savedAt,
                isFavorite: isFavorite,
                exportedAt: exportedAt,
                thumbnailPath: thumbnailPath,
                sourceKey: sourceKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required MediaKind kind,
                required MediaOrigin origin,
                required String fileName,
                required String localPath,
                required String sha1,
                required int sizeBytes,
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<DateTime?> sourceDate = const Value.absent(),
                required DateTime savedAt,
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime?> exportedAt = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<String?> sourceKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedMediaCompanion.insert(
                id: id,
                kind: kind,
                origin: origin,
                fileName: fileName,
                localPath: localPath,
                sha1: sha1,
                sizeBytes: sizeBytes,
                width: width,
                height: height,
                durationMs: durationMs,
                sourceDate: sourceDate,
                savedAt: savedAt,
                isFavorite: isFavorite,
                exportedAt: exportedAt,
                thumbnailPath: thumbnailPath,
                sourceKey: sourceKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedMediaTable, SavedRow>(table),
                  BaseReferences<_$AppDatabase, $SavedMediaTable, SavedRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedMediaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedMediaTable,
      SavedRow,
      $$SavedMediaTableFilterComposer,
      $$SavedMediaTableOrderingComposer,
      $$SavedMediaTableAnnotationComposer,
      $$SavedMediaTableCreateCompanionBuilder,
      $$SavedMediaTableUpdateCompanionBuilder,
      (SavedRow, BaseReferences<_$AppDatabase, $SavedMediaTable, SavedRow>),
      SavedRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SavedMediaTableTableManager get savedMedia =>
      $$SavedMediaTableTableManager(_db, _db.savedMedia);
}
