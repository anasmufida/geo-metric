import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/database/app_database.dart';
import 'package:geo_metric/core/database/daos/parcel_dao.dart';
import 'package:geo_metric/core/database/database_failure.dart';
import 'package:geo_metric/features/parcel/data/repositories/drift_parcel_repository.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

import '../../core/database/test_database.dart';
import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;
import 'generated/schema_v6.dart' as v6;

// Bidang buatan dengan angka yang mudah dikenali.
const parcelA = v1.ParcelsData(
  id: 'bidang-a',
  name: 'Kebun Uji',
  method: 'manual',
  epsg: 23834,
  areaM2: 9598.123456789,
  perimeterM: 399.987654321,
  calcVersion: 'tm3-grid-null-1',
  createdAt: 1000,
  updatedAt: 2000,
);
const parcelB = v1.ParcelsData(
  id: 'bidang-b',
  name: 'Kebun Uji',
  method: 'photo',
  epsg: 23845,
  areaM2: 1.5,
  perimeterM: 5.5,
  calcVersion: 'versi-lama',
  createdAt: 3000,
  updatedAt: 3000,
);

// Sudut ditulis acak, supaya urutannya terbukti berasal dari nomor.
const vertices = [
  v1.ParcelVerticesData(
    parcelId: 'bidang-a',
    sequence: 2,
    latitude: -7.700723123456789,
    longitude: 110.351088987654321,
  ),
  v1.ParcelVerticesData(
    parcelId: 'bidang-a',
    sequence: 0,
    latitude: -7.7,
    longitude: 110.35,
  ),
  v1.ParcelVerticesData(
    parcelId: 'bidang-a',
    sequence: 1,
    latitude: -7.7,
    longitude: 110.351088,
  ),
];

// Titik foto buatan di database versi 2.
const photo = v2.PhotoPointsData(
  id: 'foto-a',
  number: 7,
  name: 'Patok',
  method: 'direct',
  latitude: -7.123456789012345,
  longitude: 110.98765432109876,
  accuracyM: 3.4,
  fixSource: 'stream',
  fixedAt: 900,
  capturedAt: 1000,
  fileName: 'foto-a.jpg',
  widthPx: 1920,
  heightPx: 2560,
  createdAt: 1100,
  updatedAt: 1200,
);

// Kolom estimasi yang wajib kosong untuk foto lama.
const noOffset = {
  'deviceLatitude': null,
  'deviceLongitude': null,
  'lensHeightM': null,
  'depressionDeg': null,
  'distanceM': null,
  'magneticHeadingDeg': null,
  'declinationDeg': null,
  'trueHeadingDeg': null,
  'convergenceDeg': null,
  'gridHeadingDeg': null,
  'offsetEpsg': null,
  'compassQuality': null,
  'headingErrorDeg': null,
  'aimedAt': null,
  'offsetStatus': null,
  'offsetVersion': null,
};

