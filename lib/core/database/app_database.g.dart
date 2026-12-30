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
    $customConstraints: 'NOT NULL CHECK (method IN (\'direct\', \'offset\'))',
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
  static const VerificationMeta _deviceLatitudeMeta = const VerificationMeta(
    'deviceLatitude',
  );
  late final GeneratedColumn<double> deviceLatitude = GeneratedColumn<double>(
    'device_latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (device_latitude BETWEEN -90 AND 90)',
  );
  static const VerificationMeta _deviceLongitudeMeta = const VerificationMeta(
    'deviceLongitude',
  );
  late final GeneratedColumn<double> deviceLongitude = GeneratedColumn<double>(
    'device_longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (device_longitude BETWEEN -180 AND 180)',
  );
  static const VerificationMeta _lensHeightMMeta = const VerificationMeta(
    'lensHeightM',
  );
  late final GeneratedColumn<double> lensHeightM = GeneratedColumn<double>(
    'lens_height_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (lens_height_m > 0)',
  );
  static const VerificationMeta _depressionDegMeta = const VerificationMeta(
    'depressionDeg',
  );
  late final GeneratedColumn<double> depressionDeg = GeneratedColumn<double>(
    'depression_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (depression_deg > 0 AND depression_deg < 90)',
  );
  static const VerificationMeta _distanceMMeta = const VerificationMeta(
    'distanceM',
  );
  late final GeneratedColumn<double> distanceM = GeneratedColumn<double>(
    'distance_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (distance_m > 0)',
  );
  static const VerificationMeta _magneticHeadingDegMeta =
      const VerificationMeta('magneticHeadingDeg');
  late final GeneratedColumn<double> magneticHeadingDeg =
      GeneratedColumn<double>(
        'magnetic_heading_deg',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        $customConstraints:
            'CHECK (magnetic_heading_deg >= 0 AND magnetic_heading_deg < 360)',
      );
  static const VerificationMeta _declinationDegMeta = const VerificationMeta(
    'declinationDeg',
  );
  late final GeneratedColumn<double> declinationDeg = GeneratedColumn<double>(
    'declination_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (declination_deg BETWEEN -180 AND 180)',
  );
  static const VerificationMeta _trueHeadingDegMeta = const VerificationMeta(
    'trueHeadingDeg',
  );
  late final GeneratedColumn<double> trueHeadingDeg = GeneratedColumn<double>(
    'true_heading_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (true_heading_deg >= 0 AND true_heading_deg < 360)',
  );
  static const VerificationMeta _convergenceDegMeta = const VerificationMeta(
    'convergenceDeg',
  );
  late final GeneratedColumn<double> convergenceDeg = GeneratedColumn<double>(
    'convergence_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (convergence_deg BETWEEN -90 AND 90)',
  );
  static const VerificationMeta _gridHeadingDegMeta = const VerificationMeta(
    'gridHeadingDeg',
  );
  late final GeneratedColumn<double> gridHeadingDeg = GeneratedColumn<double>(
    'grid_heading_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (grid_heading_deg >= 0 AND grid_heading_deg < 360)',
  );
  static const VerificationMeta _offsetEpsgMeta = const VerificationMeta(
    'offsetEpsg',
  );
  late final GeneratedColumn<int> offsetEpsg = GeneratedColumn<int>(
    'offset_epsg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (offset_epsg BETWEEN 23830 AND 23845)',
  );
  static const VerificationMeta _compassQualityMeta = const VerificationMeta(
    'compassQuality',
  );
  late final GeneratedColumn<String> compassQuality = GeneratedColumn<String>(
    'compass_quality',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (compass_quality IN (\'unknown\', \'low\', \'medium\', \'high\'))',
  );
  static const VerificationMeta _headingErrorDegMeta = const VerificationMeta(
    'headingErrorDeg',
  );
  late final GeneratedColumn<double> headingErrorDeg = GeneratedColumn<double>(
    'heading_error_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (heading_error_deg >= 0)',
  );
  static const VerificationMeta _aimedAtMeta = const VerificationMeta(
    'aimedAt',
  );
  late final GeneratedColumn<int> aimedAt = GeneratedColumn<int>(
    'aimed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (aimed_at > 0)',
  );
  static const VerificationMeta _offsetStatusMeta = const VerificationMeta(
    'offsetStatus',
  );
  late final GeneratedColumn<String> offsetStatus = GeneratedColumn<String>(
    'offset_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (offset_status IN (\'valid\', \'warning\'))',
  );
  static const VerificationMeta _offsetVersionMeta = const VerificationMeta(
    'offsetVersion',
  );
  late final GeneratedColumn<String> offsetVersion = GeneratedColumn<String>(
    'offset_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(offset_version) > 0)',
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
    deviceLatitude,
    deviceLongitude,
    lensHeightM,
    depressionDeg,
    distanceM,
    magneticHeadingDeg,
    declinationDeg,
    trueHeadingDeg,
    convergenceDeg,
    gridHeadingDeg,
    offsetEpsg,
    compassQuality,
    headingErrorDeg,
    aimedAt,
    offsetStatus,
    offsetVersion,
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
    if (data.containsKey('device_latitude')) {
      context.handle(
        _deviceLatitudeMeta,
        deviceLatitude.isAcceptableOrUnknown(
          data['device_latitude']!,
          _deviceLatitudeMeta,
        ),
      );
    }
    if (data.containsKey('device_longitude')) {
      context.handle(
        _deviceLongitudeMeta,
        deviceLongitude.isAcceptableOrUnknown(
          data['device_longitude']!,
          _deviceLongitudeMeta,
        ),
      );
    }
    if (data.containsKey('lens_height_m')) {
      context.handle(
        _lensHeightMMeta,
        lensHeightM.isAcceptableOrUnknown(
          data['lens_height_m']!,
          _lensHeightMMeta,
        ),
      );
    }
    if (data.containsKey('depression_deg')) {
      context.handle(
        _depressionDegMeta,
        depressionDeg.isAcceptableOrUnknown(
          data['depression_deg']!,
          _depressionDegMeta,
        ),
      );
    }
    if (data.containsKey('distance_m')) {
      context.handle(
        _distanceMMeta,
        distanceM.isAcceptableOrUnknown(data['distance_m']!, _distanceMMeta),
      );
    }
    if (data.containsKey('magnetic_heading_deg')) {
      context.handle(
        _magneticHeadingDegMeta,
        magneticHeadingDeg.isAcceptableOrUnknown(
          data['magnetic_heading_deg']!,
          _magneticHeadingDegMeta,
        ),
      );
    }
    if (data.containsKey('declination_deg')) {
      context.handle(
        _declinationDegMeta,
        declinationDeg.isAcceptableOrUnknown(
          data['declination_deg']!,
          _declinationDegMeta,
        ),
      );
    }
    if (data.containsKey('true_heading_deg')) {
      context.handle(
        _trueHeadingDegMeta,
        trueHeadingDeg.isAcceptableOrUnknown(
          data['true_heading_deg']!,
          _trueHeadingDegMeta,
        ),
      );
    }
    if (data.containsKey('convergence_deg')) {
      context.handle(
        _convergenceDegMeta,
        convergenceDeg.isAcceptableOrUnknown(
          data['convergence_deg']!,
          _convergenceDegMeta,
        ),
      );
    }
    if (data.containsKey('grid_heading_deg')) {
      context.handle(
        _gridHeadingDegMeta,
        gridHeadingDeg.isAcceptableOrUnknown(
          data['grid_heading_deg']!,
          _gridHeadingDegMeta,
        ),
      );
    }
    if (data.containsKey('offset_epsg')) {
      context.handle(
        _offsetEpsgMeta,
        offsetEpsg.isAcceptableOrUnknown(data['offset_epsg']!, _offsetEpsgMeta),
      );
    }
    if (data.containsKey('compass_quality')) {
      context.handle(
        _compassQualityMeta,
        compassQuality.isAcceptableOrUnknown(
          data['compass_quality']!,
          _compassQualityMeta,
        ),
      );
    }
    if (data.containsKey('heading_error_deg')) {
      context.handle(
        _headingErrorDegMeta,
        headingErrorDeg.isAcceptableOrUnknown(
          data['heading_error_deg']!,
          _headingErrorDegMeta,
        ),
      );
    }
    if (data.containsKey('aimed_at')) {
      context.handle(
        _aimedAtMeta,
        aimedAt.isAcceptableOrUnknown(data['aimed_at']!, _aimedAtMeta),
      );
    }
    if (data.containsKey('offset_status')) {
      context.handle(
        _offsetStatusMeta,
        offsetStatus.isAcceptableOrUnknown(
          data['offset_status']!,
          _offsetStatusMeta,
        ),
      );
    }
    if (data.containsKey('offset_version')) {
      context.handle(
        _offsetVersionMeta,
        offsetVersion.isAcceptableOrUnknown(
          data['offset_version']!,
          _offsetVersionMeta,
        ),
      );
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
      deviceLatitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}device_latitude'],
      ),
      deviceLongitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}device_longitude'],
      ),
      lensHeightM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lens_height_m'],
      ),
      depressionDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}depression_deg'],
      ),
      distanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_m'],
      ),
      magneticHeadingDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}magnetic_heading_deg'],
      ),
      declinationDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}declination_deg'],
      ),
      trueHeadingDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}true_heading_deg'],
      ),
      convergenceDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}convergence_deg'],
      ),
      gridHeadingDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grid_heading_deg'],
      ),
      offsetEpsg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset_epsg'],
      ),
      compassQuality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}compass_quality'],
      ),
      headingErrorDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}heading_error_deg'],
      ),
      aimedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}aimed_at'],
      ),
      offsetStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}offset_status'],
      ),
      offsetVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}offset_version'],
      ),
    );
  }

  @override
  PhotoPoints createAlias(String alias) {
    return PhotoPoints(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK (CASE method WHEN \'direct\' THEN coalesce(device_latitude, device_longitude, lens_height_m, depression_deg, distance_m, magnetic_heading_deg, declination_deg, true_heading_deg, convergence_deg, grid_heading_deg, offset_epsg, compass_quality, heading_error_deg, aimed_at, offset_status, offset_version) IS NULL ELSE device_latitude IS NOT NULL AND device_longitude IS NOT NULL AND lens_height_m IS NOT NULL AND depression_deg IS NOT NULL AND distance_m IS NOT NULL AND magnetic_heading_deg IS NOT NULL AND declination_deg IS NOT NULL AND true_heading_deg IS NOT NULL AND convergence_deg IS NOT NULL AND grid_heading_deg IS NOT NULL AND offset_epsg IS NOT NULL AND compass_quality IS NOT NULL AND aimed_at IS NOT NULL AND offset_status IS NOT NULL AND offset_version IS NOT NULL END)',
  ];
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

  /// Asal koordinat. Nilai direct berarti posisi HP saat memotret, sedangkan
  /// offset berarti perkiraan letak objek yang dibidik.
  final String method;

  /// Letak dalam derajat WGS84, tanpa pembulatan.
  final double latitude;
  final double longitude;

  /// Akurasi mendatar posisi HP dalam meter. Bukan ketelitian objek.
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

  /// Kolom berikut hanya terisi untuk Estimasi Objek, dan tidak pernah
  /// dihitung ulang setelah disimpan.
  /// Letak HP saat memotret, dalam derajat WGS84.
  final double? deviceLatitude;
  final double? deviceLongitude;

  /// Tinggi lensa dari tanah menurut pengguna, dalam meter.
  final double? lensHeightM;

  /// Sudut ke bawah dari garis mendatar, dalam derajat.
  final double? depressionDeg;

  /// Jarak mendatar dari HP ke objek, dalam meter.
  final double? distanceM;

  /// Arah dari utara magnetik, lalu selisihnya ke utara sebenarnya.
  final double? magneticHeadingDeg;
  final double? declinationDeg;

  /// Arah dari utara sebenarnya, lalu selisihnya ke utara grid.
  final double? trueHeadingDeg;
  final double? convergenceDeg;

  /// Arah dari utara grid, yang dipakai menghitung.
  final double? gridHeadingDeg;

  /// Kode EPSG zona TM-3 yang dipakai menghitung.
  final int? offsetEpsg;

  /// Mutu kompas menurut HP. Bukan ukuran dalam derajat.
  final String? compassQuality;

  /// Perkiraan galat arah dari HP dalam derajat. Kosong berarti tidak ada.
  final double? headingErrorDeg;

  /// Waktu bacaan sensor yang dipakai, dalam milidetik UTC sejak 1970.
  final int? aimedAt;

  /// Hasil pemeriksaan mutu saat memotret.
  final String? offsetStatus;

  /// Versi rumus dan anggapan yang menghasilkan letak objek.
  final String? offsetVersion;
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
    this.deviceLatitude,
    this.deviceLongitude,
    this.lensHeightM,
    this.depressionDeg,
    this.distanceM,
    this.magneticHeadingDeg,
    this.declinationDeg,
    this.trueHeadingDeg,
    this.convergenceDeg,
    this.gridHeadingDeg,
    this.offsetEpsg,
    this.compassQuality,
    this.headingErrorDeg,
    this.aimedAt,
    this.offsetStatus,
    this.offsetVersion,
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
    if (!nullToAbsent || deviceLatitude != null) {
      map['device_latitude'] = Variable<double>(deviceLatitude);
    }
    if (!nullToAbsent || deviceLongitude != null) {
      map['device_longitude'] = Variable<double>(deviceLongitude);
    }
    if (!nullToAbsent || lensHeightM != null) {
      map['lens_height_m'] = Variable<double>(lensHeightM);
    }
    if (!nullToAbsent || depressionDeg != null) {
      map['depression_deg'] = Variable<double>(depressionDeg);
    }
    if (!nullToAbsent || distanceM != null) {
      map['distance_m'] = Variable<double>(distanceM);
    }
    if (!nullToAbsent || magneticHeadingDeg != null) {
      map['magnetic_heading_deg'] = Variable<double>(magneticHeadingDeg);
    }
    if (!nullToAbsent || declinationDeg != null) {
      map['declination_deg'] = Variable<double>(declinationDeg);
    }
    if (!nullToAbsent || trueHeadingDeg != null) {
      map['true_heading_deg'] = Variable<double>(trueHeadingDeg);
    }
    if (!nullToAbsent || convergenceDeg != null) {
      map['convergence_deg'] = Variable<double>(convergenceDeg);
    }
    if (!nullToAbsent || gridHeadingDeg != null) {
      map['grid_heading_deg'] = Variable<double>(gridHeadingDeg);
    }
    if (!nullToAbsent || offsetEpsg != null) {
      map['offset_epsg'] = Variable<int>(offsetEpsg);
    }
    if (!nullToAbsent || compassQuality != null) {
      map['compass_quality'] = Variable<String>(compassQuality);
    }
    if (!nullToAbsent || headingErrorDeg != null) {
      map['heading_error_deg'] = Variable<double>(headingErrorDeg);
    }
    if (!nullToAbsent || aimedAt != null) {
      map['aimed_at'] = Variable<int>(aimedAt);
    }
    if (!nullToAbsent || offsetStatus != null) {
      map['offset_status'] = Variable<String>(offsetStatus);
    }
    if (!nullToAbsent || offsetVersion != null) {
      map['offset_version'] = Variable<String>(offsetVersion);
    }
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
      deviceLatitude: deviceLatitude == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceLatitude),
      deviceLongitude: deviceLongitude == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceLongitude),
      lensHeightM: lensHeightM == null && nullToAbsent
          ? const Value.absent()
          : Value(lensHeightM),
      depressionDeg: depressionDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(depressionDeg),
      distanceM: distanceM == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceM),
      magneticHeadingDeg: magneticHeadingDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(magneticHeadingDeg),
      declinationDeg: declinationDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(declinationDeg),
      trueHeadingDeg: trueHeadingDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(trueHeadingDeg),
      convergenceDeg: convergenceDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(convergenceDeg),
      gridHeadingDeg: gridHeadingDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(gridHeadingDeg),
      offsetEpsg: offsetEpsg == null && nullToAbsent
          ? const Value.absent()
          : Value(offsetEpsg),
      compassQuality: compassQuality == null && nullToAbsent
          ? const Value.absent()
          : Value(compassQuality),
      headingErrorDeg: headingErrorDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(headingErrorDeg),
      aimedAt: aimedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(aimedAt),
      offsetStatus: offsetStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(offsetStatus),
      offsetVersion: offsetVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(offsetVersion),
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
      deviceLatitude: serializer.fromJson<double?>(json['device_latitude']),
      deviceLongitude: serializer.fromJson<double?>(json['device_longitude']),
      lensHeightM: serializer.fromJson<double?>(json['lens_height_m']),
      depressionDeg: serializer.fromJson<double?>(json['depression_deg']),
      distanceM: serializer.fromJson<double?>(json['distance_m']),
      magneticHeadingDeg: serializer.fromJson<double?>(
        json['magnetic_heading_deg'],
      ),
      declinationDeg: serializer.fromJson<double?>(json['declination_deg']),
      trueHeadingDeg: serializer.fromJson<double?>(json['true_heading_deg']),
      convergenceDeg: serializer.fromJson<double?>(json['convergence_deg']),
      gridHeadingDeg: serializer.fromJson<double?>(json['grid_heading_deg']),
      offsetEpsg: serializer.fromJson<int?>(json['offset_epsg']),
      compassQuality: serializer.fromJson<String?>(json['compass_quality']),
      headingErrorDeg: serializer.fromJson<double?>(json['heading_error_deg']),
      aimedAt: serializer.fromJson<int?>(json['aimed_at']),
      offsetStatus: serializer.fromJson<String?>(json['offset_status']),
      offsetVersion: serializer.fromJson<String?>(json['offset_version']),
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
      'device_latitude': serializer.toJson<double?>(deviceLatitude),
      'device_longitude': serializer.toJson<double?>(deviceLongitude),
      'lens_height_m': serializer.toJson<double?>(lensHeightM),
      'depression_deg': serializer.toJson<double?>(depressionDeg),
      'distance_m': serializer.toJson<double?>(distanceM),
      'magnetic_heading_deg': serializer.toJson<double?>(magneticHeadingDeg),
      'declination_deg': serializer.toJson<double?>(declinationDeg),
      'true_heading_deg': serializer.toJson<double?>(trueHeadingDeg),
      'convergence_deg': serializer.toJson<double?>(convergenceDeg),
      'grid_heading_deg': serializer.toJson<double?>(gridHeadingDeg),
      'offset_epsg': serializer.toJson<int?>(offsetEpsg),
      'compass_quality': serializer.toJson<String?>(compassQuality),
      'heading_error_deg': serializer.toJson<double?>(headingErrorDeg),
      'aimed_at': serializer.toJson<int?>(aimedAt),
      'offset_status': serializer.toJson<String?>(offsetStatus),
      'offset_version': serializer.toJson<String?>(offsetVersion),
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
    Value<double?> deviceLatitude = const Value.absent(),
    Value<double?> deviceLongitude = const Value.absent(),
    Value<double?> lensHeightM = const Value.absent(),
    Value<double?> depressionDeg = const Value.absent(),
    Value<double?> distanceM = const Value.absent(),
    Value<double?> magneticHeadingDeg = const Value.absent(),
    Value<double?> declinationDeg = const Value.absent(),
    Value<double?> trueHeadingDeg = const Value.absent(),
    Value<double?> convergenceDeg = const Value.absent(),
    Value<double?> gridHeadingDeg = const Value.absent(),
    Value<int?> offsetEpsg = const Value.absent(),
    Value<String?> compassQuality = const Value.absent(),
    Value<double?> headingErrorDeg = const Value.absent(),
    Value<int?> aimedAt = const Value.absent(),
    Value<String?> offsetStatus = const Value.absent(),
    Value<String?> offsetVersion = const Value.absent(),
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
    deviceLatitude: deviceLatitude.present
        ? deviceLatitude.value
        : this.deviceLatitude,
    deviceLongitude: deviceLongitude.present
        ? deviceLongitude.value
        : this.deviceLongitude,
    lensHeightM: lensHeightM.present ? lensHeightM.value : this.lensHeightM,
    depressionDeg: depressionDeg.present
        ? depressionDeg.value
        : this.depressionDeg,
    distanceM: distanceM.present ? distanceM.value : this.distanceM,
    magneticHeadingDeg: magneticHeadingDeg.present
        ? magneticHeadingDeg.value
        : this.magneticHeadingDeg,
    declinationDeg: declinationDeg.present
        ? declinationDeg.value
        : this.declinationDeg,
    trueHeadingDeg: trueHeadingDeg.present
        ? trueHeadingDeg.value
        : this.trueHeadingDeg,
    convergenceDeg: convergenceDeg.present
        ? convergenceDeg.value
        : this.convergenceDeg,
    gridHeadingDeg: gridHeadingDeg.present
        ? gridHeadingDeg.value
        : this.gridHeadingDeg,
    offsetEpsg: offsetEpsg.present ? offsetEpsg.value : this.offsetEpsg,
    compassQuality: compassQuality.present
        ? compassQuality.value
        : this.compassQuality,
    headingErrorDeg: headingErrorDeg.present
        ? headingErrorDeg.value
        : this.headingErrorDeg,
    aimedAt: aimedAt.present ? aimedAt.value : this.aimedAt,
    offsetStatus: offsetStatus.present ? offsetStatus.value : this.offsetStatus,
    offsetVersion: offsetVersion.present
        ? offsetVersion.value
        : this.offsetVersion,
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
      deviceLatitude: data.deviceLatitude.present
          ? data.deviceLatitude.value
          : this.deviceLatitude,
      deviceLongitude: data.deviceLongitude.present
          ? data.deviceLongitude.value
          : this.deviceLongitude,
      lensHeightM: data.lensHeightM.present
          ? data.lensHeightM.value
          : this.lensHeightM,
      depressionDeg: data.depressionDeg.present
          ? data.depressionDeg.value
          : this.depressionDeg,
      distanceM: data.distanceM.present ? data.distanceM.value : this.distanceM,
      magneticHeadingDeg: data.magneticHeadingDeg.present
          ? data.magneticHeadingDeg.value
          : this.magneticHeadingDeg,
      declinationDeg: data.declinationDeg.present
          ? data.declinationDeg.value
          : this.declinationDeg,
      trueHeadingDeg: data.trueHeadingDeg.present
          ? data.trueHeadingDeg.value
          : this.trueHeadingDeg,
      convergenceDeg: data.convergenceDeg.present
          ? data.convergenceDeg.value
          : this.convergenceDeg,
      gridHeadingDeg: data.gridHeadingDeg.present
          ? data.gridHeadingDeg.value
          : this.gridHeadingDeg,
      offsetEpsg: data.offsetEpsg.present
          ? data.offsetEpsg.value
          : this.offsetEpsg,
      compassQuality: data.compassQuality.present
          ? data.compassQuality.value
          : this.compassQuality,
      headingErrorDeg: data.headingErrorDeg.present
          ? data.headingErrorDeg.value
          : this.headingErrorDeg,
      aimedAt: data.aimedAt.present ? data.aimedAt.value : this.aimedAt,
      offsetStatus: data.offsetStatus.present
          ? data.offsetStatus.value
          : this.offsetStatus,
      offsetVersion: data.offsetVersion.present
          ? data.offsetVersion.value
          : this.offsetVersion,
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
          ..write('updatedAt: $updatedAt, ')
          ..write('deviceLatitude: $deviceLatitude, ')
          ..write('deviceLongitude: $deviceLongitude, ')
          ..write('lensHeightM: $lensHeightM, ')
          ..write('depressionDeg: $depressionDeg, ')
          ..write('distanceM: $distanceM, ')
          ..write('magneticHeadingDeg: $magneticHeadingDeg, ')
          ..write('declinationDeg: $declinationDeg, ')
          ..write('trueHeadingDeg: $trueHeadingDeg, ')
          ..write('convergenceDeg: $convergenceDeg, ')
          ..write('gridHeadingDeg: $gridHeadingDeg, ')
          ..write('offsetEpsg: $offsetEpsg, ')
          ..write('compassQuality: $compassQuality, ')
          ..write('headingErrorDeg: $headingErrorDeg, ')
          ..write('aimedAt: $aimedAt, ')
          ..write('offsetStatus: $offsetStatus, ')
          ..write('offsetVersion: $offsetVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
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
    deviceLatitude,
    deviceLongitude,
    lensHeightM,
    depressionDeg,
    distanceM,
    magneticHeadingDeg,
    declinationDeg,
    trueHeadingDeg,
    convergenceDeg,
    gridHeadingDeg,
    offsetEpsg,
    compassQuality,
    headingErrorDeg,
    aimedAt,
    offsetStatus,
    offsetVersion,
  ]);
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
          other.updatedAt == this.updatedAt &&
          other.deviceLatitude == this.deviceLatitude &&
          other.deviceLongitude == this.deviceLongitude &&
          other.lensHeightM == this.lensHeightM &&
          other.depressionDeg == this.depressionDeg &&
          other.distanceM == this.distanceM &&
          other.magneticHeadingDeg == this.magneticHeadingDeg &&
          other.declinationDeg == this.declinationDeg &&
          other.trueHeadingDeg == this.trueHeadingDeg &&
          other.convergenceDeg == this.convergenceDeg &&
          other.gridHeadingDeg == this.gridHeadingDeg &&
          other.offsetEpsg == this.offsetEpsg &&
          other.compassQuality == this.compassQuality &&
          other.headingErrorDeg == this.headingErrorDeg &&
          other.aimedAt == this.aimedAt &&
          other.offsetStatus == this.offsetStatus &&
          other.offsetVersion == this.offsetVersion);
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
  final Value<double?> deviceLatitude;
  final Value<double?> deviceLongitude;
  final Value<double?> lensHeightM;
  final Value<double?> depressionDeg;
  final Value<double?> distanceM;
  final Value<double?> magneticHeadingDeg;
  final Value<double?> declinationDeg;
  final Value<double?> trueHeadingDeg;
  final Value<double?> convergenceDeg;
  final Value<double?> gridHeadingDeg;
  final Value<int?> offsetEpsg;
  final Value<String?> compassQuality;
  final Value<double?> headingErrorDeg;
  final Value<int?> aimedAt;
  final Value<String?> offsetStatus;
  final Value<String?> offsetVersion;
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
    this.deviceLatitude = const Value.absent(),
    this.deviceLongitude = const Value.absent(),
    this.lensHeightM = const Value.absent(),
    this.depressionDeg = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.magneticHeadingDeg = const Value.absent(),
    this.declinationDeg = const Value.absent(),
    this.trueHeadingDeg = const Value.absent(),
    this.convergenceDeg = const Value.absent(),
    this.gridHeadingDeg = const Value.absent(),
    this.offsetEpsg = const Value.absent(),
    this.compassQuality = const Value.absent(),
    this.headingErrorDeg = const Value.absent(),
    this.aimedAt = const Value.absent(),
    this.offsetStatus = const Value.absent(),
    this.offsetVersion = const Value.absent(),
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
    this.deviceLatitude = const Value.absent(),
    this.deviceLongitude = const Value.absent(),
    this.lensHeightM = const Value.absent(),
    this.depressionDeg = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.magneticHeadingDeg = const Value.absent(),
    this.declinationDeg = const Value.absent(),
    this.trueHeadingDeg = const Value.absent(),
    this.convergenceDeg = const Value.absent(),
    this.gridHeadingDeg = const Value.absent(),
    this.offsetEpsg = const Value.absent(),
    this.compassQuality = const Value.absent(),
    this.headingErrorDeg = const Value.absent(),
    this.aimedAt = const Value.absent(),
    this.offsetStatus = const Value.absent(),
    this.offsetVersion = const Value.absent(),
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
    Expression<double>? deviceLatitude,
    Expression<double>? deviceLongitude,
    Expression<double>? lensHeightM,
    Expression<double>? depressionDeg,
    Expression<double>? distanceM,
    Expression<double>? magneticHeadingDeg,
    Expression<double>? declinationDeg,
    Expression<double>? trueHeadingDeg,
    Expression<double>? convergenceDeg,
    Expression<double>? gridHeadingDeg,
    Expression<int>? offsetEpsg,
    Expression<String>? compassQuality,
    Expression<double>? headingErrorDeg,
    Expression<int>? aimedAt,
    Expression<String>? offsetStatus,
    Expression<String>? offsetVersion,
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
      if (deviceLatitude != null) 'device_latitude': deviceLatitude,
      if (deviceLongitude != null) 'device_longitude': deviceLongitude,
      if (lensHeightM != null) 'lens_height_m': lensHeightM,
      if (depressionDeg != null) 'depression_deg': depressionDeg,
      if (distanceM != null) 'distance_m': distanceM,
      if (magneticHeadingDeg != null)
        'magnetic_heading_deg': magneticHeadingDeg,
      if (declinationDeg != null) 'declination_deg': declinationDeg,
      if (trueHeadingDeg != null) 'true_heading_deg': trueHeadingDeg,
      if (convergenceDeg != null) 'convergence_deg': convergenceDeg,
      if (gridHeadingDeg != null) 'grid_heading_deg': gridHeadingDeg,
      if (offsetEpsg != null) 'offset_epsg': offsetEpsg,
      if (compassQuality != null) 'compass_quality': compassQuality,
      if (headingErrorDeg != null) 'heading_error_deg': headingErrorDeg,
      if (aimedAt != null) 'aimed_at': aimedAt,
      if (offsetStatus != null) 'offset_status': offsetStatus,
      if (offsetVersion != null) 'offset_version': offsetVersion,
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
    Value<double?>? deviceLatitude,
    Value<double?>? deviceLongitude,
    Value<double?>? lensHeightM,
    Value<double?>? depressionDeg,
    Value<double?>? distanceM,
    Value<double?>? magneticHeadingDeg,
    Value<double?>? declinationDeg,
    Value<double?>? trueHeadingDeg,
    Value<double?>? convergenceDeg,
    Value<double?>? gridHeadingDeg,
    Value<int?>? offsetEpsg,
    Value<String?>? compassQuality,
    Value<double?>? headingErrorDeg,
    Value<int?>? aimedAt,
    Value<String?>? offsetStatus,
    Value<String?>? offsetVersion,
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
      deviceLatitude: deviceLatitude ?? this.deviceLatitude,
      deviceLongitude: deviceLongitude ?? this.deviceLongitude,
      lensHeightM: lensHeightM ?? this.lensHeightM,
      depressionDeg: depressionDeg ?? this.depressionDeg,
      distanceM: distanceM ?? this.distanceM,
      magneticHeadingDeg: magneticHeadingDeg ?? this.magneticHeadingDeg,
      declinationDeg: declinationDeg ?? this.declinationDeg,
      trueHeadingDeg: trueHeadingDeg ?? this.trueHeadingDeg,
      convergenceDeg: convergenceDeg ?? this.convergenceDeg,
      gridHeadingDeg: gridHeadingDeg ?? this.gridHeadingDeg,
      offsetEpsg: offsetEpsg ?? this.offsetEpsg,
      compassQuality: compassQuality ?? this.compassQuality,
      headingErrorDeg: headingErrorDeg ?? this.headingErrorDeg,
      aimedAt: aimedAt ?? this.aimedAt,
      offsetStatus: offsetStatus ?? this.offsetStatus,
      offsetVersion: offsetVersion ?? this.offsetVersion,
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
    if (deviceLatitude.present) {
      map['device_latitude'] = Variable<double>(deviceLatitude.value);
    }
    if (deviceLongitude.present) {
      map['device_longitude'] = Variable<double>(deviceLongitude.value);
    }
    if (lensHeightM.present) {
      map['lens_height_m'] = Variable<double>(lensHeightM.value);
    }
    if (depressionDeg.present) {
      map['depression_deg'] = Variable<double>(depressionDeg.value);
    }
    if (distanceM.present) {
      map['distance_m'] = Variable<double>(distanceM.value);
    }
    if (magneticHeadingDeg.present) {
      map['magnetic_heading_deg'] = Variable<double>(magneticHeadingDeg.value);
    }
    if (declinationDeg.present) {
      map['declination_deg'] = Variable<double>(declinationDeg.value);
    }
    if (trueHeadingDeg.present) {
      map['true_heading_deg'] = Variable<double>(trueHeadingDeg.value);
    }
    if (convergenceDeg.present) {
      map['convergence_deg'] = Variable<double>(convergenceDeg.value);
    }
    if (gridHeadingDeg.present) {
      map['grid_heading_deg'] = Variable<double>(gridHeadingDeg.value);
    }
    if (offsetEpsg.present) {
      map['offset_epsg'] = Variable<int>(offsetEpsg.value);
    }
    if (compassQuality.present) {
      map['compass_quality'] = Variable<String>(compassQuality.value);
    }
    if (headingErrorDeg.present) {
      map['heading_error_deg'] = Variable<double>(headingErrorDeg.value);
    }
    if (aimedAt.present) {
      map['aimed_at'] = Variable<int>(aimedAt.value);
    }
    if (offsetStatus.present) {
      map['offset_status'] = Variable<String>(offsetStatus.value);
    }
    if (offsetVersion.present) {
      map['offset_version'] = Variable<String>(offsetVersion.value);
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
          ..write('deviceLatitude: $deviceLatitude, ')
          ..write('deviceLongitude: $deviceLongitude, ')
          ..write('lensHeightM: $lensHeightM, ')
          ..write('depressionDeg: $depressionDeg, ')
          ..write('distanceM: $distanceM, ')
          ..write('magneticHeadingDeg: $magneticHeadingDeg, ')
          ..write('declinationDeg: $declinationDeg, ')
          ..write('trueHeadingDeg: $trueHeadingDeg, ')
          ..write('convergenceDeg: $convergenceDeg, ')
          ..write('gridHeadingDeg: $gridHeadingDeg, ')
          ..write('offsetEpsg: $offsetEpsg, ')
          ..write('compassQuality: $compassQuality, ')
          ..write('headingErrorDeg: $headingErrorDeg, ')
          ..write('aimedAt: $aimedAt, ')
          ..write('offsetStatus: $offsetStatus, ')
          ..write('offsetVersion: $offsetVersion, ')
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
  static const VerificationMeta _sourceMethodMeta = const VerificationMeta(
    'sourceMethod',
  );
  late final GeneratedColumn<String> sourceMethod = GeneratedColumn<String>(
    'source_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (source_method IN (\'direct\', \'offset\'))',
  );
  static const VerificationMeta _sourceAccuracyMMeta = const VerificationMeta(
    'sourceAccuracyM',
  );
  late final GeneratedColumn<double> sourceAccuracyM = GeneratedColumn<double>(
    'source_accuracy_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (source_accuracy_m >= 0)',
  );
  static const VerificationMeta _sourceCapturedAtMeta = const VerificationMeta(
    'sourceCapturedAt',
  );
  late final GeneratedColumn<int> sourceCapturedAt = GeneratedColumn<int>(
    'source_captured_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (source_captured_at > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    parcelId,
    sequence,
    latitude,
    longitude,
    sourceType,
    sourcePhotoId,
    sourceMethod,
    sourceAccuracyM,
    sourceCapturedAt,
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
    if (data.containsKey('source_method')) {
      context.handle(
        _sourceMethodMeta,
        sourceMethod.isAcceptableOrUnknown(
          data['source_method']!,
          _sourceMethodMeta,
        ),
      );
    }
    if (data.containsKey('source_accuracy_m')) {
      context.handle(
        _sourceAccuracyMMeta,
        sourceAccuracyM.isAcceptableOrUnknown(
          data['source_accuracy_m']!,
          _sourceAccuracyMMeta,
        ),
      );
    }
    if (data.containsKey('source_captured_at')) {
      context.handle(
        _sourceCapturedAtMeta,
        sourceCapturedAt.isAcceptableOrUnknown(
          data['source_captured_at']!,
          _sourceCapturedAtMeta,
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
      sourceMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_method'],
      ),
      sourceAccuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}source_accuracy_m'],
      ),
      sourceCapturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_captured_at'],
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
    'CHECK ((source_type = \'photo\' AND source_method IS NOT NULL) OR (source_type = \'manual\' AND source_photo_id IS NULL AND source_method IS NULL AND source_accuracy_m IS NULL AND source_captured_at IS NULL))',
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

  /// Cara letak foto asalnya didapat, disalin saat sudut dibuat. Tetap ada
  /// setelah foto dihapus, supaya perkiraan tidak dikira hasil GPS.
  final String? sourceMethod;

  /// Akurasi mendatar posisi HP dalam meter, disalin saat sudut dibuat.
  /// Kosong berarti tidak diketahui, bukan nol. Tetap ada setelah foto dihapus.
  final double? sourceAccuracyM;

  /// Waktu memotret foto asal, dalam milidetik UTC sejak 1970.
  final int? sourceCapturedAt;
  const ParcelVertexRow({
    required this.parcelId,
    required this.sequence,
    required this.latitude,
    required this.longitude,
    required this.sourceType,
    this.sourcePhotoId,
    this.sourceMethod,
    this.sourceAccuracyM,
    this.sourceCapturedAt,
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
    if (!nullToAbsent || sourceMethod != null) {
      map['source_method'] = Variable<String>(sourceMethod);
    }
    if (!nullToAbsent || sourceAccuracyM != null) {
      map['source_accuracy_m'] = Variable<double>(sourceAccuracyM);
    }
    if (!nullToAbsent || sourceCapturedAt != null) {
      map['source_captured_at'] = Variable<int>(sourceCapturedAt);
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
      sourceMethod: sourceMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceMethod),
      sourceAccuracyM: sourceAccuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceAccuracyM),
      sourceCapturedAt: sourceCapturedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceCapturedAt),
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
      sourceMethod: serializer.fromJson<String?>(json['source_method']),
      sourceAccuracyM: serializer.fromJson<double?>(json['source_accuracy_m']),
      sourceCapturedAt: serializer.fromJson<int?>(json['source_captured_at']),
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
      'source_method': serializer.toJson<String?>(sourceMethod),
      'source_accuracy_m': serializer.toJson<double?>(sourceAccuracyM),
      'source_captured_at': serializer.toJson<int?>(sourceCapturedAt),
    };
  }

  ParcelVertexRow copyWith({
    String? parcelId,
    int? sequence,
    double? latitude,
    double? longitude,
    String? sourceType,
    Value<String?> sourcePhotoId = const Value.absent(),
    Value<String?> sourceMethod = const Value.absent(),
    Value<double?> sourceAccuracyM = const Value.absent(),
    Value<int?> sourceCapturedAt = const Value.absent(),
  }) => ParcelVertexRow(
    parcelId: parcelId ?? this.parcelId,
    sequence: sequence ?? this.sequence,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    sourceType: sourceType ?? this.sourceType,
    sourcePhotoId: sourcePhotoId.present
        ? sourcePhotoId.value
        : this.sourcePhotoId,
    sourceMethod: sourceMethod.present ? sourceMethod.value : this.sourceMethod,
    sourceAccuracyM: sourceAccuracyM.present
        ? sourceAccuracyM.value
        : this.sourceAccuracyM,
    sourceCapturedAt: sourceCapturedAt.present
        ? sourceCapturedAt.value
        : this.sourceCapturedAt,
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
      sourceMethod: data.sourceMethod.present
          ? data.sourceMethod.value
          : this.sourceMethod,
      sourceAccuracyM: data.sourceAccuracyM.present
          ? data.sourceAccuracyM.value
          : this.sourceAccuracyM,
      sourceCapturedAt: data.sourceCapturedAt.present
          ? data.sourceCapturedAt.value
          : this.sourceCapturedAt,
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
          ..write('sourcePhotoId: $sourcePhotoId, ')
          ..write('sourceMethod: $sourceMethod, ')
          ..write('sourceAccuracyM: $sourceAccuracyM, ')
          ..write('sourceCapturedAt: $sourceCapturedAt')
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
    sourceMethod,
    sourceAccuracyM,
    sourceCapturedAt,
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
          other.sourcePhotoId == this.sourcePhotoId &&
          other.sourceMethod == this.sourceMethod &&
          other.sourceAccuracyM == this.sourceAccuracyM &&
          other.sourceCapturedAt == this.sourceCapturedAt);
}

