import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../geotag/domain/models/photo_method.dart';
import 'vertex_source.dart';

// Titik foto yang bisa dipilih menjadi sudut atau dokumentasi.
// Hanya untuk dibaca, dan belum punya hubungan apa pun dengan bidang.
class PhotoCandidate {
  // Semua data wajib dikirim.
  const PhotoCandidate({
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

  // Nomor titik di peta. Bukan urutan sudut bidang.
  final int number;

  // Nama titik foto.
  final String name;

  // Letak titik dalam WGS84.
  final GeographicCoordinate position;

  // Cara letak di atas didapat.
  final PhotoMethod method;

  // Akurasi mendatar posisi HP dalam meter saat memotret.
  final double accuracy;

  // Waktu memotret, dalam UTC.
  final DateTime capturedAt;

  // Nama berkas fotonya. Berkasnya bisa saja sudah hilang.
  final String fileName;

  // Asal sudut yang memakai titik ini, beserta salinan keterangannya.
  PhotoSource get asSource => PhotoSource(
    photoId,
    method: method,
    accuracy: accuracy,
    capturedAt: capturedAt,
  );
}
