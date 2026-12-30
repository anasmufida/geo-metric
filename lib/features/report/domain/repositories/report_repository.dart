import '../models/export_batch.dart';
import '../models/report_snapshot.dart';

// Penyusun laporan dan pembuat berkasnya. Kegagalannya berupa ReportFailure.
abstract interface class ReportRepository {
  // Membekukan isi laporan dari data tersimpan. Tidak membuat berkas.
  Future<ReportSnapshot> prepare(String parcelId);

  // Membuat berkas dari laporan yang sudah dibekukan, semuanya atau tidak
  // sama sekali. Pembatalan dilempar sebagai ExportCancelled.
  Future<ExportBatch> export(
    ReportSnapshot report,
    ExportChoice choice, {
    required bool includesPhotos,
    required ExportCancellation cancellation,
    required void Function(ExportStage stage) onStage,
  });
}
