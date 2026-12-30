import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/database/app_database.dart';
import 'package:geo_metric/core/platform/export_storage/export_storage.dart';
import 'package:geo_metric/features/geotag/data/repositories/stored_photo_repository.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_failure.dart';
import 'package:geo_metric/features/parcel/data/repositories/drift_parcel_repository.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';
import 'package:geo_metric/features/report/data/repositories/local_report_repository.dart';
import 'package:geo_metric/features/report/domain/models/export_batch.dart';
import 'package:geo_metric/features/report/domain/models/report_failure.dart';
import 'package:geo_metric/features/report/domain/models/report_photo.dart';
import 'package:geo_metric/features/report/domain/models/report_snapshot.dart';
import 'package:image/image.dart' as img;

import '../../core/database/test_database.dart';
import '../../core/platform/photo_storage/memory_photo_storage.dart';
import '../geotag/sample_photos.dart';
import '../parcel/fake_parcel_repository.dart';
import '../parcel/grid_fixture.dart';
import 'report_fixture.dart';

void main() {
  late AppDatabase database;
  late MemoryPhotoStorage photoFiles;
  late ControlledParcelRepository parcels;
  late StoredPhotoRepository photos;
  late FakePhotoResizer resizer;
  late MemoryExportStorage storage;
  late LocalReportRepository reports;

  setUp(() async {
    database = openMemoryDatabase();
    photoFiles = MemoryPhotoStorage();
    parcels = ControlledParcelRepository(DriftParcelRepository(database));
    photos = StoredPhotoRepository(database, photoFiles);
    resizer = FakePhotoResizer()
      ..image = img.encodeJpg(img.Image(width: 16, height: 12));
    storage = MemoryExportStorage();
    reports = LocalReportRepository(
      parcels: parcels,
      photos: photos,
      resizer: resizer,
      storage: storage,
      loadAsset: loadProjectAsset,
      clock: () => reportTime,
    );
    for (final (index, position) in gridPhotos.indexed) {
      await photos.save(photoAt(index + 1, position), sampleImage);
    }
  });

  Future<ExportBatch> export(
    ReportSnapshot report, {
    ExportChoice choice = ExportChoice.both,
    bool includesPhotos = true,
    ExportCancellation? cancellation,
    void Function(ExportStage stage)? onStage,
  }) => reports.export(
    report,
    choice,
    includesPhotos: includesPhotos,
    cancellation: cancellation ?? ExportCancellation(),
    onStage: onStage ?? (_) {},
  );

  group('menyusun laporan', () {
    test('hanya foto yang ditautkan pengguna yang ikut', () async {
      await parcels.save(documentedParcel(photos: {1, 5}, sources: {0: 4}));
      final report = await reports.prepare('a');
      expect(
        [for (final photo in report.photos) photo.name],
        ['Titik foto 5', 'Titik foto 1'],
      );
      expect(report.photos.last.position, gridPhotos.first);
      expect(report.vertices.first.source, sourceOf(4));
      expect(report.generatedAt, reportTime);
      expect(storage.batches, isEmpty);
    });

    test('akurasi asal tetap ada setelah titik fotonya dihapus', () async {
      await parcels.save(documentedParcel(sources: {0: 4}));
      await photos.delete(photoId(4));
      final report = await reports.prepare('a');
      final source = report.vertices.first.source as PhotoSource;
      expect(source.photoId, isNull);
      expect(source.accuracy, 3.4);
      expect(source.capturedAt, sampleTime.add(const Duration(minutes: 4)));
      expect(report.meanAccuracy, 3.4);
      expect(report.warnings, {ReportWarning.sourceDeleted});
    });

    test('berkas foto yang hilang ditandai', () async {
      await parcels.save(documentedParcel(photos: {1}));
      photoFiles.files.clear();
      final report = await reports.prepare('a');
      expect(report.photos.single.state, ReportPhotoState.missing);
    });

    test('perubahan setelah laporan dibuat tidak ikut masuk', () async {
      await parcels.save(documentedParcel(photos: {1}));
      final report = await reports.prepare('a');
      await parcels.rename('a', 'Nama Baru');
      await parcels.removeDocumentation('a', photoId(1));
      expect(report.name, 'Kebun Sleman');
      expect(report.photos, hasLength(1));
      expect((await reports.prepare('a')).name, 'Nama Baru');
    });

    test('setiap kegagalan punya alasannya', () async {
      await expectLater(
        reports.prepare('hilang'),
        throwsA(ReportFailure.notFound),
      );
      for (final (cause, expected) in [
        (ParcelFailure.storageBusy, ReportFailure.unreadable),
        (ParcelFailure.damaged, ReportFailure.invalidGeometry),
        (ParcelFailure.notFound, ReportFailure.notFound),
      ]) {
        parcels.readFailure = cause;
        await expectLater(reports.prepare('a'), throwsA(expected));
      }
    });

    test('versi rumus lama tidak dihitung ulang diam-diam', () async {
      await parcels.save(documentedParcel());
      await database.customStatement("UPDATE parcels SET calc_version = 'x'");
      await expectLater(
        reports.prepare('a'),
        throwsA(ReportFailure.unsupportedVersion),
      );
    });
  });

  group('membuat berkas', () {
    late ReportSnapshot report;
    setUp(() async {
      await parcels.save(documentedParcel(photos: {1, 5}));
      report = await reports.prepare('a');
    });

    test('kedua format berasal dari satu laporan', () async {
      final stages = <ExportStage>[];
      // Data berubah dan bidangnya dihapus setelah laporan dibekukan.
      await parcels.rename('a', 'Nama Baru');
      await parcels.delete('a');
      final batch = await export(report, onStage: stages.add);
      expect(stages, ExportStage.values);
      expect(batch.paths, [
        '/uji/exports/1/Kebun Sleman 2026-12-30.pdf',
        '/uji/exports/1/Kebun Sleman 2026-12-30.kmz',
      ]);
      expect(batch.skippedPhotos, 0);
      final [pdf, kmz] = storage.batches.single;
      expect(String.fromCharCodes(pdf.bytes.take(5)), '%PDF-');
      expect(kmz.bytes.take(2), [0x50, 0x4b]);
      // Setiap foto hanya dibaca sekali untuk dua format.
      expect(resizer.calls, hasLength(2));
    });

    for (final (choice, extension) in [
      (ExportChoice.pdf, '.pdf'),
      (ExportChoice.kmz, '.kmz'),
    ]) {
      test('hanya $extension', () async {
        final batch = await export(report, choice: choice);
        expect(batch.paths.single, endsWith(extension));
      });
    }

    test('foto rusak dan foto hilang tidak menggagalkan berkas', () async {
      resizer.broken.add('/uji/${photoId(1)}.jpg');
      await photos.delete(photoId(5));
      expect((await export(report)).skippedPhotos, 2);
    });

    test('foto yang tidak disertakan tidak pernah dibaca', () async {
      final batch = await export(report, includesPhotos: false);
      expect(resizer.calls, isEmpty);
      expect(batch.skippedPhotos, 0);
    });

    test('gambar yang tidak bisa dibaca PDF menggagalkan semuanya', () async {
      resizer.image = Uint8List.fromList([1, 2, 3]);
      await expectLater(
        export(report),
        throwsA(ReportFailure.generationFailed),
      );
      expect(storage.batches, isEmpty);
    });

    test('ruang habis dan folder terkunci punya pesan sendiri', () async {
      for (final (cause, expected) in [
        (ExportStorageFailure.full, ReportFailure.storageFull),
        (ExportStorageFailure.unavailable, ReportFailure.storageUnavailable),
      ]) {
        storage.failure = cause;
        await expectLater(export(report), throwsA(expected));
      }
      // Setelah masalahnya selesai, laporan yang sama bisa dicoba lagi.
      storage.failure = null;
      expect((await export(report)).paths, hasLength(2));
    });

    test('batal saat foto disiapkan', () async {
      final cancellation = ExportCancellation();
      resizer.onCall = cancellation.request;
      await expectLater(
        export(report, cancellation: cancellation),
        throwsA(isA<ExportCancelled>()),
      );
      expect(resizer.calls, hasLength(1));
      expect(storage.batches, isEmpty);
    });

    test('batal saat berkas disusun menghentikan isolate', () async {
      final cancellation = ExportCancellation();
      final watch = Stopwatch()..start();
      await expectLater(
        export(
          reportOf(manyCorners(1000)),
          cancellation: cancellation,
          onStage: (stage) {
            if (stage == ExportStage.generating) {
              Future.delayed(
                const Duration(milliseconds: 50),
                cancellation.request,
              );
            }
          },
        ),
        throwsA(isA<ExportCancelled>()),
      );
      expect(storage.batches, isEmpty);
      printOnFailure('${watch.elapsedMilliseconds} ms');
    });

    test('batal setelah ditulis membuang berkasnya', () async {
      final cancellation = ExportCancellation();
      storage.onWrite = cancellation.request;
      await expectLater(
        export(report, cancellation: cancellation),
        throwsA(isA<ExportCancelled>()),
      );
      expect(storage.discarded.single, hasLength(2));
    });
  });
}
