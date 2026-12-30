// Penyebab berkas foto gagal ditulis atau dipindahkan.
enum PhotoStorageFailure implements Exception {
  // Ruang penyimpanan HP habis.
  full,
  // Folder atau berkas tidak boleh diakses.
  accessDenied,
  // Berkas yang diminta tidak ada.
  missing,
  // Nama berkas bukan buatan aplikasi.
  invalidName,
  // Galat lain dari sistem berkas.
  unavailable,
}