class ParcelVerticesCompanion extends UpdateCompanion<ParcelVertexRow> {
  final Value<String> parcelId;
  final Value<int> sequence;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String> sourceType;
  final Value<String?> sourcePhotoId;
  final Value<String?> sourceMethod;
  final Value<double?> sourceAccuracyM;
  final Value<int?> sourceCapturedAt;
  const ParcelVerticesCompanion({
    this.parcelId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourcePhotoId = const Value.absent(),
    this.sourceMethod = const Value.absent(),
    this.sourceAccuracyM = const Value.absent(),
    this.sourceCapturedAt = const Value.absent(),
  });
  ParcelVerticesCompanion.insert({
    required String parcelId,
    required int sequence,
    required double latitude,
    required double longitude,
    required String sourceType,
    this.sourcePhotoId = const Value.absent(),
    this.sourceMethod = const Value.absent(),
    this.sourceAccuracyM = const Value.absent(),
    this.sourceCapturedAt = const Value.absent(),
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
    Expression<String>? sourceMethod,
    Expression<double>? sourceAccuracyM,
    Expression<int>? sourceCapturedAt,
  }) {
    return RawValuesInsertable({
      if (parcelId != null) 'parcel_id': parcelId,
      if (sequence != null) 'sequence': sequence,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (sourceType != null) 'source_type': sourceType,
      if (sourcePhotoId != null) 'source_photo_id': sourcePhotoId,
      if (sourceMethod != null) 'source_method': sourceMethod,
      if (sourceAccuracyM != null) 'source_accuracy_m': sourceAccuracyM,
      if (sourceCapturedAt != null) 'source_captured_at': sourceCapturedAt,
    });
  }

