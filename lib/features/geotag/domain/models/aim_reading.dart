// Mutu kompas menurut HP. Bukan ukuran dalam derajat.
enum CompassQuality {
  // HP tidak memberi keterangan.
  unknown('unknown'),
  // Kompas perlu dikalibrasi.
  unreliable('unreliable'),
  // Mutu rendah, sedang, dan tinggi.
  low('low'),
  medium('medium'),
  high('high');

  // Kode wajib dikirim.
  const CompassQuality(this.code);

  // Tulisan yang disimpan.
  final String code;

  // Mencari mutu dari kode yang disimpan. Null jika belum dikenal.
  static CompassQuality? fromCode(String code) =>
      values.where((quality) => quality.code == code).firstOrNull;
}

// Arah bidik yang sudah dirata-ratakan dari beberapa bacaan sensor.
class AimReading {
  // Semua data wajib dikirim.
  const AimReading({
    required this.depression,
    required this.magneticHeading,
    required this.declination,
    required this.quality,
    required this.headingError,
    required this.measuredAt,
    required this.isStable,
  });

  // Sudut ke bawah dari garis mendatar dalam derajat.
  final double depression;

  // Arah dari utara magnetik. Null jika bidikan hampir tegak.
  final double? magneticHeading;

  // Selisih utara magnetik dan sebenarnya. Null jika belum diketahui.
  final double? declination;

  // Mutu kompas.
  final CompassQuality quality;

  // Perkiraan galat arah dari HP dalam derajat. Null jika tidak ada.
  final double? headingError;

  // Waktu bacaan sensor terakhir, dalam UTC.
  final DateTime measuredAt;

  // Tanda HP cukup diam selama jendela pengamatan.
  final bool isStable;
}
