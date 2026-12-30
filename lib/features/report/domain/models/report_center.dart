import '../../../../core/geospatial/geometry/interior_point.dart';
import '../../../../core/geospatial/geometry/point_in_polygon.dart';
import '../../../../core/geospatial/geometry/polygon_centroid.dart';
import '../../../../core/geospatial/geometry/simple_polygon.dart';
import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/projection/tm3_transformer.dart';

// Titik pusat bidang dan titik yang dipakai untuk membuka peta.
class ReportCenter {
  // Dibuat lewat factory di bawah.
  const ReportCenter._({
    required this.centroid,
    required this.navigation,
    required this.isCentroidInside,
  });

  // Menghitung keduanya di meter TM-3, lalu mengubahnya ke derajat.
  factory ReportCenter.of(SimplePolygon polygon) {
    final centroid = polygonCentroid(polygon);
    final isInside = locatePoint(centroid, polygon) == PointLocation.inside;
    return ReportCenter._(
      centroid: Tm3Transformer.unproject(centroid),
      navigation: Tm3Transformer.unproject(
        // Titik pengganti hanya dipakai saat pusatnya jatuh di luar bidang.
        isInside ? centroid : interiorPoint(polygon),
      ),
      isCentroidInside: isInside,
    );
  }

  // Titik berat luas. Bisa berada di luar bidang cekung.
  final GeographicCoordinate centroid;

  // Titik yang selalu berada di dalam bidang.
  final GeographicCoordinate navigation;

  // Tanda kedua titik di atas sama.
  final bool isCentroidInside;
}