  ParcelVerticesCompanion copyWith({
    Value<String>? parcelId,
    Value<int>? sequence,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<String>? sourceType,
    Value<String?>? sourcePhotoId,
    Value<String?>? sourceMethod,
    Value<double?>? sourceAccuracyM,
    Value<int?>? sourceCapturedAt,
  }) {
    return ParcelVerticesCompanion(
      parcelId: parcelId ?? this.parcelId,
      sequence: sequence ?? this.sequence,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      sourceType: sourceType ?? this.sourceType,
      sourcePhotoId: sourcePhotoId ?? this.sourcePhotoId,
      sourceMethod: sourceMethod ?? this.sourceMethod,
      sourceAccuracyM: sourceAccuracyM ?? this.sourceAccuracyM,
      sourceCapturedAt: sourceCapturedAt ?? this.sourceCapturedAt,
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
    if (sourceMethod.present) {
      map['source_method'] = Variable<String>(sourceMethod.value);
    }
    if (sourceAccuracyM.present) {
      map['source_accuracy_m'] = Variable<double>(sourceAccuracyM.value);
    }
    if (sourceCapturedAt.present) {
      map['source_captured_at'] = Variable<int>(sourceCapturedAt.value);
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
          ..write('sourcePhotoId: $sourcePhotoId, ')
          ..write('sourceMethod: $sourceMethod, ')
          ..write('sourceAccuracyM: $sourceAccuracyM, ')
          ..write('sourceCapturedAt: $sourceCapturedAt')
          ..write(')'))
        .toString();
  }
}

class ParcelPhotos extends Table with TableInfo<ParcelPhotos, ParcelPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ParcelPhotos(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _photoIdMeta = const VerificationMeta(
    'photoId',
  );
  late final GeneratedColumn<String> photoId = GeneratedColumn<String>(
    'photo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES photo_points(id) ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [parcelId, photoId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parcel_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParcelPhotoRow> instance, {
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
    if (data.containsKey('photo_id')) {
      context.handle(
        _photoIdMeta,
        photoId.isAcceptableOrUnknown(data['photo_id']!, _photoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_photoIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {parcelId, photoId};
  @override
  ParcelPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParcelPhotoRow(
      parcelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parcel_id'],
      )!,
      photoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_id'],
      )!,
    );
  }

  @override
  ParcelPhotos createAlias(String alias) {
    return ParcelPhotos(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (parcel_id, photo_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ParcelPhotoRow extends DataClass implements Insertable<ParcelPhotoRow> {
  /// Bidang yang didokumentasikan. Relasi ikut terhapus bersama bidangnya.
  final String parcelId;

  /// Titik foto yang ditautkan. Relasi ikut terhapus bersama titik fotonya.
  final String photoId;
  const ParcelPhotoRow({required this.parcelId, required this.photoId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['parcel_id'] = Variable<String>(parcelId);
    map['photo_id'] = Variable<String>(photoId);
    return map;
  }

  ParcelPhotosCompanion toCompanion(bool nullToAbsent) {
    return ParcelPhotosCompanion(
      parcelId: Value(parcelId),
      photoId: Value(photoId),
    );
  }

  factory ParcelPhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParcelPhotoRow(
      parcelId: serializer.fromJson<String>(json['parcel_id']),
      photoId: serializer.fromJson<String>(json['photo_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'parcel_id': serializer.toJson<String>(parcelId),
      'photo_id': serializer.toJson<String>(photoId),
    };
  }

  ParcelPhotoRow copyWith({String? parcelId, String? photoId}) =>
      ParcelPhotoRow(
        parcelId: parcelId ?? this.parcelId,
        photoId: photoId ?? this.photoId,
      );
  ParcelPhotoRow copyWithCompanion(ParcelPhotosCompanion data) {
    return ParcelPhotoRow(
      parcelId: data.parcelId.present ? data.parcelId.value : this.parcelId,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParcelPhotoRow(')
          ..write('parcelId: $parcelId, ')
          ..write('photoId: $photoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(parcelId, photoId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParcelPhotoRow &&
          other.parcelId == this.parcelId &&
          other.photoId == this.photoId);
}

class ParcelPhotosCompanion extends UpdateCompanion<ParcelPhotoRow> {
  final Value<String> parcelId;
  final Value<String> photoId;
  const ParcelPhotosCompanion({
    this.parcelId = const Value.absent(),
    this.photoId = const Value.absent(),
  });
  ParcelPhotosCompanion.insert({
    required String parcelId,
    required String photoId,
  }) : parcelId = Value(parcelId),
       photoId = Value(photoId);
  static Insertable<ParcelPhotoRow> custom({
    Expression<String>? parcelId,
    Expression<String>? photoId,
  }) {
    return RawValuesInsertable({
      if (parcelId != null) 'parcel_id': parcelId,
      if (photoId != null) 'photo_id': photoId,
    });
  }

  ParcelPhotosCompanion copyWith({
    Value<String>? parcelId,
    Value<String>? photoId,
  }) {
    return ParcelPhotosCompanion(
      parcelId: parcelId ?? this.parcelId,
      photoId: photoId ?? this.photoId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (parcelId.present) {
      map['parcel_id'] = Variable<String>(parcelId.value);
    }
    if (photoId.present) {
      map['photo_id'] = Variable<String>(photoId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParcelPhotosCompanion(')
          ..write('parcelId: $parcelId, ')
          ..write('photoId: $photoId')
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
  late final ParcelPhotos parcelPhotos = ParcelPhotos(this);
  late final Index ixParcelPhotosPhoto = Index(
    'ix_parcel_photos_photo',
    'CREATE INDEX IF NOT EXISTS ix_parcel_photos_photo ON parcel_photos (photo_id)',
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
    parcelPhotos,
    ixParcelPhotosPhoto,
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
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'parcels',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('parcel_photos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'photo_points',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('parcel_photos', kind: UpdateKind.delete)],
    ),
  ]);
}
