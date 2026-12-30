// Penyebab lokasi tidak bisa diperoleh.
enum LocationFailure implements Exception {
  // Layanan lokasi HP dimatikan.
  serviceOff,
  // Izin ditolak, tetapi masih boleh diminta lagi.
  denied,
  // Izin ditolak permanen, hanya bisa diubah di pengaturan.
  deniedForever,
  // Posisi belum didapat sampai batas waktu.
  timeout,
  // HP tidak bisa menentukan posisi.
  unavailable,
  // Posisi yang diterima tidak masuk akal.
  invalid,
  // Galat lain dari sistem atau plugin.
  platform;

  // Tanda masalahnya hanya bisa diselesaikan di pengaturan HP.
  bool get needsSettings => this == serviceOff || this == deniedForever;
}
