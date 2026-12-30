import 'dart:ui';

// Jawaban sistem setelah lembar berbagi ditutup.
enum ShareOutcome {
  // Pengguna memilih tujuan. Belum berarti berkasnya sudah diterima.
  handedOver,
  // Pengguna menutup lembar berbagi.
  dismissed,
  // Sistem tidak memberi tahu hasilnya.
  unknown,
}

// Sistem HP tidak bisa membuka lembar berbagi atau pemilih folder.
class HandoffFailure implements Exception {
  const HandoffFailure();
}

// Kontrak penyerahan berkas dari aplikasi ke luar aplikasi.
// Semua tujuan dipilih pengguna lewat tampilan milik sistem.
abstract interface class FileHandoff {
  // Membuka lembar berbagi. Letak tombol dibutuhkan iPad.
  Future<ShareOutcome> share(List<String> paths, {Rect? origin});

  // Meminta tempat menyimpan, lalu menyalin berkasnya ke sana.
  // Hasilnya jumlah berkas yang benar-benar tersimpan.
  Future<int> save(List<String> paths);
}
