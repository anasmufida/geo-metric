import 'package:geo_metric/core/geospatial/geometry/simple_polygon.dart';
import 'package:geo_metric/core/geospatial/models/projected_coordinate.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';

// Titik contoh di zona 49.1.
ProjectedCoordinate at(
  double easting,
  double northing, [
  Tm3Zone zone = Tm3Zone.zone49_1,
]) => ProjectedCoordinate(easting: easting, northing: northing, zone: zone);

// Mengubah pasangan angka menjadi sudut, boleh digeser.
List<ProjectedCoordinate> ring(
  List<(double, double)> points, {
  double east = 0,
  double north = 0,
}) => [for (final (e, n) in points) at(e + east, n + north)];

// Memeriksa bentuk yang harus sah, lalu mengambil bidangnya.
SimplePolygon polygon(List<ProjectedCoordinate> vertices) =>
    (SimplePolygon.check(vertices) as ValidPolygon).polygon;

// Persegi panjang 120 x 80 meter.
const rectangle = [(0.0, 0.0), (120.0, 0.0), (120.0, 80.0), (0.0, 80.0)];

// Segitiga siku-siku 120 x 80 meter.
const triangle = [(0.0, 0.0), (120.0, 0.0), (0.0, 80.0)];

// Bentuk C yang terbuka ke timur.
const letterC = [
  (0.0, 0.0),
  (100.0, 0.0),
  (100.0, 20.0),
  (20.0, 20.0),
  (20.0, 80.0),
  (100.0, 80.0),
  (100.0, 100.0),
  (0.0, 100.0),
];
