// Alasan bidang tidak bisa disimpan, dibaca, atau diubah.
enum ParcelFailure implements Exception {
  // Nama kosong atau hanya berisi spasi.
  emptyName,
  // Batasnya belum membentuk bidang yang bisa diukur.
  invalidBoundary,
  // Asal sudutnya tidak sesuai dengan cara bidang dibuat.
  invalidSource,
  // Titik foto asal sudah dihapus sebelum bidang tersimpan.
  sourceDeleted,
  // Foto dokumentasi yang dipilih sudah dihapus sebelum ditautkan.
  documentationDeleted,
  // Bidang sudah tidak ada.
  notFound,
  // Data bidang tidak lengkap atau tidak dikenal.
  damaged,
  // Ruang penyimpanan HP habis.
  storageFull,
  // Database sedang dipakai proses lain.
  storageBusy,
  // Berkas database rusak.
  storageCorrupt,
  // Database berasal dari versi aplikasi yang tidak didukung.
  storageUnsupported,
  // Penyimpanan tidak bisa dibuka.
  storageUnavailable,
}
