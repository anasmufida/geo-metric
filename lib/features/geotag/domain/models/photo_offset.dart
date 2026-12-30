import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/projection/tm3_zone.dart';
import 'aim_reading.dart';

// Catatan cara letak objek diperkirakan. Tidak pernah dihitung ulang.
class PhotoOffset {
  // Semua data wajib dikirim.
  const PhotoOffset({
    required this.device,
    required this.height,
    required this.depression,
    required this.distance,
    required this.magneticHeading,
    required this.declination,
    required this.trueHeading,
    required this.convergence,
    required this.gridHeading,
    required this.zone,
    required this.quality,
    required this.headingError,
    required this.aimedAt,
    required this.hasWarning,
    required this.version,
  });

  // Nama rumus dan anggapan yang dipakai: tanah datar, HP dan objek satu zona.
  static const currentVersion = 'flat-ground-tm3-1';

  // Letak HP saat memotret dalam WGS84.
  final GeographicCoordinate device;

  // Tinggi lensa dari tanah menurut pengguna, dalam meter.
  final double height;

  // Sudut ke bawah dari garis mendatar, dalam derajat.
  final double depression;

  // Jarak mendatar dari HP ke objek, dalam meter.
  final double distance;

  // Arah dari utara magnetik, lalu selisihnya ke utara sebenarnya.
  final double magneticHeading;
  final double declination;

  // Arah dari utara sebenarnya, lalu selisihnya ke utara grid.
  final double trueHeading;
  final double convergence;

  // Arah dari utara grid, yang dipakai menghitung.
  final double gridHeading;

  // Zona TM-3 yang dipakai menghitung.
  final Tm3Zone zone;

  // Mutu kompas menurut HP.
  final CompassQuality quality;

  // Perkiraan galat arah dari HP dalam derajat. Null jika tidak ada.
  final double? headingError;

  // Waktu bacaan sensor terakhir yang dipakai, dalam UTC.
  final DateTime aimedAt;

  // Tanda ada peringatan saat memotret.
  final bool hasWarning;

  // Versi rumus dan anggapannya.
  final String version;
}
