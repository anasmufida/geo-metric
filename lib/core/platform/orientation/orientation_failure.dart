// Alasan arah HP tidak bisa dibaca.
enum OrientationFailure implements Exception {
  // HP tidak punya kompas, jadi arahnya tidak pernah diketahui.
  noCompass(isUnsupported: true),

  // Sistem tidak menyediakan orientasi gabungan yang mengacu ke utara.
  noOrientation(isUnsupported: true),

  // Sensornya terdaftar, tetapi isinya tidak pernah sah.
  emptyReadings(isUnsupported: true),

  // Sensor tidak mengirim apa pun sampai batas tunggu.
  silent(isUnsupported: false),

  // Sistem menolak atau memutus pembacaan.
  platform(isUnsupported: false);

  // Setiap alasan menyebutkan apakah masih ada gunanya dicoba lagi.
  const OrientationFailure({required this.isUnsupported});

  // Tanda perangkatnya memang tidak mendukung.
  final bool isUnsupported;
}
