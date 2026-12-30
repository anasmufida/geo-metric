import 'dart:io';

import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/database/app_database.dart';
import 'package:geo_metric/core/database/daos/parcel_dao.dart';
import 'package:geo_metric/core/database/database_connection.dart';
import 'package:geo_metric/core/database/database_failure.dart';
import 'package:sqlite3/sqlite3.dart';

import 'test_database.dart';

// Baris bidang yang sah, dengan satu nilai yang bisa diganti.
String parcelSql([Map<String, String> changes = const {}]) {
  final values = {
    'id': "'a'",
    'name': "'Kebun'",
    'method': "'manual'",
    'epsg': '23835',
    'area_m2': '9600.0',
    'perimeter_m': '400.0',
    'calc_version': "'uji-1'",
    'created_at': '1000',
    'updated_at': '1000',
    ...changes,
  };
  return 'INSERT INTO parcels (${values.keys.join(', ')}) '
      'VALUES (${values.values.join(', ')})';
}

// Baris sudut untuk bidang di atas.
String vertexSql(
  Object sequence, {
  String parcel = "'a'",
  Object latitude = -7.7,
  Object longitude = 110.35,
  Object source = "'manual'",
  Object photo = 'NULL',
  Object? method,
  Object accuracy = 'NULL',
  Object capturedAt = 'NULL',
}) =>
    'INSERT INTO parcel_vertices VALUES '
    '($parcel, $sequence, $latitude, $longitude, $source, $photo, '
    // Tanpa pilihan, sudut foto dianggap GPS langsung.
    '${method ?? (source == "'photo'" ? "'direct'" : 'NULL')}, '
    '$accuracy, $capturedAt)';

// Kode hasil SQLite yang diharapkan dari perintah yang ditolak.
Matcher rejectedWith(int code) => throwsA(
  isA<SqliteException>().having((e) => e.extendedResultCode, 'kode', code),
);

