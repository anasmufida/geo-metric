import '../models/geospatial_failure.dart';
import '../models/projected_coordinate.dart';
import 'segment.dart';
import 'simple_polygon.dart';

// Letak titik terhadap bidang. Batas tidak digabung dengan dalam atau luar.
enum PointLocation { inside, outside, boundary }

// Jarak ke sisi yang masih disebut tepat di batas, dalam meter.
// Menampung pembulatan koordinat, bukan kesalahan GPS.
const boundaryTolerance = 0.01;

// Menentukan letak titik memakai sinar mendatar ke arah timur.
PointLocation locatePoint(ProjectedCoordinate point, SimplePolygon polygon) {
  if (point.zone != polygon.zone) throw GeospatialFailure.mixedZones;
  final vertices = polygon.vertices;
  var isInside = false;
  for (var i = 0; i < vertices.length; i++) {
    final a = vertices[i];
    final b = vertices[(i + 1) % vertices.length];
    // Periksa batas dulu, karena sinar tidak pasti hasilnya di sana.
    if (distanceToSegment(point, a, b) <= boundaryTolerance) {
      return PointLocation.boundary;
    }
    // Ujung bawah dihitung dan ujung atas tidak, supaya sudut dihitung sekali.
    // Sisi mendatar otomatis dilewati.
    final isAcross =
        (a.northing > point.northing) != (b.northing > point.northing);
    if (!isAcross) continue;
    // Sisi berada di timur titik jika titik di kiri sisi yang naik.
    final isLeft = orientation(a, b, point) > 0;
    final isRising = b.northing > a.northing;
    // Setiap sisi yang dilewati membalik keadaan dalam dan luar.
    if (isLeft == isRising) isInside = !isInside;
  }
  return isInside ? PointLocation.inside : PointLocation.outside;
}
