import 'dart:math';

import '../models/geographic_coordinate.dart';
import '../models/geospatial_failure.dart';
import '../models/projected_coordinate.dart';
import 'tm3_zone.dart';
import 'transverse_mercator.dart';

// Hasil proyeksi sudut bidang ke satu zona.
typedef ProjectedVertices = ({
  List<ProjectedCoordinate> vertices,
  Tm3Zone zone,
  bool crossesBoundary,
});

// Mengubah WGS84 menjadi TM-3 dan sebaliknya.
// Datum DGN95 dianggap berimpit dengan WGS84, ketelitian anggapannya 1 meter.
abstract final class Tm3Transformer {
  // Jarak terjauh dari meridian tengah dalam derajat.
  static const maxReach = 3.0;

  // Memproyeksikan satu titik ke zona yang diminta.
  static ProjectedCoordinate project(GeographicCoordinate point, Tm3Zone zone) {
    final delta = point.longitude - zone.centralMeridian;
    // Makin jauh dari tengah, makin besar perubahan ukurannya.
    if (delta.abs() > maxReach) throw GeospatialFailure.outsideZoneReach;
    final flat = TransverseMercator.forward(
      latitude: _toRadians(point.latitude),
      deltaLongitude: _toRadians(delta),
      scale: Tm3Zone.scaleFactor,
    );
    return ProjectedCoordinate(
      // Geser asal supaya angkanya positif di Indonesia.
      easting: Tm3Zone.falseEasting + flat.x,
      northing: Tm3Zone.falseNorthing + flat.y,
      zone: zone,
    );
  }

  // Mengembalikan titik TM-3 ke derajat WGS84.
  static GeographicCoordinate unproject(ProjectedCoordinate point) {
    final angle = TransverseMercator.inverse(
      x: point.easting - Tm3Zone.falseEasting,
      y: point.northing - Tm3Zone.falseNorthing,
      scale: Tm3Zone.scaleFactor,
    );
    final delta = _toDegrees(angle.deltaLongitude);
    // Penolakan yang sama dengan arah maju, termasuk untuk NaN.
    // Kelonggaran kecil menampung pembulatan tepat di batas.
    if (!(delta.abs() <= maxReach + 1e-9)) {
      throw GeospatialFailure.outsideZoneReach;
    }
    return GeographicCoordinate(
      latitude: _toDegrees(angle.latitude),
      longitude: point.zone.centralMeridian + delta,
    );
  }

  // Memproyeksikan semua sudut bidang ke satu zona yang sama.
  static ProjectedVertices projectVertices(
    List<GeographicCoordinate> vertices,
  ) {
    final selection = Tm3Zone.forVertices(vertices);
    return (
      vertices: [for (final point in vertices) project(point, selection.zone)],
      zone: selection.zone,
      crossesBoundary: selection.crossesBoundary,
    );
  }

  // Fungsi sudut memakai radian, sedangkan koordinat memakai derajat.
  static double _toRadians(double degrees) => degrees * pi / 180;
  static double _toDegrees(double radians) => radians * 180 / pi;
}
