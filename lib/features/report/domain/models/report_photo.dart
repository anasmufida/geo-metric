import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../geotag/domain/models/photo_method.dart';

// Keadaan berkas foto saat laporan dibuat.
enum ReportPhotoState {
  // Berkasnya bisa dipakai.
  available,
  // Berkasnya sudah tidak ada.
  missing,
  // Berkasnya ada, tetapi bukan gambar yang bisa dibaca.
  unreadable,
}

// Salinan keterangan satu foto dokumentasi.
class ReportPhoto {
  // Semua data wajib dikirim.
  const ReportPhoto({
    required this.name,
    required this.position,
    this.method = PhotoMethod.direct,
    required this.accuracy,
    required this.capturedAt,
    required this.fileName,
    required this.state,
  });

  // Nama titik foto.
  final String name;

  // Letak titik foto dalam WGS84.
  final GeographicCoordinate position;

  // Cara letak di atas didapat.
  final PhotoMethod method;

  // Akurasi mendatar posisi HP dalam meter.
  final double accuracy;

  // Waktu memotret, dalam UTC.
  final DateTime capturedAt;

  // Nama berkas di folder foto aplikasi. Tidak ditulis di laporan.
  final String fileName;

  // Keadaan berkasnya.
  final ReportPhotoState state;

  // Tanda gambarnya bisa ikut di laporan.
  bool get isAvailable => state == ReportPhotoState.available;

  // Salinan dengan keadaan berkas yang baru diperiksa.
  ReportPhoto withState(ReportPhotoState state) => ReportPhoto(
    name: name,
    position: position,
    method: method,
    accuracy: accuracy,
    capturedAt: capturedAt,
    fileName: fileName,
    state: state,
  );
}