// Sudut versi 5 dengan tiga keadaan asal.
const v5Vertices = [
  v5.ParcelVerticesData(
    parcelId: 'bidang-a',
    sequence: 0,
    latitude: -7.123456789012345,
    longitude: 110.98765432109876,
    sourceType: 'photo',
    sourcePhotoId: 'foto-a',
    sourceAccuracyM: 3.4,
    sourceCapturedAt: 1000,
  ),
  v5.ParcelVerticesData(
    parcelId: 'bidang-a',
    sequence: 1,
    latitude: -7.7,
    longitude: 110.351088,
    sourceType: 'photo',
    sourceAccuracyM: 5.1,
    sourceCapturedAt: 1100,
  ),
  v5.ParcelVerticesData(
    parcelId: 'bidang-a',
    sequence: 2,
    latitude: -7.700723123456789,
    longitude: 110.351088987654321,
    sourceType: 'manual',
  ),
];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final verifier = SchemaVerifier(GeneratedHelper());

  for (final from in [1, 2, 3, 4, 5]) {
    test('versi $from menjadi versi 6 dengan bentuk yang tepat', () async {
      final schema = await verifier.schemaAt(from);
      final database = AppDatabase(schema.newConnection());
      addTearDown(database.close);
      await verifier.migrateAndValidate(database, 6);
    });
  }

  test('pemasangan baru sama dengan hasil pembaruan', () async {
    final database = openMemoryDatabase();
    await verifier.migrateAndValidate(database, 6);
    await database.validateDatabaseSchema();
  });

  // Sudut versi 1 dan 2 setelah diperbarui: angkanya sama, asalnya manual, tanpa foto.
  Future<void> expectSameParcels(v6.DatabaseAtV6 database) async {
    final parcels = await (database.select(
      database.parcels,
    )..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
    expect(
      [for (final row in parcels) row.toJson()],
      [parcelA.toJson(), parcelB.toJson()],
    );
    final corners = await (database.select(
      database.parcelVertices,
    )..orderBy([(row) => OrderingTerm.asc(row.sequence)])).get();
    final expected = [...vertices]
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    expect(
      [for (final row in corners) row.toJson()],
      [
        for (final row in expected)
          {
            ...row.toJson(),
            'sourceType': 'manual',
            'sourcePhotoId': null,
            'sourceMethod': null,
            'sourceAccuracyM': null,
            'sourceCapturedAt': null,
          },
      ],
    );
    expect(
      await database.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
    // Bidang lama tidak pernah ditautkan ke foto secara diam-diam.
    expect(await count(database, 'parcel_photos'), 0);
  }

  test(
    'versi 1 ke 6: data bidang tidak berubah sedikit pun',
    () => verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 6,
      createOld: v1.DatabaseAtV1.new,
      createNew: v6.DatabaseAtV6.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, old) {
        batch.insertAll(old.parcels, [parcelA, parcelB]);
        batch.insertAll(old.parcelVertices, vertices);
      },
      validateItems: (database) async {
        await expectSameParcels(database);
        expect(await count(database, 'photo_points'), 0);
      },
    ),
  );

  test(
    'versi 2 ke 6: bidang dan titik foto tidak berubah sedikit pun',
    () => verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 6,
      createOld: v2.DatabaseAtV2.new,
      createNew: v6.DatabaseAtV6.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, old) {
        for (final row in [parcelA, parcelB]) {
          batch.insert(old.parcels, v2.ParcelsData.fromJson(row.toJson()));
        }
        for (final row in vertices) {
          batch.insert(
            old.parcelVertices,
            v2.ParcelVerticesData.fromJson(row.toJson()),
          );
        }
        batch.insert(old.photoPoints, photo);
      },
      validateItems: (database) async {
        await expectSameParcels(database);
        final photos = await database.select(database.photoPoints).get();
        expect(photos.single.toJson(), {...photo.toJson(), ...noOffset});
      },
    ),
  );

  // Bidang versi 3 dengan sudut manual, sudut foto, dan sudut yang fotonya
  // sudah dihapus. Fotonya juga berada tepat di sudut bidang.
  const mixedVertices = [
    v3.ParcelVerticesData(
      parcelId: 'bidang-a',
      sequence: 0,
      latitude: -7.123456789012345,
      longitude: 110.98765432109876,
      sourceType: 'photo',
      sourcePhotoId: 'foto-a',
    ),
    v3.ParcelVerticesData(
      parcelId: 'bidang-a',
      sequence: 1,
      latitude: -7.7,
      longitude: 110.351088,
      sourceType: 'photo',
    ),
    v3.ParcelVerticesData(
      parcelId: 'bidang-a',
      sequence: 2,
      latitude: -7.700723123456789,
      longitude: 110.351088987654321,
      sourceType: 'manual',
    ),
  ];

  test(
    'versi 3 ke 6: bidang, asal sudut, dan foto tidak berubah',
    () => verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 6,
      createOld: v3.DatabaseAtV3.new,
      createNew: v6.DatabaseAtV6.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, old) {
        batch
          ..insert(old.photoPoints, v3.PhotoPointsData.fromJson(photo.toJson()))
          ..insert(old.parcels, v3.ParcelsData.fromJson(parcelA.toJson()))
          ..insertAll(old.parcelVertices, mixedVertices);
      },
      validateItems: (database) async {
        final parcels = await database.select(database.parcels).get();
        expect(parcels.single.toJson(), parcelA.toJson());
        final photos = await database.select(database.photoPoints).get();
        expect(photos.single.toJson(), {...photo.toJson(), ...noOffset});
        final corners = await (database.select(
          database.parcelVertices,
        )..orderBy([(row) => OrderingTerm.asc(row.sequence)])).get();
        expect(
          [for (final row in corners) row.toJson()],
          [
            for (final row in mixedVertices)
              {
                ...row.toJson(),
                // Semua foto sampai versi 5 adalah GPS langsung.
                'sourceMethod': row.sourceType == 'photo' ? 'direct' : null,
                // Hanya sudut yang fotonya masih ada dan letaknya sama.
                'sourceAccuracyM': row.sequence == 0 ? 3.4 : null,
                'sourceCapturedAt': row.sequence == 0 ? 1000 : null,
              },
          ],
        );
        // Foto di sudut bidang pun tidak otomatis menjadi dokumentasi.
        expect(await count(database, 'parcel_photos'), 0);
      },
    ),
  );

  test('langkah versi 4 gagal: berkas versi 3 kembali utuh', () async {
    final file = temporaryDatabaseFile();
    final old = v3.DatabaseAtV3(NativeDatabase(file));
    await old
        .into(old.photoPoints)
        .insert(v3.PhotoPointsData.fromJson(photo.toJson()));
    await old
        .into(old.parcels)
        .insert(v3.ParcelsData.fromJson(parcelA.toJson()));
    for (final row in mixedVertices) {
      await old.into(old.parcelVertices).insert(row);
    }
    await old.close();
    // Indeks dibuat setelah tabelnya, jadi kegagalannya di tengah langkah.
    raw.sqlite3.open(file.path)
      ..execute('CREATE TABLE ix_parcel_photos_photo (isi TEXT)')
      ..close();
    final database = AppDatabase(NativeDatabase(file));
    await expectLater(count(database, 'parcels'), throwsA(anything));
    await database.close();
    final check = raw.sqlite3.open(file.path);
    expect(check.userVersion, 3);
    expect(
      check.select("SELECT 1 FROM sqlite_schema WHERE name = 'parcel_photos'"),
      isEmpty,
    );
    expect(check.select('SELECT * FROM parcel_vertices'), hasLength(3));
    // Setelah penghalangnya hilang, pembaruan berikutnya berhasil.
    check
      ..execute('DROP TABLE ix_parcel_photos_photo')
      ..close();
    final retried = AppDatabase(NativeDatabase(file));
    addTearDown(retried.close);
    expect(await count(retried, 'parcel_vertices'), 3);
    expect(await count(retried, 'parcel_photos'), 0);
  });

  // Bidang versi 4 dengan empat keadaan asal sudut dan satu dokumentasi.
  const v4Vertices = [
    // Fotonya masih ada dan letaknya sama persis.
    v4.ParcelVerticesData(
      parcelId: 'bidang-a',
      sequence: 0,
      latitude: -7.123456789012345,
      longitude: 110.98765432109876,
      sourceType: 'photo',
      sourcePhotoId: 'foto-a',
    ),
    // Fotonya masih ada, tetapi letaknya berbeda pada digit terakhir.
    v4.ParcelVerticesData(
      parcelId: 'bidang-a',
      sequence: 1,
      latitude: -7.123456789012346,
      longitude: 110.98765432109876,
      sourceType: 'photo',
      sourcePhotoId: 'foto-b',
    ),
    // Fotonya sudah dihapus.
    v4.ParcelVerticesData(
      parcelId: 'bidang-a',
      sequence: 2,
      latitude: -7.7,
      longitude: 110.351088,
      sourceType: 'photo',
    ),
    // Ditandai di peta, kebetulan tepat di letak foto.
    v4.ParcelVerticesData(
      parcelId: 'bidang-a',
      sequence: 3,
      latitude: -7.123456789012345,
      longitude: 110.98765432109876,
      sourceType: 'manual',
    ),
  ];

  // Mengisi database versi 4 dengan data di atas.
  Future<void> fillV4(v4.DatabaseAtV4 old) async {
    await old
        .into(old.photoPoints)
        .insert(v4.PhotoPointsData.fromJson(photo.toJson()));
    // Foto kedua di letak yang sama dengan foto pertama.
    await old
        .into(old.photoPoints)
        .insert(
          v4.PhotoPointsData.fromJson({
            ...photo.toJson(),
            'id': 'foto-b',
            'number': 8,
            'fileName': 'foto-b.jpg',
          }),
        );
    await old
        .into(old.parcels)
        .insert(v4.ParcelsData.fromJson(parcelA.toJson()));
    for (final row in v4Vertices) {
      await old.into(old.parcelVertices).insert(row);
    }
    await old
        .into(old.parcelPhotos)
        .insert(
          const v4.ParcelPhotosData(parcelId: 'bidang-a', photoId: 'foto-a'),
        );
  }

  test('versi 4 ke 6: hanya keterangan yang terbukti yang diisi', () async {
    final file = temporaryDatabaseFile();
    final old = v4.DatabaseAtV4(NativeDatabase(file));
    await fillV4(old);
    await old.close();
    final database = AppDatabase(NativeDatabase(file));
    addTearDown(database.close);
    final rows = await (database.select(
      database.parcelVertices,
    )..orderBy([(row) => OrderingTerm.asc(row.sequence)])).get();
    expect(
      [
        for (final row in rows)
          (
            row.latitude,
            row.longitude,
            row.sourceType,
            row.sourcePhotoId,
            row.sourceAccuracyM,
            row.sourceCapturedAt,
          ),
      ],
      [
        for (final row in v4Vertices)
          (
            row.latitude,
            row.longitude,
            row.sourceType,
            row.sourcePhotoId,
            row.sequence == 0 ? 3.4 : null,
            row.sequence == 0 ? 1000 : null,
          ),
      ],
    );
    final parcel = await database.select(database.parcels).getSingle();
    expect(parcel.areaM2, parcelA.areaM2);
    expect(parcel.perimeterM, parcelA.perimeterM);
    expect((parcel.createdAt, parcel.updatedAt), (1000, 2000));
    // Tautan dokumentasi tidak ikut terhapus saat tabel sudut disusun ulang.
    expect(await count(database, 'parcel_photos'), 1);
    expect(
      await database.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
    // Menghapus foto hanya melepas rujukannya.
    await database.customStatement('DELETE FROM photo_points');
    final first = await (database.select(
      database.parcelVertices,
    )..where((row) => row.sequence.equals(0))).getSingle();
    expect(first.sourcePhotoId, isNull);
    expect((first.sourceAccuracyM, first.sourceCapturedAt), (3.4, 1000));
  });

  test('langkah versi 5 gagal: berkas versi 4 kembali utuh', () async {
    final file = temporaryDatabaseFile();
    final old = v4.DatabaseAtV4(NativeDatabase(file));
    await fillV4(old);
    await old.close();
    // Rujukan rusak baru ketahuan setelah tabelnya selesai disusun ulang.
    raw.sqlite3.open(file.path)
      ..execute('PRAGMA foreign_keys = OFF')
      ..execute(
        "INSERT INTO parcel_vertices VALUES ('hilang', 0, 0, 0, 'manual', NULL)",
      )
      ..close();
    final database = AppDatabase(NativeDatabase(file));
    Object? failure;
    try {
      await count(database, 'parcels');
    } catch (error) {
      failure = DatabaseFailure.from(error);
    }
    await database.close();
    expect(failure, DatabaseFailure.corrupt);
    final check = raw.sqlite3.open(file.path);
    expect(check.userVersion, 4);
    expect(
      check
          .select('PRAGMA table_info(parcel_vertices)')
          .map((row) => row['name']),
      isNot(contains('source_accuracy_m')),
    );
    expect(check.select('SELECT * FROM parcel_vertices'), hasLength(5));
    expect(check.select('SELECT * FROM parcel_photos'), hasLength(1));
    // Setelah barisnya diperbaiki, pembaruan berikutnya berhasil.
    check
      ..execute("DELETE FROM parcel_vertices WHERE parcel_id = 'hilang'")
      ..close();
    final retried = AppDatabase(NativeDatabase(file));
    addTearDown(retried.close);
    expect(await count(retried, 'parcel_vertices'), 4);
  });

  // Mengisi database versi 5: sudut foto, sudut yang fotonya sudah dihapus,
  // sudut manual, dan satu dokumentasi.
  Future<void> fillV5(v5.DatabaseAtV5 old) async {
    await old
        .into(old.photoPoints)
        .insert(v5.PhotoPointsData.fromJson(photo.toJson()));
    await old
        .into(old.parcels)
        .insert(v5.ParcelsData.fromJson(parcelA.toJson()));
    for (final row in v5Vertices) {
      await old.into(old.parcelVertices).insert(row);
    }
    await old
        .into(old.parcelPhotos)
        .insert(
          const v5.ParcelPhotosData(parcelId: 'bidang-a', photoId: 'foto-a'),
        );
  }

  test('versi 5 ke 6: foto lama tetap GPS langsung', () async {
    final file = temporaryDatabaseFile();
    final old = v5.DatabaseAtV5(NativeDatabase(file));
    await fillV5(old);
    await old.close();
    final database = AppDatabase(NativeDatabase(file));
    addTearDown(database.close);
    final photos = await database.select(database.photoPoints).get();
    final stored = photos.single.toJson();
    expect(stored['method'], 'direct');
    expect(stored.values.whereType<Object>().length, photo.toJson().length);
    final rows = await (database.select(
      database.parcelVertices,
    )..orderBy([(row) => OrderingTerm.asc(row.sequence)])).get();
    expect(
      [for (final row in rows) row.sourceMethod],
      ['direct', 'direct', null],
    );
    expect(
      [
        for (final row in rows)
          (
            row.latitude,
            row.longitude,
            row.sourcePhotoId,
            row.sourceAccuracyM,
            row.sourceCapturedAt,
          ),
      ],
      [
        for (final row in v5Vertices)
          (
            row.latitude,
            row.longitude,
            row.sourcePhotoId,
            row.sourceAccuracyM,
            row.sourceCapturedAt,
          ),
      ],
    );
    final parcel = await database.select(database.parcels).getSingle();
    expect(parcel.areaM2, parcelA.areaM2);
    expect(await count(database, 'parcel_photos'), 1);
    expect(
      await database.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
    // Relasi yang disusun ulang masih bekerja.
    await database.customStatement('DELETE FROM photo_points');
    expect(await count(database, 'parcel_photos'), 0);
    final first = await (database.select(
      database.parcelVertices,
    )..where((row) => row.sequence.equals(0))).getSingle();
    expect((first.sourcePhotoId, first.sourceMethod), (null, 'direct'));
  });

  test('langkah versi 6 gagal: berkas versi 5 kembali utuh', () async {
    final file = temporaryDatabaseFile();
    final old = v5.DatabaseAtV5(NativeDatabase(file));
    await fillV5(old);
    await old.close();
    raw.sqlite3.open(file.path)
      ..execute('PRAGMA foreign_keys = OFF')
      ..execute("INSERT INTO parcel_photos VALUES ('hilang', 'foto-a')")
      ..close();
    final database = AppDatabase(NativeDatabase(file));
    Object? failure;
    try {
      await count(database, 'parcels');
    } catch (error) {
      failure = DatabaseFailure.from(error);
    }
    await database.close();
    expect(failure, DatabaseFailure.corrupt);
    final check = raw.sqlite3.open(file.path);
    expect(check.userVersion, 5);
    expect(
      check.select('PRAGMA table_info(photo_points)').map((row) => row['name']),
      isNot(contains('offset_version')),
    );
    expect(check.select('SELECT * FROM parcel_vertices'), hasLength(3));
    check
      ..execute("DELETE FROM parcel_photos WHERE parcel_id = 'hilang'")
      ..close();
    final retried = AppDatabase(NativeDatabase(file));
    addTearDown(retried.close);
    expect(await count(retried, 'photo_points'), 1);
  });

  // Berkas versi 1 di folder sementara, seperti milik pengguna lama.
  Future<File> oldFile() async {
    final file = temporaryDatabaseFile();
    final old = v1.DatabaseAtV1(NativeDatabase(file));
    await old.into(old.parcels).insert(parcelA);
    for (final vertex in vertices) {
      await old.into(old.parcelVertices).insert(vertex);
    }
    await old.close();
    return file;
  }

  test('berkas lama tetap terbaca aplikasi setelah diperbarui', () async {
    final file = await oldFile();
    var database = AppDatabase(NativeDatabase(file));
    final parcel = (await DriftParcelRepository(
      database,
    ).watchAll().first).single;
    expect(parcel.summary.id, 'bidang-a');
    expect(parcel.summary.measurement.area, 9598.123456789);
    expect(parcel.vertices.last.latitude, -7.700723123456789);
    // Relasi dan aturan lama masih bekerja.
    await expectLater(
      database.customStatement("UPDATE parcels SET area_m2 = 0"),
      throwsA(anything),
    );
    await ParcelDao(database).deleteParcelById('bidang-a');
    expect(await count(database, 'parcel_vertices'), 0);
    await database.close();
    // Pembukaan kedua tidak menjalankan pembaruan lagi.
    database = AppDatabase(NativeDatabase(file));
    expect(await count(database, 'photo_points'), 0);
    await database.close();
  });

  test('pembaruan yang gagal mengembalikan berkas ke versi 1', () async {
    final file = await oldFile();
    // Nama indeks yang sudah dipakai tabel membuat langkah kedua gagal.
    raw.sqlite3.open(file.path)
      ..execute('CREATE TABLE ix_photo_points_captured (isi TEXT)')
      ..close();
    final database = AppDatabase(NativeDatabase(file));
    await expectLater(count(database, 'parcels'), throwsA(anything));
    await database.close();
    final check = raw.sqlite3.open(file.path);
    addTearDown(check.close);
    expect(check.userVersion, 1);
    final tables = check
        .select("SELECT name FROM sqlite_schema WHERE type = 'table'")
        .map((row) => row['name']);
    expect(tables, isNot(contains('photo_points')));
    expect(
      check.select('SELECT name FROM parcels').single['name'],
      'Kebun Uji',
    );
    expect(check.select('SELECT * FROM parcel_vertices'), hasLength(3));
  });

  test('langkah terakhir gagal: berkas versi 2 kembali utuh', () async {
    final file = temporaryDatabaseFile();
    final old = v2.DatabaseAtV2(NativeDatabase(file));
    await old
        .into(old.parcels)
        .insert(v2.ParcelsData.fromJson(parcelA.toJson()));
    for (final row in vertices) {
      await old
          .into(old.parcelVertices)
          .insert(v2.ParcelVerticesData.fromJson(row.toJson()));
    }
    await old.into(old.photoPoints).insert(photo);
    await old.close();
    // Indeks dibuat setelah tabel sudut disusun ulang.
    raw.sqlite3.open(file.path)
      ..execute('CREATE TABLE ix_parcel_vertices_photo (isi TEXT)')
      ..close();
    final database = AppDatabase(NativeDatabase(file));
    await expectLater(count(database, 'parcels'), throwsA(anything));
    await database.close();
    final check = raw.sqlite3.open(file.path);
    addTearDown(check.close);
    expect(check.userVersion, 2);
    final columns = check
        .select('PRAGMA table_info(parcel_vertices)')
        .map((row) => row['name']);
    expect(columns, ['parcel_id', 'sequence', 'latitude', 'longitude']);
    expect(check.select('SELECT * FROM parcel_vertices'), hasLength(3));
    expect(check.select('SELECT * FROM photo_points'), hasLength(1));
  });

  test('sudut tanpa bidang membatalkan pembaruan', () async {
    final file = await oldFile();
    raw.sqlite3.open(file.path)
      ..execute('PRAGMA foreign_keys = OFF')
      ..execute("INSERT INTO parcel_vertices VALUES ('hilang', 0, 0, 0)")
      ..close();
    final database = AppDatabase(NativeDatabase(file));
    Object? failure;
    try {
      await count(database, 'parcels');
    } catch (error) {
      failure = DatabaseFailure.from(error);
    }
    await database.close();
    expect(failure, DatabaseFailure.corrupt);
    final check = raw.sqlite3.open(file.path);
    addTearDown(check.close);
    expect(check.userVersion, 1);
    expect(check.select('SELECT * FROM parcel_vertices'), hasLength(4));
  });

  test('berkas dari versi yang lebih baru tidak disentuh', () async {
    final file = await oldFile();
    raw.sqlite3.open(file.path)
      ..userVersion = 7
      ..close();
    final before = file.readAsBytesSync();
    final database = AppDatabase(NativeDatabase(file));
    Object? failure;
    try {
      await count(database, 'parcels');
    } catch (error) {
      failure = DatabaseFailure.from(error);
    }
    await database.close();
    expect(failure, DatabaseFailure.newerVersion);
    expect(file.readAsBytesSync(), before);
  });
}
