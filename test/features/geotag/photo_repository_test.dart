import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/database/app_database.dart';
import 'package:geo_metric/core/platform/photo_storage/file_photo_storage.dart';
import 'package:geo_metric/core/platform/photo_storage/photo_storage.dart';
import 'package:geo_metric/core/platform/photo_storage/photo_storage_failure.dart';
import 'package:geo_metric/features/geotag/data/repositories/stored_photo_repository.dart';
import 'package:geo_metric/features/geotag/domain/models/device_fix.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_failure.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_method.dart';
import 'package:geo_metric/features/parcel/data/repositories/drift_parcel_repository.dart';

import '../../core/database/test_database.dart';
import '../../core/platform/photo_storage/memory_photo_storage.dart';
import '../parcel/saved_parcels.dart';
import 'sample_photos.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase database;
  late MemoryPhotoStorage storage;
  late StoredPhotoRepository repository;
  late DateTime now;
  String nameOf(int number) => '${photoId(number)}.jpg';

  setUp(() {
    now = sampleTime;
    database = openMemoryDatabase();
    storage = MemoryPhotoStorage()..clock = () => now;
    repository = StoredPhotoRepository(database, storage, clock: () => now);
  });

  group('menyimpan', () {
    test('semua data kembali persis sama', () async {
      final saved = await repository.save(newPhoto(1), sampleImage);
      expect(saved.id, photoId(1));
      expect((saved.number, saved.name), (1, 'Titik foto 1'));
      expect(saved.method, PhotoMethod.direct);
      expect(saved.position.latitude, -7.700723123456);
      expect(saved.position.longitude, 110.351088654321);
      expect(saved.accuracy, 3.4);
      expect(saved.fixSource, FixSource.stream);
      expect(saved.capturedAt, newPhoto(1).capturedAt);
      expect(saved.capturedAt.isUtc, isTrue);
      expect(saved.fixLag, const Duration(minutes: 1, milliseconds: 800));
      expect((saved.width, saved.height), (1920, 2560));
      expect(saved.fileName, nameOf(1));
      expect(storage.namesIn(PhotoPlace.kept), {nameOf(1)});
      expect(storage.namesIn(PhotoPlace.staged), isEmpty);
    });

    test('catatan estimasi kembali persis sama', () async {
      final photo = newEstimate(1, headingError: 7.5);
      final saved = await repository.save(photo, sampleImage);
      final expected = photo.estimate!;
      final offset = saved.offset!;
      expect(saved.method, PhotoMethod.offset);
      // Letak titik adalah objek, sedangkan akurasinya milik HP.
      expect(saved.position, expected.target);
      expect(offset.device, photo.fix.position);
      expect(saved.accuracy, 3.4);
      expect(
        (
          offset.height,
          offset.depression,
          offset.distance,
          offset.magneticHeading,
          offset.declination,
          offset.trueHeading,
          offset.convergence,
          offset.gridHeading,
          offset.zone,
          offset.quality,
          offset.headingError,
          offset.aimedAt,
          offset.hasWarning,
          offset.version,
        ),
        (
          expected.offset.height,
          expected.offset.depression,
          expected.offset.distance,
          expected.offset.magneticHeading,
          expected.offset.declination,
          expected.offset.trueHeading,
          expected.offset.convergence,
          expected.offset.gridHeading,
          expected.offset.zone,
          expected.offset.quality,
          7.5,
          expected.offset.aimedAt,
          false,
          expected.offset.version,
        ),
      );
      // Mengganti nama tidak menyentuh catatan perhitungan.
      await repository.rename(saved.id, 'Patok');
      final renamed = (await repository.watchAll().first).single;
      expect(renamed.offset!.distance, offset.distance);
      expect(renamed.position, saved.position);
    });

    test('foto langsung tidak punya catatan estimasi', () async {
      final saved = await repository.save(newPhoto(1), sampleImage);
      expect(saved.offset, isNull);
    });

    test('mengulang identitas yang sama tidak menggandakan titik', () async {
      final first = await repository.save(newPhoto(1), sampleImage);
      final again = await repository.save(newPhoto(1), sampleImage);
      expect(again.number, first.number);
      expect(await count(database, 'photo_points'), 1);
    });

    test('dua penyimpanan bersamaan untuk foto yang sama ditolak', () async {
      final first = repository.save(newPhoto(1), sampleImage);
      await expectLater(
        repository.save(newPhoto(1), sampleImage),
        throwsA(PhotoFailure.storageBusy),
      );
      await first;
      expect(await count(database, 'photo_points'), 1);
    });

    test('nomor titik lain tidak berubah setelah satu dihapus', () async {
      for (var i = 1; i <= 3; i++) {
        await repository.save(newPhoto(i), sampleImage);
      }
      await repository.delete(photoId(1));
      await repository.save(newPhoto(4), sampleImage);
      final photos = await repository.watchAll().first;
      // Urutan dari foto terbaru.
      expect([for (final photo in photos) photo.number], [4, 3, 2]);
    });

    for (final step in ['stage', 'promote']) {
      test('gagal di langkah $step tidak meninggalkan apa pun', () async {
        storage.failures[step] = PhotoStorageFailure.full;
        await expectLater(
          repository.save(newPhoto(1), sampleImage),
          throwsA(PhotoFailure.storageFull),
        );
        expect(await count(database, 'photo_points'), 0);
        expect(storage.files, isEmpty);
        // Percobaan ulang dengan identitas yang sama berhasil.
        storage.failures.clear();
        await repository.save(newPhoto(1), sampleImage);
        expect(await count(database, 'photo_points'), 1);
      });
    }

    test('database gagal: berkasnya ikut dibersihkan', () async {
      await repository.save(newPhoto(1), sampleImage);
      await failOn(database, 'INSERT ON photo_points');
      await expectLater(
        repository.save(newPhoto(2), sampleImage),
        throwsA(isA<PhotoFailure>()),
      );
      // Foto pertama tidak ikut terpengaruh.
      expect(storage.namesIn(PhotoPlace.kept), {nameOf(1)});
      await stopFailing(database);
      await repository.save(newPhoto(2), sampleImage);
      expect(storage.namesIn(PhotoPlace.kept), {nameOf(1), nameOf(2)});
    });

    test('berkas yang gagal dibersihkan tidak menutupi galat utama', () async {
      await failOn(database, 'INSERT ON photo_points');
      storage.failures['remove'] = PhotoStorageFailure.accessDenied;
      await expectLater(
        repository.save(newPhoto(1), sampleImage),
        throwsA(isA<PhotoFailure>()),
      );
      expect(storage.namesIn(PhotoPlace.kept), {nameOf(1)});
    });

    test('tidak dinyatakan berhasil jika berkasnya tidak terbaca', () async {
      storage.failures['locate'] = PhotoStorageFailure.unavailable;
      await expectLater(
        repository.save(newPhoto(1), sampleImage),
        throwsA(PhotoFailure.storageUnavailable),
      );
      // Datanya sudah ada, jadi percobaan ulang langsung selesai.
      storage.failures.clear();
      await repository.save(newPhoto(1), sampleImage);
      expect(await count(database, 'photo_points'), 1);
    });
  });

  group('mengubah nama', () {
    test('berkas dan koordinat tidak berubah', () async {
      final before = await repository.save(newPhoto(1), sampleImage);
      now = now.add(const Duration(hours: 1));
      await repository.rename(photoId(1), '  Patok barat  ');
      final after = (await repository.watchById(photoId(1)).first)!;
      expect(after.name, 'Patok barat');
      expect(after.fileName, before.fileName);
      expect(after.position, before.position);
      expect(after.updatedAt.isAfter(before.updatedAt), isTrue);
    });

    test('nama kosong dan titik yang tidak ada ditolak', () async {
      await repository.save(newPhoto(1), sampleImage);
      await expectLater(
        repository.rename(photoId(1), '  '),
        throwsA(PhotoFailure.emptyName),
      );
      await expectLater(
        repository.rename(photoId(2), 'Patok'),
        throwsA(PhotoFailure.notFound),
      );
    });
  });

  group('menghapus', () {
    test('data dan berkas hilang, bidang tetap ada', () async {
      final parcels = DriftParcelRepository(database);
      await parcels.save(newParcel());
      await repository.save(newPhoto(1), sampleImage);
      await repository.save(newPhoto(2), sampleImage);
      await repository.delete(photoId(1));
      expect(await count(database, 'photo_points'), 1);
      expect(storage.files.keys, [(nameOf(2), PhotoPlace.kept)]);
      expect(await count(database, 'parcels'), 1);
      // Menghapus bidang juga tidak menyentuh foto.
      await parcels.delete('a');
      expect(await count(database, 'photo_points'), 1);
    });

    test('titik tanpa berkas tetap bisa dihapus', () async {
      await repository.save(newPhoto(1), sampleImage);
      storage.files.clear();
      await repository.delete(photoId(1));
      expect(await count(database, 'photo_points'), 0);
      // Mengulang penghapusan dianggap berhasil.
      await repository.delete(photoId(1));
    });

    test('berkas gagal dipindah: tidak ada yang berubah', () async {
      await repository.save(newPhoto(1), sampleImage);
      storage.failures['trash'] = PhotoStorageFailure.accessDenied;
      await expectLater(
        repository.delete(photoId(1)),
        throwsA(PhotoFailure.storageUnavailable),
      );
      expect(await count(database, 'photo_points'), 1);
      expect(storage.namesIn(PhotoPlace.kept), {nameOf(1)});
    });

    test('database gagal: berkas dikembalikan', () async {
      await repository.save(newPhoto(1), sampleImage);
      await failOn(database, 'DELETE ON photo_points');
      await expectLater(
        repository.delete(photoId(1)),
        throwsA(isA<PhotoFailure>()),
      );
      expect(storage.namesIn(PhotoPlace.kept), {nameOf(1)});
      expect(storage.namesIn(PhotoPlace.trashed), isEmpty);
    });

    test('sisa berkas yang gagal dibuang dirapikan nanti', () async {
      await repository.save(newPhoto(1), sampleImage);
      storage.failures['remove'] = PhotoStorageFailure.unavailable;
      await repository.delete(photoId(1));
      expect(storage.namesIn(PhotoPlace.trashed), {nameOf(1)});
      storage.failures.clear();
      await repository.reconcile();
      expect(storage.files, isEmpty);
    });
  });

  // Setiap tes meniru aplikasi yang berhenti di tengah langkah,
  // lalu membuka penyimpanan yang sama dengan repository baru.
  group('setelah aplikasi berhenti mendadak', () {
    final bytes = Uint8List.fromList([1]);
    Future<void> restart({Duration later = const Duration(days: 2)}) async {
      now = now.add(later);
      repository = StoredPhotoRepository(database, storage, clock: () => now);
      await repository.reconcile();
    }

    test('berkas dan data lengkap dibiarkan', () async {
      await repository.save(newPhoto(1), sampleImage);
      await restart();
      expect(storage.namesIn(PhotoPlace.kept), {nameOf(1)});
      expect(await count(database, 'photo_points'), 1);
    });

    test('berhenti saat menulis: berkas sementara dihapus', () async {
      await storage.stage(nameOf(2), bytes);
      await restart();
      expect(storage.files, isEmpty);
    });

    test('berhenti sebelum data disimpan: berkas yatim dihapus', () async {
      await repository.save(newPhoto(1), sampleImage);
      await storage.stage(nameOf(2), bytes);
      await storage.promote(nameOf(2));
      await restart();
      expect(storage.namesIn(PhotoPlace.kept), {nameOf(1)});
    });

    test('berkas yang masih muda tidak disentuh', () async {
      await repository.save(newPhoto(1), sampleImage);
      await storage.stage(nameOf(2), bytes);
      await storage.stage(nameOf(3), bytes);
      await storage.promote(nameOf(3));
      await restart(later: const Duration(hours: 23));
      expect(storage.namesIn(PhotoPlace.staged), {nameOf(2)});
      expect(storage.namesIn(PhotoPlace.kept), {nameOf(1), nameOf(3)});
    });

    test('data tanpa berkas dibiarkan, supaya pengguna diberi tahu', () async {
      await repository.save(newPhoto(1), sampleImage);
      storage.files.clear();
      await restart();
      expect(await count(database, 'photo_points'), 1);
      expect(await repository.locate(nameOf(1)), isNull);
    });

    test('berhenti sebelum data dihapus: foto dikembalikan', () async {
      await repository.save(newPhoto(1), sampleImage);
      await storage.trash(nameOf(1));
      await restart(later: Duration.zero);
      expect(storage.namesIn(PhotoPlace.kept), {nameOf(1)});
    });

    test('berhenti setelah data dihapus: penghapusan diselesaikan', () async {
      await storage.stage(nameOf(1), bytes);
      await storage.promote(nameOf(1));
      await storage.trash(nameOf(1));
      await restart(later: Duration.zero);
      expect(storage.files, isEmpty);
    });

    test('database kosong tidak menghapus foto yang sudah jadi', () async {
      await storage.stage(nameOf(1), bytes);
      await storage.promote(nameOf(1));
      await restart();
      expect(storage.namesIn(PhotoPlace.kept), {nameOf(1)});
    });

    test('database gagal dibaca: tidak ada berkas yang disentuh', () async {
      await storage.stage(nameOf(1), bytes);
      await storage.trash(nameOf(1));
      storage.calls.clear();
      await database.customStatement('DROP TABLE photo_points');
      await expectLater(restart(), throwsA(isA<PhotoFailure>()));
      expect(storage.calls, isEmpty);
    });
  });

  test('data yang tidak dikenal dilaporkan, bukan ditebak', () async {
    await repository.save(newPhoto(1), sampleImage);
    await database.customStatement('PRAGMA ignore_check_constraints = ON');
    await database.customStatement("UPDATE photo_points SET method = 'lain'");
    await expectLater(
      repository.watchAll().first,
      throwsA(PhotoFailure.damaged),
    );
    // Titik yang rusak tetap bisa dihapus.
    await repository.delete(photoId(1));
    expect(await count(database, 'photo_points'), 0);
  });

  test('berkas dan data sungguhan bertahan setelah dibuka ulang', () async {
    final root = Directory.systemTemp.createTempSync('geo_metric_foto_');
    addTearDown(() => root.deleteSync(recursive: true));
    final file = temporaryDatabaseFile();
    final files = FilePhotoStorage(() async => root);
    var disk = AppDatabase(NativeDatabase(file));
    await StoredPhotoRepository(disk, files).save(newPhoto(1), sampleImage);
    await disk.close();
    disk = AppDatabase(NativeDatabase(file));
    addTearDown(disk.close);
    final reopened = StoredPhotoRepository(disk, files);
    await reopened.reconcile();
    final photo = (await reopened.watchAll().first).single;
    final path = await reopened.locate(photo.fileName);
    expect(File(path!).readAsBytesSync(), sampleImage.bytes);
  });

  group('aturan tabel estimasi', () {
    for (final change in [
      "method = 'direct'",
      'device_latitude = NULL',
      'distance_m = 0',
      'lens_height_m = -1',
      'depression_deg = 90',
      'true_heading_deg = 360',
      'offset_epsg = 23829',
      "compass_quality = 'unreliable'",
      'aimed_at = NULL',
      "offset_status = 'invalid'",
      'offset_version = NULL',
    ]) {
      test('$change ditolak', () async {
        await repository.save(newEstimate(1), sampleImage);
        await expectLater(
          database.customStatement('UPDATE photo_points SET $change'),
          throwsA(anything),
        );
      });
    }

    test('galat arah boleh kosong', () async {
      final saved = await repository.save(newEstimate(1), sampleImage);
      expect(saved.offset!.headingError, isNull);
    });
  });

  group('aturan tabel', () {
    for (final (change, column) in [
      ("latitude = 91", 'lintang'),
      ("longitude = -181", 'bujur'),
      ("accuracy_m = -1", 'akurasi'),
      ("number = 0", 'nomor'),
      ("name = '  '", 'nama'),
      ("method = 'offset'", 'metode'),
      ("fix_source = 'last'", 'cara posisi'),
      ("fixed_at = 0", 'waktu posisi'),
      ("captured_at = 0", 'waktu foto'),
      ("updated_at = created_at - 1", 'waktu ubah'),
      ("file_name = 'photos/a.jpg'", 'nama berkas berisi folder'),
      ("width_px = 0", 'lebar'),
      ("number = 2", 'nomor ganda'),
      ("file_name = '${'0' * 31}2.jpg'", 'berkas ganda'),
    ]) {
      test('$column yang salah ditolak', () async {
        await repository.save(newPhoto(1), sampleImage);
        await repository.save(newPhoto(2), sampleImage);
        await expectLater(
          database.customStatement(
            "UPDATE photo_points SET $change WHERE id = '${photoId(1)}'",
          ),
          throwsA(anything),
        );
      });
    }
  });
}
