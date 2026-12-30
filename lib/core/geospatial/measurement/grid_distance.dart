import 'dart:math';

import '../models/geospatial_failure.dart';
import '../models/projected_coordinate.dart';

// Jarak lurus dua titik di bidang TM-3 dalam meter.
double gridDistance(ProjectedCoordinate a, ProjectedCoordinate b) {
  // Angka dari zona berbeda punya asal yang berbeda.
  if (a.zone != b.zone) throw GeospatialFailure.mixedZones;
  final east = b.easting - a.easting;
  final north = b.northing - a.northing;
  // Sisi miring segitiga siku-siku.
  return sqrt(east * east + north * north);
}
