import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../geotag/domain/models/photo_method.dart';

// Foto yang sudah ditautkan ke bidang sebagai dokumentasi.
// Berbeda dari calon, yang baru menjadi relasi setelah dipilih pengguna.
class DocumentationPhoto {
  // Semua data wajib dikirim.
  const DocumentationPhoto({
    required this.photoId,
    required this.number,
    required this.name,
    required this.position,
    this.method = PhotoMethod.direct,
    required this.accuracy,
    required this.capturedAt,
    required this.fileName,
  });

  // Identitas titik foto.
  final String photoId;

  // Nomor titik di peta.
  final int number;

  // Nama titik foto yang terbaru.
  final String name;

  // Letak titik foto dalam WGS84.
  final GeographicCoordinate position;

  // Cara letak di atas didapat.
  final PhotoMethod method;

  // Akurasi mendatar posisi HP dalam meter.
  final double accuracy;

  // Waktu memotret, dalam UTC.
  final DateTime capturedAt;

  // Nama berkas fotonya. Berkasnya bisa saja sudah hilang.
  final String fileName;
}
