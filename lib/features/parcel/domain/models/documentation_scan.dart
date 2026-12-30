import '../../../../core/geospatial/geometry/point_in_polygon.dart';
import '../../../../core/geospatial/geometry/simple_polygon.dart';
import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/models/geospatial_failure.dart';
import '../../../../core/geospatial/projection/tm3_transformer.dart';
import '../../../../core/geospatial/projection/tm3_zone.dart';
import '../documentation_policy.dart';
import 'parcel_failure.dart';
import 'photo_candidate.dart';

// Satu foto yang boleh dipilih sebagai dokumentasi. Belum menjadi relasi.
class DocumentationCandidate {
  // Semua data wajib dikirim.
  const DocumentationCandidate({
    required this.photo,
    required this.location,
    required this.isLinked,
  });

  // Titik fotonya.
  final PhotoCandidate photo;

  // Letaknya terhadap bidang. Hanya di dalam atau tepat di batas.
  final PointLocation location;

  // Tanda foto sudah menjadi dokumentasi bidang ini.
  final bool isLinked;
}

// Hasil memeriksa letak semua titik foto terhadap satu bidang.
class DocumentationScan {
  // Dibuat lewat factory di bawah.
  const DocumentationScan._({
    required this.candidates,
    required this.outsideCount,
    required this.failedCount,
  });

  // Memeriksa setiap foto di zona yang sama dengan bidangnya.
  factory DocumentationScan.of({
    required List<GeographicCoordinate> vertices,
    // Zona yang dipakai saat bidang diukur. Tidak dipilih ulang.
    required Tm3Zone zone,
    required List<PhotoCandidate> photos,
    // Foto yang sudah tertaut ke bidang ini.
    Set<String> linkedIds = const {},
  }) {
    // Batas bidang cukup diproyeksikan sekali untuk semua foto.
    final polygon = _polygon(vertices, zone);
    final candidates = <DocumentationCandidate>[];
    var outsideCount = 0;
    var failedCount = 0;
    for (final photo in photos) {
      final location = _locate(photo.position, polygon);
      if (location == null) {
        failedCount++;
      } else if (canDocument(location)) {
        candidates.add(
          DocumentationCandidate(
            photo: photo,
            location: location,
            isLinked: linkedIds.contains(photo.photoId),
          ),
        );
      } else {
        outsideCount++;
      }
    }
    return DocumentationScan._(
      candidates: List.unmodifiable(candidates),
      outsideCount: outsideCount,
      failedCount: failedCount,
    );
  }

  // Foto yang boleh dipilih, urutannya sama dengan daftar yang dikirim.
  final List<DocumentationCandidate> candidates;

  // Jumlah foto di luar bidang.
  final int outsideCount;

  // Jumlah foto yang letaknya tidak bisa dihitung. Bukan berarti di luar.
  final int failedCount;

  // Mengubah batas ke meter dan memastikan bentuknya sah.
  static SimplePolygon _polygon(
    List<GeographicCoordinate> vertices,
    Tm3Zone zone,
  ) {
    try {
      final check = SimplePolygon.check([
        for (final vertex in vertices) Tm3Transformer.project(vertex, zone),
      ]);
      if (check is ValidPolygon) return check.polygon;
    } on GeospatialFailure {
      // Alasannya sama dengan bentuk yang tidak sah.
    }
    throw ParcelFailure.invalidBoundary;
  }

  // Letak satu foto. Null jika terlalu jauh untuk zona bidang ini.
  static PointLocation? _locate(
    GeographicCoordinate position,
    SimplePolygon polygon,
  ) {
    try {
      return locatePoint(
        Tm3Transformer.project(position, polygon.zone),
        polygon,
      );
    } on GeospatialFailure {
      return null;
    }
  }
}
