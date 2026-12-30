import 'dart:async';

// Format yang diminta pengguna.
enum ExportChoice {
  // Kedua berkas, atau tidak sama sekali.
  both(hasPdf: true, hasKmz: true),
  pdf(hasPdf: true, hasKmz: false),
  kmz(hasPdf: false, hasKmz: true);

  // Kedua tanda wajib dikirim.
  const ExportChoice({required this.hasPdf, required this.hasKmz});

  // Tanda laporan PDF ikut dibuat.
  final bool hasPdf;

  // Tanda berkas KMZ ikut dibuat.
  final bool hasKmz;
}

// Langkah ekspor yang sedang berjalan.
enum ExportStage {
  // Membaca dan mengecilkan foto.
  preparing,
  // Menyusun lalu memeriksa PDF dan KMZ.
  generating,
  // Menulis berkas jadi.
  writing,
}

// Hasil satu kali ekspor. Semua berkasnya berasal dari laporan yang sama.
class ExportBatch {
  // Kedua data wajib dikirim.
  ExportBatch({required List<String> paths, required this.skippedPhotos})
    : paths = List.unmodifiable(paths);

  // Lokasi berkas jadi di folder pribadi aplikasi.
  final List<String> paths;

  // Jumlah foto yang berkasnya tidak bisa dipakai.
  final int skippedPhotos;
}

// Tanda ekspor dihentikan pengguna. Bukan kegagalan.
class ExportCancelled implements Exception {
  const ExportCancelled();
}

// Tombol berhenti untuk satu kali ekspor.
class ExportCancellation {
  // Selesai saat ekspor dibatalkan.
  final _signal = Completer<void>();

  // Ditunggu oleh pekerjaan yang bisa dihentikan di tengah jalan.
  Future<void> get requested => _signal.future;

  // Tanda pembatalan sudah diminta.
  bool get isRequested => _signal.isCompleted;

  // Meminta ekspor berhenti. Aman dipanggil berulang.
  void request() {
    if (!isRequested) _signal.complete();
  }

  // Dipanggil di antara langkah, supaya tidak ada langkah baru yang dimulai.
  void check() {
    if (isRequested) throw const ExportCancelled();
  }
}
