// Alasan perhitungan ditolak. Tulisan untuk pengguna dibuat oleh tampilan.
enum GeospatialFailure implements Exception {
  // Lintang bukan angka atau di luar -90 sampai 90 derajat.
  invalidLatitude,

  // Bujur bukan angka atau di luar -180 sampai 180 derajat.
  invalidLongitude,

  // Easting atau northing bukan angka atau tidak mungkin ada di bumi.
  invalidProjected,

  // Titik berada di luar wilayah zona TM-3 Indonesia.
  outsideIndonesia,

  // Titik terlalu jauh dari zona yang dipakai.
  outsideZoneReach,

  // Koordinat dari zona yang berbeda dihitung bersama.
  mixedZones,

  // Tidak ada titik untuk dihitung.
  noVertices,
}
