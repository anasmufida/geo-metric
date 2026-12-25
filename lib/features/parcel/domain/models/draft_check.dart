import '../../../../core/geospatial/geometry/simple_polygon.dart';
import '../../../../core/geospatial/measurement/polygon_area.dart';
import '../../../../core/geospatial/measurement/polygon_perimeter.dart';
import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/models/geospatial_failure.dart';
import '../../../../core/geospatial/projection/tm3_transformer.dart';
import '../../../../core/geospatial/projection/tm3_zone.dart';

// Hasil pemeriksaan draf. Ukuran hanya ada di DraftMeasured.
sealed class DraftCheck {
  const DraftCheck();

  // Mengubah derajat ke meter, memeriksa bentuk, lalu mengukur.
  factory DraftCheck.of(List<GeographicCoordinate> points) {
    if (points.isEmpty) return const DraftIncomplete(0);
    final ProjectedVertices projected;
    try {
      // Semua sudut selalu dihitung ulang di satu zona.
      projected = Tm3Transformer.projectVertices(points);
    } on GeospatialFailure catch (failure) {
      return DraftFailed(failure);
    }
    // Draf tidak punya sudut penutup, jadi ujung yang sama adalah kesalahan.
    if (points.length > 2 && points.first == points.last) {
      return DraftRejected(ZeroLengthEdge(points.length - 1));
    }
    return switch (SimplePolygon.check(projected.vertices)) {
      InsufficientVertices() => DraftIncomplete(points.length),
      final InvalidPolygon reason => DraftRejected(reason),
      ValidPolygon(:final polygon) => DraftMeasured(
        zone: projected.zone,
        crossesBoundary: projected.crossesBoundary,
        area: polygonArea(polygon),
        perimeter: polygonPerimeter(polygon),
      ),
    };
  }
}

// Titiknya belum cukup untuk membentuk bidang.
class DraftIncomplete extends DraftCheck {
  const DraftIncomplete(this.count);

  // Jumlah titik sekarang. Nol berarti draf masih kosong.
  final int count;
}

// Koordinatnya tidak bisa diubah ke TM-3.
class DraftFailed extends DraftCheck {
  const DraftFailed(this.failure);

  // Alasan dari mesin hitung.
  final GeospatialFailure failure;
}

// Bentuknya tidak sah.
class DraftRejected extends DraftCheck {
  const DraftRejected(this.reason);

  // Alasan beserta nomor sudut atau sisinya.
  final InvalidPolygon reason;
}

// Bentuknya sah dan sudah diukur.
class DraftMeasured extends DraftCheck {
  const DraftMeasured({
    required this.zone,
    required this.crossesBoundary,
    required this.area,
    required this.perimeter,
  });

  // Zona TM-3 yang dipakai untuk semua sudut.
  final Tm3Zone zone;

  // Tanda bidang melintasi batas dua zona.
  final bool crossesBoundary;

  // Luas dalam meter persegi, belum dibulatkan.
  final double area;

  // Keliling dalam meter, belum dibulatkan.
  final double perimeter;
}
