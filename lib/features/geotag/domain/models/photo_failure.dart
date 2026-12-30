// Alasan titik foto tidak bisa diambil, disimpan, dibaca, atau diubah.
enum PhotoFailure implements Exception {
  // Belum ada posisi GPS yang boleh dipakai.
  noPosition,
  // Bidikan belum memenuhi syarat Estimasi Objek.
  aimNotReady,
  // HP bergerak atau sensornya berhenti selama memotret.
  aimMoved,
  // Kamera gagal menghasilkan foto.
  captureFailed,
  // Berkas foto rusak atau bukan gambar.
  invalidImage,
  // Nama kosong atau hanya berisi spasi.
  emptyName,
  // Titik foto sudah tidak ada.
  notFound,
  // Data titik foto tidak lengkap atau tidak dikenal.
  damaged,
  // Ruang penyimpanan HP habis.
  storageFull,
  // Database sedang dipakai proses lain.
  storageBusy,
  // Berkas database rusak.
  storageCorrupt,
  // Database berasal dari versi aplikasi yang tidak didukung.
  storageUnsupported,
  // Penyimpanan tidak bisa dibuka atau ditulis.
  storageUnavailable,
}
