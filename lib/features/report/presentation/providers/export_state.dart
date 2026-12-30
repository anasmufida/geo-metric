import '../../domain/models/export_batch.dart';
import '../../domain/models/report_failure.dart';

// Keadaan ekspor. Hanya satu yang berlaku pada satu waktu.
sealed class ExportState {
  const ExportState();
}

// Menunggu pengguna memilih format.
class ExportChoosing extends ExportState {
  const ExportChoosing({this.wasCancelled = false});

  // Tanda ekspor sebelumnya dibatalkan.
  final bool wasCancelled;
}

// Berkas sedang dibuat.
class ExportRunning extends ExportState {
  const ExportRunning(this.choice, this.stage);

  // Format yang sedang dibuat.
  final ExportChoice choice;

  // Langkah yang sedang berjalan.
  final ExportStage stage;
}

// Kabar setelah berkas disimpan atau dibagikan.
enum HandoffNotice {
  // Semua berkas tersimpan di tempat pilihan pengguna.
  saved,
  // Hanya sebagian yang tersimpan.
  partlySaved,
  // Pengguna memilih tujuan berbagi.
  handedOver,
  // Pengguna menutup tampilan milik sistem.
  dismissed,
  // Sistem gagal membuka tampilannya.
  failed,
}

// Berkas sudah jadi dan bisa disimpan atau dibagikan berulang kali.
class ExportReady extends ExportState {
  const ExportReady(this.batch, {this.isBusy = false, this.notice});

  // Berkas yang sudah jadi.
  final ExportBatch batch;

  // Tanda tampilan milik sistem sedang terbuka.
  final bool isBusy;

  // Kabar tindakan terakhir. Null jika belum ada.
  final HandoffNotice? notice;
}

// Ekspor gagal. Tidak ada berkas yang tersisa.
class ExportFailed extends ExportState {
  const ExportFailed(this.choice, this.failure);

  // Format yang diminta, dipakai lagi saat mencoba ulang.
  final ExportChoice choice;

  // Penyebabnya.
  final ReportFailure failure;
}
