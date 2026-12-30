import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/database/app_database.dart';
import 'package:geo_metric/core/platform/photo_storage/photo_storage.dart';
import 'package:geo_metric/features/geotag/data/repositories/stored_photo_repository.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_failure.dart';
import 'package:geo_metric/features/parcel/data/repositories/drift_parcel_repository.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_failure.dart';
import 'package:geo_metric/features/parcel/domain/models/new_parcel.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_corner.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_method.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';

import '../../core/database/test_database.dart';
import '../../core/platform/photo_storage/memory_photo_storage.dart';
import '../geotag/sample_photos.dart';
import 'photo_corners.dart';
import 'saved_parcels.dart';

void main() {
  late AppDatabase database;
  late MemoryPhotoStorage storage;
  late DriftParcelRepository parcels;
  late StoredPhotoRepository photos;

  // Menyimpan empat titik foto di sudut persegi.
  Future<void> addPhotos(StoredPhotoRepository target) async {
    for (final (index, position) in photoCorners.indexed) {
      await target.save(
        newPhoto(
          index + 1,
          fix: deviceFix(
            latitude: position.latitude,
            longitude: position.longitude,
          ),
        ),
        sampleImage,
      );
    }
  }

  setUp(() async {
    database = openMemoryDatabase();
    storage = MemoryPhotoStorage();
    parcels = DriftParcelRepository(database);
    photos = StoredPhotoRepository(database, storage);
    await addPhotos(photos);
  });

  Future<Parcel?> read(String id) => parcels.watchById(id).first;
  List<String?> idsOf(Parcel parcel) => [
    for (final corner in parcel.corners) (corner.source as PhotoSource).photoId,
  ];

  // Semua angka bidang, untuk dibandingkan sebelum dan sesudah.
  Object numbersOf(Parcel parcel) => (
    parcel.summary.measurement.area,
    parcel.summary.measurement.perimeter,
    parcel.summary.measurement.zone,
    parcel.summary.updatedAt,
    parcel.vertices.join(';'),
  );

  group('estimasi objek', () {
    test('sudut memakai letak objek dan tetap dikenali', () async {
      final photo = newEstimate(9);
      final saved = await photos.save(photo, sampleImage);
      await parcels.save(
        NewParcel(
          id: 'estimasi',
          name: 'Kebun Estimasi',
          method: ParcelMethod.photo,
          corners: [
            ParcelCorner(
              position: saved.position,
              source: PhotoSource(
                saved.id,
                method: saved.method,
                accuracy: saved.accuracy,
                capturedAt: saved.capturedAt,
              ),
            ),
            for (final corner in photoParcel().corners.sublist(1)) corner,
          ],
        ),
      );
      final before = (await read('estimasi'))!;
      expect(before.vertices.first, photo.estimate!.target);
      expect(before.vertices.first, isNot(photo.fix.position));
      final area = before.summary.measurement.area;
      // Setelah fotonya dihapus, sudutnya tidak dikira hasil GPS.
      await photos.delete(saved.id);
      final after = (await read('estimasi'))!;
      final source = after.corners.first.source as PhotoSource;
      expect((source.photoId, source.isEstimate), (null, true));
      expect((after.corners[1].source as PhotoSource).isEstimate, isFalse);
      expect(after.vertices.first, photo.estimate!.target);
      expect(after.summary.measurement.area, area);
    });
  });

  group('menyimpan', () {
    test('urutan, letak, asal, dan ukuran kembali persis sama', () async {
      final parcel = photoParcel(numbers: [3, 4, 1, 2]);
      await parcels.save(parcel);
      final saved = (await read('a'))!;
      expect(saved.summary.method, ParcelMethod.photo);
      expect(idsOf(saved), [3, 4, 1, 2].map(photoId));
      expect(saved.vertices, [cornerC, cornerD, cornerA, cornerB]);
      expect(saved.summary.measurement.area, parcel.measurement.area);
      expect(saved.summary.measurement.area, closeTo(9600, 1e-4));
      // Titik foto tidak digandakan.
      expect(await count(database, 'photo_points'), 4);
      expect(storage.files, hasLength(4));
    });

    test('satu foto boleh dipakai beberapa bidang', () async {
      await parcels.save(photoParcel());
      await parcels.save(photoParcel(id: 'b', numbers: [1, 2, 3]));
      expect(await count(database, 'parcel_vertices'), 7);
    });

    test('foto yang sudah dihapus menggagalkan seluruh bidang', () async {
      final parcel = photoParcel();
      await photos.delete(photoId(3));
      await expectLater(
        parcels.save(parcel),
        throwsA(ParcelFailure.sourceDeleted),
      );
      expect(await count(database, 'parcels'), 0);
      expect(await count(database, 'parcel_vertices'), 0);
    });

    test('foto dihapus bersamaan: gagal utuh atau tersimpan utuh', () async {
      Object? failure;
      await Future.wait([
        photos.delete(photoId(2)),
        parcels.save(photoParcel()).catchError((Object e) {
          failure = e;
        }),
      ]);
      expect(await count(database, 'photo_points'), 3);
      final saved = await read('a');
      if (saved == null) {
        expect(failure, ParcelFailure.sourceDeleted);
        expect(await count(database, 'parcel_vertices'), 0);
      } else {
        expect(idsOf(saved), [photoId(1), null, photoId(3), photoId(4)]);
      }
    });

    test('gagal di sudut ketiga, lalu berhasil diulang', () async {
      await failOn(
        database,
        'INSERT ON main.parcel_vertices',
        when: 'NEW.sequence = 2',
      );
      await expectLater(
        parcels.save(photoParcel()),
        throwsA(isA<ParcelFailure>()),
      );
      expect(await count(database, 'parcels'), 0);
      expect(await count(database, 'parcel_vertices'), 0);
      await stopFailing(database);
      await parcels.save(photoParcel());
      await parcels.save(photoParcel());
      expect(await count(database, 'parcels'), 1);
      expect(await count(database, 'parcel_vertices'), 4);
    });

    test('mengulang setelah berhasil tetap aman walau foto dihapus', () async {
      await parcels.save(photoParcel());
      await photos.delete(photoId(1));
      await parcels.save(photoParcel());
      expect(idsOf((await read('a'))!).first, isNull);
    });
  });

  group('menghapus titik foto', () {
    test('bidang tetap sama, hanya rujukannya yang kosong', () async {
      await parcels.save(photoParcel());
      await parcels.save(photoParcel(id: 'b', numbers: [2, 3, 4]));
      await parcels.save(newParcel(id: 'c'));
      final before = [for (final id in 'abc'.split('')) (await read(id))!];
      await photos.delete(photoId(2));
      final after = [for (final id in 'abc'.split('')) (await read(id))!];
      expect(after.map(numbersOf), before.map(numbersOf));
      expect(idsOf(after[0]), [photoId(1), null, photoId(3), photoId(4)]);
      expect(idsOf(after[1]), [null, photoId(3), photoId(4)]);
      // Asalnya tetap foto, tidak berubah menjadi manual.
      final types = await database
          .customSelect(
            'SELECT source_type FROM parcel_vertices '
            "WHERE parcel_id = 'a' ORDER BY sequence",
          )
          .map((row) => row.read<String>('source_type'))
          .get();
      expect(types, ['photo', 'photo', 'photo', 'photo']);
      expect(after[2].corners.first.source, const ManualSource());
      expect(
        await database.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    });

    test('semua foto dihapus, bidang masih utuh', () async {
      await parcels.save(photoParcel());
      final before = numbersOf((await read('a'))!);
      for (var number = 1; number <= 4; number++) {
        await photos.delete(photoId(number));
      }
      final after = (await read('a'))!;
      expect(numbersOf(after), before);
      expect(idsOf(after), everyElement(isNull));
      expect(storage.files, isEmpty);
    });

    test('pemantau bidang diberi tahu', () async {
      await parcels.save(photoParcel());
      final seen = <int>[];
      final listener = parcels
          .watchById('a')
          .listen(
            (parcel) =>
                seen.add(idsOf(parcel!).where((id) => id == null).length),
          );
      addTearDown(listener.cancel);
      await pumpEventQueue();
      await photos.delete(photoId(4));
      await pumpEventQueue();
      expect(seen, [0, 1]);
    });

    test('gagal menghapus: foto, berkas, dan rujukan tetap', () async {
      await parcels.save(photoParcel());
      await failOn(database, 'DELETE ON main.photo_points');
      await expectLater(
        photos.delete(photoId(1)),
        throwsA(isA<PhotoFailure>()),
      );
      expect(idsOf((await read('a'))!), [1, 2, 3, 4].map(photoId));
      expect(
        storage.files.keys,
        contains((photoFileNameOf(1), PhotoPlace.kept)),
      );
    });

    test('mengganti nama foto tidak menyentuh bidang', () async {
      await parcels.save(photoParcel());
      final before = (await read('a'))!;
      await photos.rename(photoId(1), 'Patok baru');
      final after = (await read('a'))!;
      expect(numbersOf(after), numbersOf(before));
      expect(idsOf(after), idsOf(before));
    });
  });

  test('menghapus bidang tidak menyentuh foto dan bidang lain', () async {
    await parcels.save(photoParcel());
    await parcels.save(photoParcel(id: 'b', numbers: [1, 2, 3]));
    await parcels.delete('a');
    expect(await count(database, 'photo_points'), 4);
    expect(storage.files, hasLength(4));
    expect(idsOf((await read('b'))!), [1, 2, 3].map(photoId));
  });

  test('asal yang tidak sesuai dilaporkan, bukan ditebak', () async {
    await parcels.save(photoParcel());
    await database.customStatement(
      "UPDATE parcel_vertices SET source_type = 'manual', "
      'source_photo_id = NULL, source_method = NULL, '
      'source_accuracy_m = NULL, '
      'source_captured_at = NULL WHERE sequence = 1',
    );
    await expectLater(read('a'), throwsA(ParcelFailure.damaged));
  });

  test('asal tetap ada setelah database ditutup dan dibuka', () async {
    final file = temporaryDatabaseFile();
    final first = AppDatabase(NativeDatabase(file));
    final firstPhotos = StoredPhotoRepository(first, MemoryPhotoStorage());
    await addPhotos(firstPhotos);
    await DriftParcelRepository(first).save(photoParcel());
    await firstPhotos.delete(photoId(1));
    await first.close();
    final second = AppDatabase(NativeDatabase(file));
    addTearDown(second.close);
    final saved = await DriftParcelRepository(second).watchById('a').first;
    expect(idsOf(saved!), [null, photoId(2), photoId(3), photoId(4)]);
    expect(saved.vertices, photoCorners);
  });
}

// Nama berkas foto contoh.
String photoFileNameOf(int number) => '${photoId(number)}.jpg';
