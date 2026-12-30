import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/database/app_database.dart';
import 'package:geo_metric/core/platform/photo_storage/photo_storage.dart';
import 'package:geo_metric/features/geotag/data/repositories/stored_photo_repository.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_failure.dart';
import 'package:geo_metric/features/parcel/data/repositories/drift_parcel_repository.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_failure.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_method.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';

import '../../core/database/test_database.dart';
import '../../core/platform/photo_storage/memory_photo_storage.dart';
import '../geotag/sample_photos.dart';
import 'grid_fixture.dart';

void main() {
  late AppDatabase database;
  late MemoryPhotoStorage storage;
  late DriftParcelRepository parcels;
  late StoredPhotoRepository photos;

  // Menyimpan kelima foto contoh.
  Future<void> addPhotos(StoredPhotoRepository target) async {
    for (final (index, position) in gridPhotos.indexed) {
      await target.save(photoAt(index + 1, position), sampleImage);
    }
  }

  setUp(() async {
    database = openMemoryDatabase();
    storage = MemoryPhotoStorage();
    parcels = DriftParcelRepository(database);
    photos = StoredPhotoRepository(database, storage);
    await addPhotos(photos);
  });

  // Nomor foto dokumentasi menurut urutan yang tampil.
  Future<List<int>> linked([String id = 'a']) async => [
    for (final photo in await parcels.watchDocumentation(id).first)
      photo.number,
  ];

  // Semua isi bidang, untuk dibandingkan sebelum dan sesudah.
  Future<Object> contentOf(String id) async {
    final parcel = (await parcels.watchById(id).first)!;
    return (
      parcel.summary.name,
      parcel.summary.measurement.area,
      parcel.summary.measurement.perimeter,
      parcel.summary.updatedAt,
      parcel.vertices.join(';'),
    );
  }

  Future<List<VertexSource>> sourcesOf(String id) async => [
    for (final corner in (await parcels.watchById(id).first)!.corners)
      corner.source,
  ];

  Set<String> ids(Iterable<int> numbers) => numbers.map(photoId).toSet();

  group('bidang baru', () {
    test('bidang, sudut, dan dokumentasi tersimpan bersama', () async {
      await parcels.save(documentedParcel(photos: {1, 4, 5}, sources: {0: 4}));
      // Urutannya dari foto terbaru.
      expect(await linked(), [5, 4, 1]);
      final parcel = (await parcels.watchById('a').first)!;
      expect(parcel.summary.method, ParcelMethod.manual);
      expect(parcel.summary.vertexCount, 4);
      expect(await sourcesOf('a'), [
        sourceOf(4),
        const ManualSource(),
        const ManualSource(),
        const ManualSource(),
      ]);
      // Berkas foto tidak digandakan.
      expect(storage.files, hasLength(5));
    });

    test('asal sudut dan dokumentasi tidak saling menentukan', () async {
      await parcels.save(documentedParcel(photos: {1}, sources: {0: 4}));
      expect(await linked(), [1]);
      await parcels.save(documentedParcel(id: 'b', sources: {0: 4}));
      expect(await linked('b'), isEmpty);
    });

    test('foto pilihan yang dihapus membatalkan semuanya', () async {
      final parcel = documentedParcel(photos: {1, 5});
      await photos.delete(photoId(5));
      await expectLater(
        parcels.save(parcel),
        throwsA(ParcelFailure.documentationDeleted),
      );
      for (final table in ['parcels', 'parcel_vertices', 'parcel_photos']) {
        expect(await count(database, table), 0);
      }
    });

    test('foto asal yang dihapus dilaporkan berbeda', () async {
      final parcel = documentedParcel(photos: {1}, sources: {0: 4});
      await photos.delete(photoId(4));
      await expectLater(
        parcels.save(parcel),
        throwsA(ParcelFailure.sourceDeleted),
      );
    });

    test('gagal di relasi kedua, lalu berhasil diulang sekali', () async {
      await failOn(
        database,
        'INSERT ON main.parcel_photos',
        when: "NEW.photo_id = '${photoId(5)}'",
      );
      final parcel = documentedParcel(photos: {1, 5});
      await expectLater(parcels.save(parcel), throwsA(isA<ParcelFailure>()));
      for (final table in ['parcels', 'parcel_vertices', 'parcel_photos']) {
        expect(await count(database, table), 0);
      }
      await stopFailing(database);
      await parcels.save(parcel);
      await parcels.save(parcel);
      expect(await count(database, 'parcels'), 1);
      expect(await linked(), [5, 1]);
    });
  });

  group('bidang tersimpan', () {
    setUp(() => parcels.save(documentedParcel(photos: {1})));

    test('menambah foto tidak mengubah bidang', () async {
      final before = await contentOf('a');
      await parcels.addDocumentation('a', ids([4, 5]));
      expect(await linked(), [5, 4, 1]);
      expect(await contentOf('a'), before);
    });

    test('menambah lagi atau bersamaan tidak menggandakan', () async {
      await Future.wait([
        parcels.addDocumentation('a', ids([1, 5])),
        parcels.addDocumentation('a', ids([1, 5])),
      ]);
      await parcels.addDocumentation('a', ids([5]));
      expect(await linked(), [5, 1]);
    });

    test('satu foto yang hilang membatalkan semua tambahan', () async {
      await photos.delete(photoId(5));
      await expectLater(
        parcels.addDocumentation('a', ids([4, 5])),
        throwsA(ParcelFailure.documentationDeleted),
      );
      expect(await linked(), [1]);
    });

    test('bidang yang sudah dihapus dilaporkan', () async {
      await parcels.delete('a');
      await expectLater(
        parcels.addDocumentation('a', ids([4])),
        throwsA(ParcelFailure.notFound),
      );
      expect(await count(database, 'parcel_photos'), 0);
    });

    test('gagal di tengah tidak menyisakan relasi', () async {
      await failOn(
        database,
        'INSERT ON main.parcel_photos',
        when: "NEW.photo_id = '${photoId(5)}'",
      );
      await expectLater(
        parcels.addDocumentation('a', ids([4, 5])),
        throwsA(isA<ParcelFailure>()),
      );
      expect(await linked(), [1]);
    });

    test('melepas hanya menghapus relasinya', () async {
      await parcels.save(documentedParcel(id: 'b', photos: {1}));
      final before = await contentOf('a');
      await parcels.removeDocumentation('a', photoId(1));
      expect(await linked(), isEmpty);
      expect(await linked('b'), [1]);
      expect(await contentOf('a'), before);
      expect(await count(database, 'photo_points'), 5);
      expect(storage.files, hasLength(5));
      // Aman diulang.
      await parcels.removeDocumentation('a', photoId(1));
    });

    test('gagal melepas: relasi tetap ada', () async {
      await failOn(database, 'DELETE ON main.parcel_photos');
      await expectLater(
        parcels.removeDocumentation('a', photoId(1)),
        throwsA(isA<ParcelFailure>()),
      );
      expect(await linked(), [1]);
    });

    test('melepas dokumentasi tidak menyentuh asal sudut', () async {
      await parcels.save(
        documentedParcel(id: 'b', photos: {4}, sources: {0: 4}),
      );
      await parcels.removeDocumentation('b', photoId(4));
      expect((await sourcesOf('b')).first, sourceOf(4));
    });
  });

  group('menghapus', () {
    // Foto 4 menjadi asal sudut sekaligus dokumentasi dua bidang.
    setUp(() async {
      await parcels.save(documentedParcel(photos: {1, 4}, sources: {0: 4}));
      await parcels.save(
        documentedParcel(id: 'b', photos: {4}, sources: {0: 4}),
      );
    });

    test('titik foto: relasi hilang, asal kosong, bidang tetap', () async {
      final before = [await contentOf('a'), await contentOf('b')];
      await photos.delete(photoId(4));
      expect(await linked(), [1]);
      expect(await linked('b'), isEmpty);
      expect([await contentOf('a'), await contentOf('b')], before);
      expect(
        (await sourcesOf('a')).first,
        PhotoSource(
          null,
          accuracy: 3.4,
          capturedAt: sampleTime.add(const Duration(minutes: 4)),
        ),
      );
      expect(storage.files, hasLength(4));
      expect(
        await database.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    });

    test('bidang: foto, berkas, dan bidang lain tetap', () async {
      await parcels.delete('a');
      expect(await count(database, 'parcel_photos'), 1);
      expect(await linked('b'), [4]);
      expect(await count(database, 'photo_points'), 5);
      expect(storage.files, hasLength(5));
    });

    test('gagal menghapus foto: relasi dan berkas kembali utuh', () async {
      await failOn(database, 'DELETE ON main.photo_points');
      await expectLater(
        photos.delete(photoId(4)),
        throwsA(isA<PhotoFailure>()),
      );
      expect(await linked(), [4, 1]);
      expect((await sourcesOf('a')).first, sourceOf(4));
      expect(
        storage.files.keys,
        contains(('${photoId(4)}.jpg', PhotoPlace.kept)),
      );
    });
  });

  test('pemantau diberi tahu saat tambah, ganti nama, lepas, hapus', () async {
    await parcels.save(documentedParcel(photos: {1}));
    final seen = <List<String>>[];
    final listener = parcels
        .watchDocumentation('a')
        .listen((all) => seen.add([for (final photo in all) photo.name]));
    addTearDown(listener.cancel);
    await pumpEventQueue();
    for (final change in <Future<void> Function()>[
      () => parcels.addDocumentation('a', ids([5])),
      () => photos.rename(photoId(1), 'Patok utara'),
      () => parcels.removeDocumentation('a', photoId(5)),
      () => photos.delete(photoId(1)),
    ]) {
      await change();
      await pumpEventQueue();
    }
    expect(seen, [
      ['Titik foto 1'],
      ['Titik foto 5', 'Titik foto 1'],
      ['Titik foto 5', 'Patok utara'],
      ['Patok utara'],
      <String>[],
    ]);
  });

  test('perubahan dokumentasi tidak memicu daftar bidang di Peta', () async {
    await parcels.save(documentedParcel());
    var reads = 0;
    final listener = parcels.watchAll().listen((_) => reads++);
    addTearDown(listener.cancel);
    await pumpEventQueue();
    await parcels.addDocumentation('a', ids([1, 5]));
    await parcels.removeDocumentation('a', photoId(1));
    await pumpEventQueue();
    expect(reads, 1);
  });

  test('relasi tetap ada setelah database ditutup dan dibuka', () async {
    final file = temporaryDatabaseFile();
    final first = AppDatabase(NativeDatabase(file));
    await addPhotos(StoredPhotoRepository(first, MemoryPhotoStorage()));
    await DriftParcelRepository(
      first,
    ).save(documentedParcel(photos: {1, 5}, sources: {0: 4}));
    await first.close();
    final second = AppDatabase(NativeDatabase(file));
    addTearDown(second.close);
    final reopened = DriftParcelRepository(second);
    final found = await reopened.watchDocumentation('a').first;
    expect([for (final photo in found) photo.number], [5, 1]);
    final parcel = (await reopened.watchById('a').first)!;
    expect(parcel.corners.first.source, sourceOf(4));
    expect(parcel.vertices, gridParcel);
  });
}
