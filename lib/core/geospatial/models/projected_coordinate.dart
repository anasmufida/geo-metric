import '../projection/tm3_zone.dart';
import 'geospatial_failure.dart';

// Titik di bidang datar TM-3 dalam meter.
class ProjectedCoordinate {
  // Zona wajib dikirim, karena angka meter tanpa zona tidak punya arti.
  ProjectedCoordinate({
    required this.easting,
    required this.northing,
    required this.zone,
  }) {
    // NaN dan tak terhingga juga gagal di perbandingan ini.
    if (!(easting.abs() <= maxMeters) || !(northing.abs() <= maxMeters)) {
      throw GeospatialFailure.invalidProjected;
    }
  }

  // Setengah keliling bumi. Angka yang lebih besar pasti salah.
  static const maxMeters = 2e7;

  // Jarak ke timur dalam meter, dihitung dari asal semu zona.
  final double easting;

  // Jarak ke utara dalam meter, dihitung dari asal semu zona.
  final double northing;

  // Zona sebagai identitas sistem koordinat.
  final Tm3Zone zone;

  // Dua titik sama jika zona dan kedua angkanya sama.
  @override
  bool operator ==(Object other) =>
      other is ProjectedCoordinate &&
      other.zone == zone &&
      other.easting == easting &&
      other.northing == northing;

  // Kode pembanding yang sesuai dengan aturan di atas.
  @override
  int get hashCode => Object.hash(zone, easting, northing);

  // Tulisan untuk pesan tes dan pencarian masalah.
  @override
  String toString() =>
      'ProjectedCoordinate(E: $easting, N: $northing, EPSG:${zone.epsg})';
}
