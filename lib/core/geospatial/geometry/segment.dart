import 'dart:math';

import '../measurement/grid_distance.dart';
import '../models/projected_coordinate.dart';

// Hubungan dua sisi yang tidak bertetangga.
enum SegmentRelation {
  // Tidak bertemu.
  separate,

  // Saling memotong di bagian dalam.
  crossing,

  // Bertemu di satu titik, dan titik itu ujung salah satu sisi.
  touching,

  // Berimpit di sepanjang garis.
  overlapping,
}

// Perkalian silang dari a ke b dan c, dalam meter persegi.
// Positif jika c di kiri garis a-b, negatif di kanan, nol jika segaris.
double orientation(
  ProjectedCoordinate a,
  ProjectedCoordinate b,
  ProjectedCoordinate c,
) =>
    (b.easting - a.easting) * (c.northing - a.northing) -
    (b.northing - a.northing) * (c.easting - a.easting);

// Jarak titik p ke bagian terdekat sisi a-b dalam meter.
double distanceToSegment(
  ProjectedCoordinate p,
  ProjectedCoordinate a,
  ProjectedCoordinate b,
) {
  final east = b.easting - a.easting;
  final north = b.northing - a.northing;
  final pointEast = p.easting - a.easting;
  final pointNorth = p.northing - a.northing;
  final squared = east * east + north * north;
  // Letak bayangan titik di sisi: 0 di ujung a, 1 di ujung b.
  final share = squared == 0
      ? 0.0
      : ((pointEast * east + pointNorth * north) / squared).clamp(0.0, 1.0);
  final dx = pointEast - share * east;
  final dy = pointNorth - share * north;
  return sqrt(dx * dx + dy * dy);
}

// Menentukan hubungan sisi a-b dan c-d. Toleransi dalam meter.
SegmentRelation relateSegments(
  ProjectedCoordinate a,
  ProjectedCoordinate b,
  ProjectedCoordinate c,
  ProjectedCoordinate d, {
  required double tolerance,
}) {
  // Kumpulkan ujung yang menempel di sisi lawannya.
  final contacts = [
    for (final point in [a, b])
      if (distanceToSegment(point, c, d) <= tolerance) point,
    for (final point in [c, d])
      if (distanceToSegment(point, a, b) <= tolerance) point,
  ];
  if (contacts.isNotEmpty) {
    // Dua titik temu yang berjauhan berarti kedua sisi berimpit.
    final isLong = contacts.any(
      (point) => gridDistance(point, contacts.first) > 2 * tolerance,
    );
    return isLong ? SegmentRelation.overlapping : SegmentRelation.touching;
  }
  // Berpotongan jika ujung setiap sisi terpisah oleh sisi lawannya.
  final isCrossing =
      _areOpposite(orientation(a, b, c), orientation(a, b, d)) &&
      _areOpposite(orientation(c, d, a), orientation(c, d, b));
  return isCrossing ? SegmentRelation.crossing : SegmentRelation.separate;
}

// Bandingkan tandanya, bukan hasil kalinya yang bisa menjadi nol.
bool _areOpposite(double a, double b) => (a > 0 && b < 0) || (a < 0 && b > 0);
