import 'dart:io';

import 'package:drift/drift.dart';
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

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final verifier = SchemaVerifier(GeneratedHelper());

  for (final from in [1, 2]) {
    test('versi $from menjadi versi 3 dengan bentuk yang tepat', () async {
      final schema = await verifier.schemaAt(from);
      final database = AppDatabase(schema.newConnection());
      addTearDown(database.close);
      await verifier.migrateAndValidate(database, 3);
    });
  }

  test('pemasangan baru sama dengan hasil pembaruan', () async {
    final database = openMemoryDatabase();
    await verifier.migrateAndValidate(database, 3);
    await database.validateDatabaseSchema();
  });

  // Sudut lama setelah versi 3: angkanya sama, asalnya manual, tanpa foto.
  Future<void> expectSameParcels(v3.DatabaseAtV3 database) async {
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
          {...row.toJson(), 'sourceType': 'manual', 'sourcePhotoId': null},
      ],
    );
    expect(
      await database.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  }

  test(
    'versi 1 ke 3: data bidang tidak berubah sedikit pun',
    () => verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 3,
      createOld: v1.DatabaseAtV1.new,
      createNew: v3.DatabaseAtV3.new,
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
    'versi 2 ke 3: bidang dan titik foto tidak berubah sedikit pun',
    () => verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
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
        expect(photos.single.toJson(), photo.toJson());
      },
    ),
  );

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
      ..userVersion = 4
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
