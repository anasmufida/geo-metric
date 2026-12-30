// Penyebab kamera tidak bisa dipakai.
enum CameraFailure implements Exception {
  // Izin ditolak. Sistem mungkin tidak menampilkan dialog lagi.
  denied,
  // Izin hanya bisa diubah di pengaturan HP.
  deniedForever,
  // HP tidak punya kamera belakang.
  unavailable,
  // Kamera direbut aplikasi lain atau diputus sistem.
  interrupted,
  // Foto gagal diambil.
  capture,
  // Galat lain dari sistem atau plugin.
  platform;

  // Tanda pengguna mungkin perlu membuka pengaturan.
  bool get needsSettings => this == denied || this == deniedForever;
}