void main() {
  group('pembukaan pertama', () {
    late AppDatabase database;
    setUp(() => database = openMemoryDatabase());

    test('membuat tabel, indeks, dan nomor versi', () async {
      final names = await database
          .customSelect(
            'SELECT name FROM sqlite_schema '
            "WHERE name NOT LIKE 'sqlite_%' ORDER BY name",
          )
          .map((row) => row.read<String>('name'))
          .get();
      expect(names, [
        'ix_parcel_photos_photo',
        'ix_parcel_vertices_photo',
        'ix_parcels_created',
        'ix_photo_points_captured',
        'parcel_photos',
        'parcel_vertices',
        'parcels',
        'photo_points',
      ]);
      final version = await database
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.read<int>('user_version'), 6);
      expect(database.schemaVersion, 6);
    });

    test('isi berkas skema sama dengan tabel di kode', () async {
      await database.validateDatabaseSchema();
    });

    test('pemeriksaan relasi menyala', () async {
      final row = await database
          .customSelect('PRAGMA foreign_keys')
          .getSingle();
      expect(row.read<int>('foreign_keys'), 1);
    });

    test('daftar terbaru memakai indeks, tanpa mengurutkan ulang', () async {
      final plan = await database
          .customSelect(
            'EXPLAIN QUERY PLAN SELECT * FROM parcels '
            'ORDER BY created_at DESC, id DESC',
          )
          .map((row) => row.read<String>('detail'))
          .get();
      expect(plan.join(), contains('ix_parcels_created'));
      expect(plan.join(), isNot(contains('TEMP B-TREE')));
    });
  });

  group('aturan tabel', () {
    late AppDatabase database;
    setUp(() => database = openMemoryDatabase());

    test('baris yang sah diterima', () async {
      await database.customStatement(parcelSql());
      await database.customStatement(vertexSql(0));
      expect(await count(database, 'parcels'), 1);
      expect(await count(database, 'parcel_vertices'), 1);
    });

    const check = 275;
    for (final MapEntry(key: name, value: changes) in {
      'nama kosong': {'name': "''"},
      'nama hanya spasi': {'name': "'   '"},
      'identitas kosong': {'id': "''"},
      'cara tidak dikenal': {'method': "'gps'"},
      'EPSG sebelum zona pertama': {'epsg': '23829'},
      'EPSG setelah zona terakhir': {'epsg': '23846'},
      'luas nol': {'area_m2': '0.0'},
      'luas negatif': {'area_m2': '-1.0'},
      'keliling nol': {'perimeter_m': '0.0'},
      'versi rumus kosong': {'calc_version': "''"},
      'waktu dibuat nol': {'created_at': '0'},
      'waktu ubah lebih awal': {'updated_at': '999'},
    }.entries) {
      test('$name ditolak', () {
        expect(
          database.customStatement(parcelSql(changes)),
          rejectedWith(check),
        );
      });
    }

    test('nilai kosong dan jenis yang salah ditolak', () async {
      await expectLater(
        database.customStatement(parcelSql({'name': 'NULL'})),
        rejectedWith(1299),
      );
      await expectLater(
        database.customStatement(parcelSql({'area_m2': "'luas'"})),
        rejectedWith(3091),
      );
    });

    test('identitas dan nomor sudut tidak boleh ganda', () async {
      await database.customStatement(parcelSql());
      await expectLater(
        database.customStatement(parcelSql()),
        rejectedWith(1555),
      );
      await database.customStatement(vertexSql(0));
      await expectLater(
        database.customStatement(vertexSql(0)),
        rejectedWith(1555),
      );
    });

    test('nama yang sama diperbolehkan', () async {
      await database.customStatement(parcelSql());
      await database.customStatement(parcelSql({'id': "'b'"}));
      expect(await count(database, 'parcels'), 2);
    });

    test('sudut wajib punya bidang dan letak yang mungkin', () async {
      await expectLater(
        database.customStatement(vertexSql(0)),
        rejectedWith(787),
      );
      await database.customStatement(parcelSql());
      for (final sql in [
        vertexSql(-1),
        vertexSql(0, latitude: 90.1),
        vertexSql(0, longitude: -180.1),
      ]) {
        await expectLater(database.customStatement(sql), rejectedWith(check));
      }
      expect(await count(database, 'parcel_vertices'), 0);
    });

    test('asal sudut wajib diisi dan harus dikenal', () async {
      await database.customStatement(parcelSql());
      await expectLater(
        database.customStatement(
          'INSERT INTO parcel_vertices '
          "(parcel_id, sequence, latitude, longitude) VALUES ('a', 0, 0, 0)",
        ),
        rejectedWith(1299),
      );
      await expectLater(
        database.customStatement(vertexSql(0, source: "'gps'")),
        rejectedWith(check),
      );
      // Foto yang tidak ada tidak bisa menjadi asal.
      await expectLater(
        database.customStatement(vertexSql(0, source: "'photo'", photo: "'x'")),
        rejectedWith(787),
      );
      // Sudut dari foto yang sudah dihapus tetap sah.
      await database.customStatement(vertexSql(0, source: "'photo'"));
    });

    test('sudut manual tidak boleh menunjuk titik foto', () async {
      await database.customStatement(parcelSql());
      await expectLater(
        database.customStatement(vertexSql(0, photo: "'x'")),
        rejectedWith(check),
      );
    });

    test(
      'cara letak wajib untuk sudut foto dan dilarang untuk manual',
      () async {
        await database.customStatement(parcelSql());
        for (final sql in [
          vertexSql(0, method: "'direct'"),
          vertexSql(0, source: "'photo'", method: 'NULL'),
          vertexSql(0, source: "'photo'", method: "'lain'"),
        ]) {
          await expectLater(
            database.customStatement(sql),
            rejectedWith(check),
            reason: sql,
          );
        }
        await database.customStatement(
          vertexSql(0, source: "'photo'", method: "'offset'"),
        );
      },
    );

    test('sudut manual tidak boleh punya akurasi atau waktu foto', () async {
      await database.customStatement(parcelSql());
      for (final sql in [
        vertexSql(0, accuracy: 3.4),
        vertexSql(0, capturedAt: 1000),
        // Akurasi negatif dan waktu nol juga bukan nilai yang sah.
        vertexSql(0, source: "'photo'", accuracy: -1),
        vertexSql(0, source: "'photo'", capturedAt: 0),
      ]) {
        await expectLater(
          database.customStatement(sql),
          rejectedWith(check),
          reason: sql,
        );
      }
      // Keduanya boleh kosong satu per satu.
      await database.customStatement(
        vertexSql(0, source: "'photo'", accuracy: 3.4),
      );
    });

    test('pencarian sudut menurut foto memakai indeks', () async {
      final plan = await database
          .customSelect(
            'EXPLAIN QUERY PLAN SELECT * FROM parcel_vertices '
            "WHERE source_photo_id = 'x'",
          )
          .map((row) => row.read<String>('detail'))
          .get();
      expect(plan.join(), contains('ix_parcel_vertices_photo'));
    });

    test('relasi foto wajib menunjuk bidang dan foto yang ada', () async {
      await database.customStatement(parcelSql());
      for (final values in ["'a', 'x'", "'x', 'a'"]) {
        await expectLater(
          database.customStatement(
            'INSERT INTO parcel_photos VALUES ($values)',
          ),
          rejectedWith(787),
        );
      }
      await expectLater(
        database.customStatement(
          "INSERT INTO parcel_photos VALUES ('a', NULL)",
        ),
        rejectedWith(1299),
      );
      expect(await count(database, 'parcel_photos'), 0);
    });

    test('pencarian relasi dari dua arah memakai indeks', () async {
      Future<String> planOf(String column) async {
        final plan = await database
            .customSelect(
              'EXPLAIN QUERY PLAN SELECT * FROM parcel_photos '
              "WHERE $column = 'x'",
            )
            .map((row) => row.read<String>('detail'))
            .get();
        return plan.join();
      }

      expect(await planOf('parcel_id'), contains('PRIMARY KEY'));
      expect(await planOf('photo_id'), contains('ix_parcel_photos_photo'));
    });

    test('menghapus bidang hanya menghapus sudutnya sendiri', () async {
      for (final id in ["'a'", "'b'"]) {
        await database.customStatement(parcelSql({'id': id}));
        for (var i = 0; i < 3; i++) {
          await database.customStatement(vertexSql(i, parcel: id));
        }
      }
      expect(await ParcelDao(database).deleteParcelById('a'), 1);
      expect(await count(database, 'parcels'), 1);
      expect(await count(database, 'parcel_vertices'), 3);
    });
  });

  group('berkas', () {
    test('data tetap ada setelah ditutup dan dibuka lagi', () async {
      final file = temporaryDatabaseFile();
      final first = AppDatabase(NativeDatabase(file));
      await first.customStatement(parcelSql());
      await first.customStatement(vertexSql(0, latitude: -7.123456789012345));
      await first.close();

      final second = AppDatabase(NativeDatabase(file));
      addTearDown(second.close);
      final vertex = await second.select(second.parcelVertices).getSingle();
      expect(vertex.latitude, -7.123456789012345);
      // Pemeriksaan relasi dinyalakan lagi di sambungan baru.
      await expectLater(
        second.customStatement(vertexSql(0, parcel: "'lain'")),
        rejectedWith(787),
      );
      final integrity = await second
          .customSelect('PRAGMA integrity_check')
          .getSingle();
      expect(integrity.read<String>('integrity_check'), 'ok');
      expect(
        await second.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    });

    // Membuka berkas lewat jalur yang sama dengan aplikasi.
    Future<DatabaseFailure?> failureOf(File file) async {
      final database = AppDatabase(openDatabaseFile(() async => file));
      try {
        await count(database, 'parcels');
        return null;
      } catch (error) {
        return DatabaseFailure.from(error);
      } finally {
        await database.close();
      }
    }

    test('berkas baru dibuka di isolate terpisah', () async {
      final file = temporaryDatabaseFile();
      expect(await failureOf(file), isNull);
      expect(file.existsSync(), isTrue);
    });

    for (final (version, expected) in [
      (7, DatabaseFailure.newerVersion),
      (-1, DatabaseFailure.migrationMissing),
    ]) {
      test('versi $version ditolak tanpa mengubah isinya', () async {
        final file = temporaryDatabaseFile();
        sqlite3.open(file.path)
          ..execute('CREATE TABLE lama (isi TEXT)')
          ..execute("INSERT INTO lama VALUES ('penting')")
          ..userVersion = version
          ..close();
        expect(await failureOf(file), expected);
        final raw = sqlite3.open(file.path);
        addTearDown(raw.close);
        expect(raw.userVersion, version);
        expect(raw.select('SELECT isi FROM lama').single['isi'], 'penting');
      });
    }

    test('berkas rusak dilaporkan dan tidak dihapus', () async {
      final file = temporaryDatabaseFile();
      final content = List.filled(4096, 65);
      file.writeAsBytesSync(content);
      expect(await failureOf(file), DatabaseFailure.corrupt);
      expect(file.readAsBytesSync(), content);
    });

    test('lokasi yang tidak bisa dibuka dilaporkan', () async {
      // Nama berkasnya sudah dipakai sebagai folder.
      final folder = Directory(temporaryDatabaseFile().path)..createSync();
      expect(await failureOf(File(folder.path)), DatabaseFailure.unavailable);
    });

    test('berkas yang dikunci proses lain dilaporkan', () async {
      final file = temporaryDatabaseFile();
      expect(await failureOf(file), isNull);
      final other = sqlite3.open(file.path)..execute('BEGIN EXCLUSIVE');
      addTearDown(other.close);
      expect(await failureOf(file), DatabaseFailure.busy);
    });

    test('ruang yang habis membatalkan seluruh penyimpanan', () async {
      final database = openMemoryDatabase();
      final pages = await database
          .customSelect('PRAGMA page_count')
          .getSingle();
      // Batasi berkas pada ukurannya sekarang, seperti HP yang penuh.
      await database
          .customSelect(
            'PRAGMA max_page_count = ${pages.read<int>('page_count')}',
          )
          .get();
      final parcel = ParcelRow(
        id: 'a',
        name: 'Kebun',
        method: 'manual',
        epsg: 23835,
        areaM2: 1,
        perimeterM: 1,
        calcVersion: 'uji-1',
        createdAt: 1,
        updatedAt: 1,
      );
      final vertices = [
        for (var i = 0; i < 2000; i++)
          ParcelVertexRow(
            parcelId: 'a',
            sequence: i,
            latitude: 0,
            longitude: 0,
            sourceType: 'manual',
          ),
      ];
      Object? error;
      try {
        await ParcelDao(database).insertParcel(parcel, vertices);
      } catch (caught) {
        error = caught;
      }
      expect(
        DatabaseFailure.from(error!),
        DatabaseFailure.storageFull,
        reason: '${error.runtimeType}',
      );
      expect(await count(database, 'parcels'), 0);
      expect(await count(database, 'parcel_vertices'), 0);
      // Setelah ada ruang, sambungan yang sama bisa menyimpan lagi.
      await database.customSelect('PRAGMA max_page_count = 100000').get();
      await ParcelDao(database).insertParcel(parcel, vertices);
      expect(await count(database, 'parcel_vertices'), 2000);
    });
  });

  test('kesalahan yang tidak dikenal menjadi unavailable', () {
    expect(DatabaseFailure.from(StateError('x')), DatabaseFailure.unavailable);
    expect(
      DatabaseFailure.from(
        SqliteException(extendedResultCode: 266, message: 'baca'),
      ),
      DatabaseFailure.unavailable,
    );
  });
}
