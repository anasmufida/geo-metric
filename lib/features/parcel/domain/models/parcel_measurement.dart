import '../../../../core/geospatial/projection/tm3_zone.dart';

// Hasil ukur yang disimpan bersama bidang dan tidak dihitung ulang diam-diam.
class ParcelMeasurement {
  // Semua data wajib dikirim.
  const ParcelMeasurement({
    required this.zone,
    required this.area,
    required this.perimeter,
    required this.version,
  });

  // Versi rumus sekarang: bidang datar TM-3, rumus tali sepatu, dan
  // DGN95 dianggap berimpit dengan WGS84. Ganti jika salah satunya berubah.
  static const currentVersion = 'tm3-grid-null-1';

  // Zona TM-3 untuk semua sudut.
  final Tm3Zone zone;

  // Luas dalam meter persegi, belum dibulatkan.
  final double area;

  // Keliling dalam meter, belum dibulatkan.
  final double perimeter;

  // Versi rumus yang menghasilkan angka di atas.
  final String version;

  // Tanda angkanya berasal dari rumus yang masih dipakai.
  bool get isCurrent => version == currentVersion;
}
