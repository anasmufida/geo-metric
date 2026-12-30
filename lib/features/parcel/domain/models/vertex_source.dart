import '../../../geotag/domain/models/photo_method.dart';

// Asal satu sudut bidang. Hanya keterangan, tidak dipakai dalam perhitungan.
sealed class VertexSource {
  const VertexSource();
}

// Banyaknya sudut yang letaknya perkiraan dari Estimasi Objek.
int estimatesIn(Iterable<VertexSource> sources) => sources
    .where((source) => source is PhotoSource && source.isEstimate)
    .length;

// Sudut yang ditandai langsung di peta.
class ManualSource extends VertexSource {
  const ManualSource();

  // Semua sudut manual punya asal yang sama.
  @override
  bool operator ==(Object other) => other is ManualSource;

  @override
  int get hashCode => (ManualSource).hashCode;
}

// Sudut yang koordinatnya disalin dari titik foto.
class PhotoSource extends VertexSource {
  const PhotoSource(
    this.photoId, {
    this.method = PhotoMethod.direct,
    this.accuracy,
    this.capturedAt,
  });

  // Identitas titik foto. Null jika titik fotonya sudah dihapus.
  final String? photoId;

  // Cara letak fotonya didapat, disalin saat dipilih.
  final PhotoMethod method;

  // Akurasi mendatar posisi HP dalam meter, disalin saat dipilih.
  // Null berarti tidak diketahui. Tetap ada setelah titik fotonya dihapus.
  final double? accuracy;

  // Waktu memotret dalam UTC, disalin saat dipilih. Null jika tidak diketahui.
  final DateTime? capturedAt;

  // Tanda letaknya perkiraan, bukan posisi HP. Akurasi di atas tidak
  // menggambarkan ketelitian sudut seperti ini.
  bool get isEstimate => method == PhotoMethod.offset;

  // Tanda titik fotonya sudah tidak ada. Asalnya tetap dari foto.
  bool get isDeleted => photoId == null;

  // Dua asal sama jika titik foto dan keterangan yang disalin sama.
  @override
  bool operator ==(Object other) =>
      other is PhotoSource &&
      other.photoId == photoId &&
      other.method == method &&
      other.accuracy == accuracy &&
      other.capturedAt == capturedAt;

  @override
  int get hashCode =>
      Object.hash(PhotoSource, photoId, method, accuracy, capturedAt);
}
