import '../../../../core/geospatial/models/geographic_coordinate.dart';

// Titik foto yang bisa dipilih menjadi sudut. Hanya untuk dibaca.
class PhotoCandidate {
  // Semua data wajib dikirim.
  const PhotoCandidate({
    required this.photoId,
    required this.number,
    required this.name,
    required this.position,
  });

  // Identitas titik foto.
  final String photoId;

  // Nomor titik di peta. Bukan urutan sudut bidang.
  final int number;

  // Nama titik foto.
  final String name;

  // Letak titik dalam WGS84.
  final GeographicCoordinate position;
}
