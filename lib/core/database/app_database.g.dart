// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class PhotoPoints extends Table with TableInfo<PhotoPoints, PhotoPointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PhotoPoints(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) > 0)',
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE CHECK (number > 0)',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (method IN (\'direct\'))',
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (latitude BETWEEN -90 AND 90)',
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (longitude BETWEEN -180 AND 180)',
  );
  static const VerificationMeta _accuracyMMeta = const VerificationMeta(
    'accuracyM',
  );
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
    'accuracy_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (accuracy_m >= 0)',
  );
  static const VerificationMeta _fixSourceMeta = const VerificationMeta(
    'fixSource',
  );
  late final GeneratedColumn<String> fixSource = GeneratedColumn<String>(
    'fix_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (fix_source IN (\'stream\', \'single\'))',
  );
  static const VerificationMeta _fixedAtMeta = const VerificationMeta(
    'fixedAt',
  );
  late final GeneratedColumn<int> fixedAt = GeneratedColumn<int>(
    'fixed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (fixed_at > 0)',
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  late final GeneratedColumn<int> capturedAt = GeneratedColumn<int>(
    'captured_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (captured_at > 0)',
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL UNIQUE CHECK (length(file_name) > 0 AND instr(file_name, \'/\') = 0)',
  );
  static const VerificationMeta _widthPxMeta = const VerificationMeta(
    'widthPx',
  );
  late final GeneratedColumn<int> widthPx = GeneratedColumn<int>(
    'width_px',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (width_px > 0)',
  );
  static const VerificationMeta _heightPxMeta = const VerificationMeta(
    'heightPx',
  );
  late final GeneratedColumn<int> heightPx = GeneratedColumn<int>(
    'height_px',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (height_px > 0)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (created_at > 0)',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (updated_at >= created_at)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    number,
    name,
    method,
    latitude,
    longitude,
    accuracyM,
    fixSource,
    fixedAt,
    capturedAt,
    fileName,
    widthPx,
    heightPx,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photo_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhotoPointRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(
        _accuracyMMeta,
        accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta),
      );
    } else if (isInserting) {
      context.missing(_accuracyMMeta);
    }
    if (data.containsKey('fix_source')) {
      context.handle(
        _fixSourceMeta,
        fixSource.isAcceptableOrUnknown(data['fix_source']!, _fixSourceMeta),
      );
    } else if (isInserting) {
      context.missing(_fixSourceMeta);
    }
    if (data.containsKey('fixed_at')) {
      context.handle(
        _fixedAtMeta,
        fixedAt.isAcceptableOrUnknown(data['fixed_at']!, _fixedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fixedAtMeta);
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('width_px')) {
      context.handle(
        _widthPxMeta,
        widthPx.isAcceptableOrUnknown(data['width_px']!, _widthPxMeta),
      );
    } else if (isInserting) {
      context.missing(_widthPxMeta);
    }
    if (data.containsKey('height_px')) {
      context.handle(
        _heightPxMeta,
        heightPx.isAcceptableOrUnknown(data['height_px']!, _heightPxMeta),
      );
    } else if (isInserting) {
      context.missing(_heightPxMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PhotoPointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhotoPointRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      accuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_m'],
      )!,
      fixSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fix_source'],
      )!,
      fixedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fixed_at'],
      )!,
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}captured_at'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      widthPx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width_px'],
      )!,
      heightPx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height_px'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  PhotoPoints createAlias(String alias) {
    return PhotoPoints(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class PhotoPointRow extends DataClass implements Insertable<PhotoPointRow> {
  /// Identitas acak. Tidak berubah walaupun nama titik diganti.
  final String id;

  /// Nomor di peta. Titik lain tidak bernomor ulang saat satu dihapus.
  final int number;

  /// Nama dari pengguna. Dua titik boleh bernama sama.
  final String name;

  /// Asal koordinat. Nilai direct berarti posisi HP saat memotret.
  final String method;

  /// Letak dalam derajat WGS84, tanpa pembulatan.
  final double latitude;
  final double longitude;

  /// Akurasi mendatar dalam meter menurut HP.
  final double accuracyM;

  /// Cara posisi diminta dari HP.
  final String fixSource;

  /// Waktu posisi diukur dan waktu memotret, dalam milidetik UTC sejak 1970.
  final int fixedAt;
  final int capturedAt;

  /// Nama berkas saja. Folder aplikasi bisa berpindah setelah pembaruan.
  final String fileName;

  /// Ukuran gambar dalam piksel.
  final int widthPx;
  final int heightPx;

  /// Waktu disimpan dan waktu nama terakhir diubah.
  final int createdAt;
  final int updatedAt;
  const PhotoPointRow({
    required this.id,
    required this.number,
    required this.name,
    required this.method,
    required this.latitude,
    required this.longitude,
    required this.accuracyM,
    required this.fixSource,
    required this.fixedAt,
    required this.capturedAt,
    required this.fileName,
    required this.widthPx,
    required this.heightPx,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['number'] = Variable<int>(number);
    map['name'] = Variable<String>(name);
    map['method'] = Variable<String>(method);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['accuracy_m'] = Variable<double>(accuracyM);
    map['fix_source'] = Variable<String>(fixSource);
    map['fixed_at'] = Variable<int>(fixedAt);
    map['captured_at'] = Variable<int>(capturedAt);
    map['file_name'] = Variable<String>(fileName);
    map['width_px'] = Variable<int>(widthPx);
    map['height_px'] = Variable<int>(heightPx);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  PhotoPointsCompanion toCompanion(bool nullToAbsent) {
    return PhotoPointsCompanion(
      id: Value(id),
      number: Value(number),
      name: Value(name),
      method: Value(method),
      latitude: Value(latitude),
      longitude: Value(longitude),
      accuracyM: Value(accuracyM),
      fixSource: Value(fixSource),
      fixedAt: Value(fixedAt),
      capturedAt: Value(capturedAt),
      fileName: Value(fileName),
      widthPx: Value(widthPx),
      heightPx: Value(heightPx),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PhotoPointRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhotoPointRow(
      id: serializer.fromJson<String>(json['id']),
      number: serializer.fromJson<int>(json['number']),
      name: serializer.fromJson<String>(json['name']),
      method: serializer.fromJson<String>(json['method']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      accuracyM: serializer.fromJson<double>(json['accuracy_m']),
      fixSource: serializer.fromJson<String>(json['fix_source']),
      fixedAt: serializer.fromJson<int>(json['fixed_at']),
      capturedAt: serializer.fromJson<int>(json['captured_at']),
      fileName: serializer.fromJson<String>(json['file_name']),
      widthPx: serializer.fromJson<int>(json['width_px']),
      heightPx: serializer.fromJson<int>(json['height_px']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'number': serializer.toJson<int>(number),
      'name': serializer.toJson<String>(name),
      'method': serializer.toJson<String>(method),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'accuracy_m': serializer.toJson<double>(accuracyM),
      'fix_source': serializer.toJson<String>(fixSource),
      'fixed_at': serializer.toJson<int>(fixedAt),
      'captured_at': serializer.toJson<int>(capturedAt),
      'file_name': serializer.toJson<String>(fileName),
      'width_px': serializer.toJson<int>(widthPx),
      'height_px': serializer.toJson<int>(heightPx),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  PhotoPointRow copyWith({
    String? id,
    int? number,
    String? name,
    String? method,
    double? latitude,
    double? longitude,
    double? accuracyM,
    String? fixSource,
    int? fixedAt,
    int? capturedAt,
    String? fileName,
    int? widthPx,
    int? heightPx,
    int? createdAt,
    int? updatedAt,
  }) => PhotoPointRow(
    id: id ?? this.id,
    number: number ?? this.number,
    name: name ?? this.name,
    method: method ?? this.method,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    accuracyM: accuracyM ?? this.accuracyM,
    fixSource: fixSource ?? this.fixSource,
    fixedAt: fixedAt ?? this.fixedAt,
    capturedAt: capturedAt ?? this.capturedAt,
    fileName: fileName ?? this.fileName,
    widthPx: widthPx ?? this.widthPx,
    heightPx: heightPx ?? this.heightPx,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PhotoPointRow copyWithCompanion(PhotoPointsCompanion data) {
    return PhotoPointRow(
      id: data.id.present ? data.id.value : this.id,
      number: data.number.present ? data.number.value : this.number,
      name: data.name.present ? data.name.value : this.name,
      method: data.method.present ? data.method.value : this.method,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      fixSource: data.fixSource.present ? data.fixSource.value : this.fixSource,
      fixedAt: data.fixedAt.present ? data.fixedAt.value : this.fixedAt,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      widthPx: data.widthPx.present ? data.widthPx.value : this.widthPx,
      heightPx: data.heightPx.present ? data.heightPx.value : this.heightPx,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhotoPointRow(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('name: $name, ')
          ..write('method: $method, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('fixSource: $fixSource, ')
          ..write('fixedAt: $fixedAt, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('fileName: $fileName, ')
          ..write('widthPx: $widthPx, ')
          ..write('heightPx: $heightPx, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    number,
    name,
    method,
    latitude,
    longitude,
    accuracyM,
    fixSource,
    fixedAt,
    capturedAt,
    fileName,
    widthPx,
    heightPx,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhotoPointRow &&
          other.id == this.id &&
          other.number == this.number &&
          other.name == this.name &&
          other.method == this.method &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyM == this.accuracyM &&
          other.fixSource == this.fixSource &&
          other.fixedAt == this.fixedAt &&
          other.capturedAt == this.capturedAt &&
          other.fileName == this.fileName &&
          other.widthPx == this.widthPx &&
          other.heightPx == this.heightPx &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PhotoPointsCompanion extends UpdateCompanion<PhotoPointRow> {
  final Value<String> id;
  final Value<int> number;
  final Value<String> name;
  final Value<String> method;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> accuracyM;
  final Value<String> fixSource;
  final Value<int> fixedAt;
  final Value<int> capturedAt;
  final Value<String> fileName;
  final Value<int> widthPx;
  final Value<int> heightPx;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const PhotoPointsCompanion({
    this.id = const Value.absent(),
    this.number = const Value.absent(),
    this.name = const Value.absent(),
    this.method = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.fixSource = const Value.absent(),
    this.fixedAt = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.fileName = const Value.absent(),
    this.widthPx = const Value.absent(),
    this.heightPx = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhotoPointsCompanion.insert({
    required String id,
    required int number,
    required String name,
    required String method,
    required double latitude,
    required double longitude,
    required double accuracyM,
    required String fixSource,
    required int fixedAt,
    required int capturedAt,
    required String fileName,
    required int widthPx,
    required int heightPx,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       number = Value(number),
       name = Value(name),
       method = Value(method),
       latitude = Value(latitude),
       longitude = Value(longitude),
       accuracyM = Value(accuracyM),
       fixSource = Value(fixSource),
       fixedAt = Value(fixedAt),
       capturedAt = Value(capturedAt),
       fileName = Value(fileName),
       widthPx = Value(widthPx),
       heightPx = Value(heightPx),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PhotoPointRow> custom({
    Expression<String>? id,
    Expression<int>? number,
    Expression<String>? name,
    Expression<String>? method,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyM,
    Expression<String>? fixSource,
    Expression<int>? fixedAt,
    Expression<int>? capturedAt,
    Expression<String>? fileName,
    Expression<int>? widthPx,
    Expression<int>? heightPx,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (number != null) 'number': number,
      if (name != null) 'name': name,
      if (method != null) 'method': method,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (fixSource != null) 'fix_source': fixSource,
      if (fixedAt != null) 'fixed_at': fixedAt,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (fileName != null) 'file_name': fileName,
      if (widthPx != null) 'width_px': widthPx,
      if (heightPx != null) 'height_px': heightPx,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhotoPointsCompanion copyWith({
    Value<String>? id,
    Value<int>? number,
    Value<String>? name,
    Value<String>? method,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double>? accuracyM,
    Value<String>? fixSource,
    Value<int>? fixedAt,
    Value<int>? capturedAt,
    Value<String>? fileName,
    Value<int>? widthPx,
    Value<int>? heightPx,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return PhotoPointsCompanion(
      id: id ?? this.id,
      number: number ?? this.number,
      name: name ?? this.name,
      method: method ?? this.method,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyM: accuracyM ?? this.accuracyM,
      fixSource: fixSource ?? this.fixSource,
      fixedAt: fixedAt ?? this.fixedAt,
      capturedAt: capturedAt ?? this.capturedAt,
      fileName: fileName ?? this.fileName,
      widthPx: widthPx ?? this.widthPx,
      heightPx: heightPx ?? this.heightPx,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (fixSource.present) {
      map['fix_source'] = Variable<String>(fixSource.value);
    }
    if (fixedAt.present) {
      map['fixed_at'] = Variable<int>(fixedAt.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<int>(capturedAt.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (widthPx.present) {
      map['width_px'] = Variable<int>(widthPx.value);
    }
    if (heightPx.present) {
      map['height_px'] = Variable<int>(heightPx.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhotoPointsCompanion(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('name: $name, ')
          ..write('method: $method, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('fixSource: $fixSource, ')
          ..write('fixedAt: $fixedAt, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('fileName: $fileName, ')
          ..write('widthPx: $widthPx, ')
          ..write('heightPx: $heightPx, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Parcels extends Table with TableInfo<Parcels, ParcelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Parcels(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) > 0)',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (method IN (\'manual\', \'photo\'))',
  );
  static const VerificationMeta _epsgMeta = const VerificationMeta('epsg');
  late final GeneratedColumn<int> epsg = GeneratedColumn<int>(
    'epsg',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (epsg BETWEEN 23830 AND 23845)',
  );
  static const VerificationMeta _areaM2Meta = const VerificationMeta('areaM2');
  late final GeneratedColumn<double> areaM2 = GeneratedColumn<double>(
    'area_m2',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (area_m2 > 0)',
  );
  static const VerificationMeta _perimeterMMeta = const VerificationMeta(
    'perimeterM',
  );
  late final GeneratedColumn<double> perimeterM = GeneratedColumn<double>(
    'perimeter_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (perimeter_m > 0)',
  );
  static const VerificationMeta _calcVersionMeta = const VerificationMeta(
    'calcVersion',
  );
  late final GeneratedColumn<String> calcVersion = GeneratedColumn<String>(
    'calc_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(calc_version) > 0)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (created_at > 0)',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (updated_at >= created_at)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    method,
    epsg,
    areaM2,
    perimeterM,
    calcVersion,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parcels';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParcelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('epsg')) {
      context.handle(
        _epsgMeta,
        epsg.isAcceptableOrUnknown(data['epsg']!, _epsgMeta),
      );
    } else if (isInserting) {
      context.missing(_epsgMeta);
    }
    if (data.containsKey('area_m2')) {
      context.handle(
        _areaM2Meta,
        areaM2.isAcceptableOrUnknown(data['area_m2']!, _areaM2Meta),
      );
    } else if (isInserting) {
      context.missing(_areaM2Meta);
    }
    if (data.containsKey('perimeter_m')) {
      context.handle(
        _perimeterMMeta,
        perimeterM.isAcceptableOrUnknown(data['perimeter_m']!, _perimeterMMeta),
      );
    } else if (isInserting) {
      context.missing(_perimeterMMeta);
    }
    if (data.containsKey('calc_version')) {
      context.handle(
        _calcVersionMeta,
        calcVersion.isAcceptableOrUnknown(
          data['calc_version']!,
          _calcVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_calcVersionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ParcelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParcelRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      epsg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}epsg'],
      )!,
      areaM2: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}area_m2'],
      )!,
      perimeterM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}perimeter_m'],
      )!,
      calcVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calc_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  Parcels createAlias(String alias) {
    return Parcels(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class ParcelRow extends DataClass implements Insertable<ParcelRow> {
  /// Identitas acak. Tidak berubah walaupun nama bidang diganti.
  final String id;

  /// Nama dari pengguna. Dua bidang boleh bernama sama.
  final String name;

  /// Cara bidang dibuat. Nilai photo disiapkan untuk Titik Foto.
  final String method;

  /// Kode EPSG zona TM-3 yang dipakai saat mengukur.
  final int epsg;

  /// Luas dalam meter persegi, tanpa pembulatan.
  final double areaM2;

  /// Keliling dalam meter, tanpa pembulatan.
  final double perimeterM;

  /// Versi rumus dan anggapan datum yang menghasilkan kedua ukuran.
  final String calcVersion;

  /// Waktu dalam milidetik UTC sejak 1970.
  final int createdAt;
  final int updatedAt;
  const ParcelRow({
    required this.id,
    required this.name,
    required this.method,
    required this.epsg,
    required this.areaM2,
    required this.perimeterM,
    required this.calcVersion,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['method'] = Variable<String>(method);
    map['epsg'] = Variable<int>(epsg);
    map['area_m2'] = Variable<double>(areaM2);
    map['perimeter_m'] = Variable<double>(perimeterM);
    map['calc_version'] = Variable<String>(calcVersion);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ParcelsCompanion toCompanion(bool nullToAbsent) {
    return ParcelsCompanion(
      id: Value(id),
      name: Value(name),
      method: Value(method),
      epsg: Value(epsg),
      areaM2: Value(areaM2),
      perimeterM: Value(perimeterM),
      calcVersion: Value(calcVersion),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ParcelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParcelRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      method: serializer.fromJson<String>(json['method']),
      epsg: serializer.fromJson<int>(json['epsg']),
      areaM2: serializer.fromJson<double>(json['area_m2']),
      perimeterM: serializer.fromJson<double>(json['perimeter_m']),
      calcVersion: serializer.fromJson<String>(json['calc_version']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'method': serializer.toJson<String>(method),
      'epsg': serializer.toJson<int>(epsg),
      'area_m2': serializer.toJson<double>(areaM2),
      'perimeter_m': serializer.toJson<double>(perimeterM),
      'calc_version': serializer.toJson<String>(calcVersion),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  ParcelRow copyWith({
    String? id,
    String? name,
    String? method,
    int? epsg,
    double? areaM2,
    double? perimeterM,
    String? calcVersion,
    int? createdAt,
    int? updatedAt,
  }) => ParcelRow(
    id: id ?? this.id,
    name: name ?? this.name,
    method: method ?? this.method,
    epsg: epsg ?? this.epsg,
    areaM2: areaM2 ?? this.areaM2,
    perimeterM: perimeterM ?? this.perimeterM,
    calcVersion: calcVersion ?? this.calcVersion,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ParcelRow copyWithCompanion(ParcelsCompanion data) {
    return ParcelRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      method: data.method.present ? data.method.value : this.method,
      epsg: data.epsg.present ? data.epsg.value : this.epsg,
      areaM2: data.areaM2.present ? data.areaM2.value : this.areaM2,
      perimeterM: data.perimeterM.present
          ? data.perimeterM.value
          : this.perimeterM,
      calcVersion: data.calcVersion.present
          ? data.calcVersion.value
          : this.calcVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParcelRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('method: $method, ')
          ..write('epsg: $epsg, ')
          ..write('areaM2: $areaM2, ')
          ..write('perimeterM: $perimeterM, ')
          ..write('calcVersion: $calcVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    method,
    epsg,
    areaM2,
    perimeterM,
    calcVersion,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParcelRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.method == this.method &&
          other.epsg == this.epsg &&
          other.areaM2 == this.areaM2 &&
          other.perimeterM == this.perimeterM &&
          other.calcVersion == this.calcVersion &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ParcelsCompanion extends UpdateCompanion<ParcelRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> method;
  final Value<int> epsg;
  final Value<double> areaM2;
  final Value<double> perimeterM;
  final Value<String> calcVersion;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ParcelsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.method = const Value.absent(),
    this.epsg = const Value.absent(),
    this.areaM2 = const Value.absent(),
    this.perimeterM = const Value.absent(),
    this.calcVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParcelsCompanion.insert({
    required String id,
    required String name,
    required String method,
    required int epsg,
    required double areaM2,
    required double perimeterM,
    required String calcVersion,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       method = Value(method),
       epsg = Value(epsg),
       areaM2 = Value(areaM2),
       perimeterM = Value(perimeterM),
       calcVersion = Value(calcVersion),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ParcelRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? method,
    Expression<int>? epsg,
    Expression<double>? areaM2,
    Expression<double>? perimeterM,
    Expression<String>? calcVersion,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (method != null) 'method': method,
      if (epsg != null) 'epsg': epsg,
      if (areaM2 != null) 'area_m2': areaM2,
      if (perimeterM != null) 'perimeter_m': perimeterM,
      if (calcVersion != null) 'calc_version': calcVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParcelsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? method,
    Value<int>? epsg,
    Value<double>? areaM2,
    Value<double>? perimeterM,
    Value<String>? calcVersion,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ParcelsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      method: method ?? this.method,
      epsg: epsg ?? this.epsg,
      areaM2: areaM2 ?? this.areaM2,
      perimeterM: perimeterM ?? this.perimeterM,
      calcVersion: calcVersion ?? this.calcVersion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (epsg.present) {
      map['epsg'] = Variable<int>(epsg.value);
    }
    if (areaM2.present) {
      map['area_m2'] = Variable<double>(areaM2.value);
    }
    if (perimeterM.present) {
      map['perimeter_m'] = Variable<double>(perimeterM.value);
    }
    if (calcVersion.present) {
      map['calc_version'] = Variable<String>(calcVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParcelsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('method: $method, ')
          ..write('epsg: $epsg, ')
          ..write('areaM2: $areaM2, ')
          ..write('perimeterM: $perimeterM, ')
          ..write('calcVersion: $calcVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ParcelVertices extends Table
    with TableInfo<ParcelVertices, ParcelVertexRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ParcelVertices(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _parcelIdMeta = const VerificationMeta(
    'parcelId',
  );
  late final GeneratedColumn<String> parcelId = GeneratedColumn<String>(
    'parcel_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES parcels(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (sequence >= 0)',
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (latitude BETWEEN -90 AND 90)',
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (longitude BETWEEN -180 AND 180)',
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (source_type IN (\'manual\', \'photo\'))',
  );
  static const VerificationMeta _sourcePhotoIdMeta = const VerificationMeta(
    'sourcePhotoId',
  );
  late final GeneratedColumn<String> sourcePhotoId = GeneratedColumn<String>(
    'source_photo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES photo_points(id) ON DELETE SET NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    parcelId,
    sequence,
    latitude,
    longitude,
    sourceType,
    sourcePhotoId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parcel_vertices';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParcelVertexRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('parcel_id')) {
      context.handle(
        _parcelIdMeta,
        parcelId.isAcceptableOrUnknown(data['parcel_id']!, _parcelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_parcelIdMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_photo_id')) {
      context.handle(
        _sourcePhotoIdMeta,
        sourcePhotoId.isAcceptableOrUnknown(
          data['source_photo_id']!,
          _sourcePhotoIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {parcelId, sequence};
  @override
  ParcelVertexRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParcelVertexRow(
      parcelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parcel_id'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourcePhotoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_photo_id'],
      ),
    );
  }

  @override
  ParcelVertices createAlias(String alias) {
    return ParcelVertices(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (parcel_id, sequence)',
    'CHECK (source_type = \'photo\' OR source_photo_id IS NULL)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ParcelVertexRow extends DataClass implements Insertable<ParcelVertexRow> {
  /// Bidang pemilik. Sudut ikut terhapus bersama bidangnya.
  final String parcelId;

  /// Nomor urut, dimulai dari 0.
  final int sequence;

  /// Letak dalam derajat WGS84, tanpa pembulatan.
  final double latitude;
  final double longitude;

  /// Asal sudut. Wajib diisi, tidak punya nilai bawaan.
  final String sourceType;

  /// Titik foto asalnya. Menjadi kosong saat titik fotonya dihapus,
  /// sedangkan koordinat dan asal di atas tidak berubah.
  final String? sourcePhotoId;
  const ParcelVertexRow({
    required this.parcelId,
    required this.sequence,
    required this.latitude,
    required this.longitude,
    required this.sourceType,
    this.sourcePhotoId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['parcel_id'] = Variable<String>(parcelId);
    map['sequence'] = Variable<int>(sequence);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['source_type'] = Variable<String>(sourceType);
    if (!nullToAbsent || sourcePhotoId != null) {
      map['source_photo_id'] = Variable<String>(sourcePhotoId);
    }
    return map;
  }

  ParcelVerticesCompanion toCompanion(bool nullToAbsent) {
    return ParcelVerticesCompanion(
      parcelId: Value(parcelId),
      sequence: Value(sequence),
      latitude: Value(latitude),
      longitude: Value(longitude),
      sourceType: Value(sourceType),
      sourcePhotoId: sourcePhotoId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourcePhotoId),
    );
  }

  factory ParcelVertexRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParcelVertexRow(
      parcelId: serializer.fromJson<String>(json['parcel_id']),
      sequence: serializer.fromJson<int>(json['sequence']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      sourceType: serializer.fromJson<String>(json['source_type']),
      sourcePhotoId: serializer.fromJson<String?>(json['source_photo_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'parcel_id': serializer.toJson<String>(parcelId),
      'sequence': serializer.toJson<int>(sequence),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'source_type': serializer.toJson<String>(sourceType),
      'source_photo_id': serializer.toJson<String?>(sourcePhotoId),
    };
  }

  ParcelVertexRow copyWith({
    String? parcelId,
    int? sequence,
    double? latitude,
    double? longitude,
    String? sourceType,
    Value<String?> sourcePhotoId = const Value.absent(),
  }) => ParcelVertexRow(
    parcelId: parcelId ?? this.parcelId,
    sequence: sequence ?? this.sequence,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    sourceType: sourceType ?? this.sourceType,
    sourcePhotoId: sourcePhotoId.present
        ? sourcePhotoId.value
        : this.sourcePhotoId,
  );
  ParcelVertexRow copyWithCompanion(ParcelVerticesCompanion data) {
    return ParcelVertexRow(
      parcelId: data.parcelId.present ? data.parcelId.value : this.parcelId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourcePhotoId: data.sourcePhotoId.present
          ? data.sourcePhotoId.value
          : this.sourcePhotoId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParcelVertexRow(')
          ..write('parcelId: $parcelId, ')
          ..write('sequence: $sequence, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourcePhotoId: $sourcePhotoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    parcelId,
    sequence,
    latitude,
    longitude,
    sourceType,
    sourcePhotoId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParcelVertexRow &&
          other.parcelId == this.parcelId &&
          other.sequence == this.sequence &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.sourceType == this.sourceType &&
          other.sourcePhotoId == this.sourcePhotoId);
}

class ParcelVerticesCompanion extends UpdateCompanion<ParcelVertexRow> {
  final Value<String> parcelId;
  final Value<int> sequence;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String> sourceType;
  final Value<String?> sourcePhotoId;
  const ParcelVerticesCompanion({
    this.parcelId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourcePhotoId = const Value.absent(),
  });
  ParcelVerticesCompanion.insert({
    required String parcelId,
    required int sequence,
    required double latitude,
    required double longitude,
    required String sourceType,
    this.sourcePhotoId = const Value.absent(),
  }) : parcelId = Value(parcelId),
       sequence = Value(sequence),
       latitude = Value(latitude),
       longitude = Value(longitude),
       sourceType = Value(sourceType);
  static Insertable<ParcelVertexRow> custom({
    Expression<String>? parcelId,
    Expression<int>? sequence,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? sourceType,
    Expression<String>? sourcePhotoId,
  }) {
    return RawValuesInsertable({
      if (parcelId != null) 'parcel_id': parcelId,
      if (sequence != null) 'sequence': sequence,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (sourceType != null) 'source_type': sourceType,
      if (sourcePhotoId != null) 'source_photo_id': sourcePhotoId,
    });
  }

  ParcelVerticesCompanion copyWith({
    Value<String>? parcelId,
    Value<int>? sequence,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<String>? sourceType,
    Value<String?>? sourcePhotoId,
  }) {
    return ParcelVerticesCompanion(
      parcelId: parcelId ?? this.parcelId,
      sequence: sequence ?? this.sequence,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      sourceType: sourceType ?? this.sourceType,
      sourcePhotoId: sourcePhotoId ?? this.sourcePhotoId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (parcelId.present) {
      map['parcel_id'] = Variable<String>(parcelId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourcePhotoId.present) {
      map['source_photo_id'] = Variable<String>(sourcePhotoId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParcelVerticesCompanion(')
          ..write('parcelId: $parcelId, ')
          ..write('sequence: $sequence, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourcePhotoId: $sourcePhotoId')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final PhotoPoints photoPoints = PhotoPoints(this);
  late final Index ixPhotoPointsCaptured = Index(
    'ix_photo_points_captured',
    'CREATE INDEX IF NOT EXISTS ix_photo_points_captured ON photo_points (captured_at, number)',
  );
  late final Parcels parcels = Parcels(this);
  late final ParcelVertices parcelVertices = ParcelVertices(this);
  late final Index ixParcelsCreated = Index(
    'ix_parcels_created',
    'CREATE INDEX IF NOT EXISTS ix_parcels_created ON parcels (created_at, id)',
  );
  late final Index ixParcelVerticesPhoto = Index(
    'ix_parcel_vertices_photo',
    'CREATE UNIQUE INDEX IF NOT EXISTS ix_parcel_vertices_photo ON parcel_vertices (source_photo_id, parcel_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    photoPoints,
    ixPhotoPointsCaptured,
    parcels,
    parcelVertices,
    ixParcelsCreated,
    ixParcelVerticesPhoto,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'parcels',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('parcel_vertices', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'photo_points',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('parcel_vertices', kind: UpdateKind.update)],
    ),
  ]);
}
