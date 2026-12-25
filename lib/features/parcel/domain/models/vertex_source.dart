// Asal satu sudut bidang. Hanya keterangan, tidak dipakai dalam perhitungan.
sealed class VertexSource {
  const VertexSource();
}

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
  const PhotoSource(this.photoId);

  // Identitas titik foto. Null jika titik fotonya sudah dihapus.
  final String? photoId;

  // Tanda titik fotonya sudah tidak ada. Asalnya tetap dari foto.
  bool get isDeleted => photoId == null;

  // Dua asal sama jika menunjuk titik foto yang sama.
  @override
  bool operator ==(Object other) =>
      other is PhotoSource && other.photoId == photoId;

  @override
  int get hashCode => Object.hash(PhotoSource, photoId);
}
