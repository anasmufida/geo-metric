import '../../../../core/geospatial/models/geographic_coordinate.dart';
import 'vertex_source.dart';

// Satu sudut bidang: letaknya sendiri dan keterangan asalnya.
class ParcelCorner {
  // Kedua data wajib dikirim.
  const ParcelCorner({required this.position, required this.source});

  // Salinan letak. Tidak ikut berubah saat titik fotonya berubah.
  final GeographicCoordinate position;

  // Asal letak di atas.
  final VertexSource source;
}
