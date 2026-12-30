import 'dart:typed_data';

import '../../../../core/platform/export_storage/export_storage.dart';
import '../../../../core/platform/photo_image/photo_resizer.dart';
import '../../../geotag/domain/models/photo_failure.dart';
import '../../../geotag/domain/repositories/photo_repository.dart';
import '../../../parcel/domain/models/parcel_failure.dart';
import '../../../parcel/domain/repositories/parcel_repository.dart';
import '../../domain/export_file_name.dart';
import '../../domain/location_link.dart';
import '../../domain/models/export_batch.dart';
import '../../domain/models/report_failure.dart';
import '../../domain/models/report_photo.dart';
import '../../domain/models/report_snapshot.dart';
import '../../domain/repositories/report_repository.dart';
import '../isolate_task.dart';
import '../kmz/kmz_archive.dart';
import '../pdf/report_pdf.dart';
import '../qr/qr_encoder.dart';

// Penyusun laporan yang seluruhnya bekerja di HP, tanpa internet.
class LocalReportRepository implements ReportRepository {
  // Semua sumber data dikirim dari luar, supaya bisa dites.
  const LocalReportRepository({
    required this.parcels,
    required this.photos,
    required this.resizer,
    required this.storage,
    required this.loadAsset,
    this.clock = DateTime.now,
  });

  // Penyimpanan bidang dan titik foto.
  final ParcelRepository parcels;
  final PhotoRepository photos;

  // Pengecil foto.
  final PhotoResizer resizer;

  // Tempat berkas jadi.
  final ExportStorage storage;

  // Pembaca berkas bawaan aplikasi, dipakai untuk huruf.
  final Future<ByteData> Function(String name) loadAsset;

  // Pembaca waktu pembuatan laporan.
  final DateTime Function() clock;

  @override
  Future<ReportSnapshot> prepare(String parcelId) async {
    try {
      final record = await parcels.read(parcelId);
      if (record == null) throw ReportFailure.notFound;
      return ReportSnapshot.of(
        parcel: record.parcel,
        photos: [
          for (final photo in record.documentation)
            ReportPhoto(
              name: photo.name,
              position: photo.position,
              method: photo.method,
              accuracy: photo.accuracy,
              capturedAt: photo.capturedAt,
              fileName: photo.fileName,
              state: await photos.locate(photo.fileName) == null
                  ? ReportPhotoState.missing
                  : ReportPhotoState.available,
            ),
        ],
        generatedAt: clock(),
      );
    } on ParcelFailure catch (failure) {
      throw switch (failure) {
        ParcelFailure.notFound => ReportFailure.notFound,
        ParcelFailure.damaged ||
        ParcelFailure.invalidBoundary => ReportFailure.invalidGeometry,
        _ => ReportFailure.unreadable,
      };
    } on PhotoFailure {
      throw ReportFailure.unreadable;
    }
  }

  @override
  Future<ExportBatch> export(
    ReportSnapshot report,
    ExportChoice choice, {
    required bool includesPhotos,
    required ExportCancellation cancellation,
    required void Function(ExportStage stage) onStage,
  }) async {
    var paths = const <String>[];
    try {
      cancellation.check();
      onStage(ExportStage.preparing);
      final staged = await _stagePhotos(
        includesPhotos ? report.photos : const [],
        cancellation,
      );
      // Mulai dari sini isinya tidak berubah lagi untuk kedua format.
      final frozen = report.withPhotos(staged.photos);
      onStage(ExportStage.generating);
      final files = await _generate(
        frozen,
        staged.images,
        choice,
        includesPhotos ? 0 : report.photos.length,
        cancellation,
      );
      cancellation.check();
      onStage(ExportStage.writing);
      paths = await storage.write(files);
      cancellation.check();
      return ExportBatch(
        paths: paths,
        skippedPhotos: staged.images.where((image) => image == null).length,
      );
    } on ExportCancelled {
      await storage.discard(paths);
      rethrow;
    } on ReportFailure {
      rethrow;
    } on ExportStorageFailure catch (failure) {
      throw switch (failure) {
        ExportStorageFailure.full => ReportFailure.storageFull,
        ExportStorageFailure.unavailable => ReportFailure.storageUnavailable,
      };
    } catch (_) {
      // Rincian galat tidak diteruskan, karena bisa memuat isi laporan.
      throw ReportFailure.generationFailed;
    }
  }

  // Mengecilkan foto satu per satu, supaya memori tidak menampung semuanya
  // dalam ukuran penuh. Foto yang gagal ditandai, bukan disembunyikan.
  Future<({List<ReportPhoto> photos, List<Uint8List?> images})> _stagePhotos(
    List<ReportPhoto> source,
    ExportCancellation cancellation,
  ) async {
    final checked = <ReportPhoto>[];
    final images = <Uint8List?>[];
    for (final photo in source) {
      cancellation.check();
      final (state, image) = await _readPhoto(photo.fileName);
      checked.add(photo.withState(state));
      images.add(image);
    }
    return (photos: checked, images: images);
  }

  // Membaca satu foto. Berkasnya bisa hilang setelah laporan dibuka.
  Future<(ReportPhotoState, Uint8List?)> _readPhoto(String fileName) async {
    try {
      final path = await photos.locate(fileName);
      if (path == null) return (ReportPhotoState.missing, null);
      return (ReportPhotoState.available, await resizer.resize(path));
    } on ResizeFailure {
      return (ReportPhotoState.unreadable, null);
    } on PhotoFailure {
      return (ReportPhotoState.unreadable, null);
    }
  }

  // Menyusun berkas di isolate lain dari satu laporan yang sama.
  Future<List<ExportFile>> _generate(
    ReportSnapshot report,
    List<Uint8List?> images,
    ExportChoice choice,
    int omittedPhotos,
    ExportCancellation cancellation,
  ) async {
    final fonts = (
      regular: await loadAsset('assets/fonts/poppins/Poppins-Regular.ttf'),
      semiBold: await loadAsset('assets/fonts/poppins/Poppins-SemiBold.ttf'),
    );
    return runCancellable(
      _generation(report, images, choice, omittedPhotos, fonts),
      cancellation,
    );
  }

  // Dibuat di fungsi terpisah, supaya yang dikirim ke isolate hanya datanya.
  static Future<List<ExportFile>> Function() _generation(
    ReportSnapshot report,
    List<Uint8List?> images,
    ExportChoice choice,
    int omittedPhotos,
    PdfFonts fonts,
  ) => () async {
    final name = exportFileName(report.name, report.generatedAt);
    return [
      if (choice.hasPdf)
        (
          name: '$name.pdf',
          bytes: await buildReportPdf(
            report: report,
            images: images,
            omittedPhotos: omittedPhotos,
            qr: encodeQr(mapsLink(report.center.navigation)),
            fonts: fonts,
          ),
        ),
      if (choice.hasKmz) (name: '$name.kmz', bytes: buildKmz(report, images)),
    ];
  };
}
