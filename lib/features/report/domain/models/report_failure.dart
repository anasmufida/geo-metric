// Alasan laporan tidak bisa disusun atau diekspor.
enum ReportFailure implements Exception {
  // Bidang sudah dihapus.
  notFound,
  // Batas atau zona yang tersimpan tidak membentuk bidang yang sah.
  invalidGeometry,
  // Ukuran dibuat versi rumus yang tidak dikenal laporan ini.
  unsupportedVersion,
  // Ukuran tersimpan tidak cocok dengan batas tersimpan.
  measurementMismatch,
  // Database atau folder foto tidak bisa dibaca.
  unreadable,
  // PDF atau KMZ gagal disusun, atau hasilnya tidak lolos pemeriksaan.
  generationFailed,
  // Ruang penyimpanan HP habis.
  storageFull,
  // Berkas ekspor tidak bisa ditulis.
  storageUnavailable,
}
