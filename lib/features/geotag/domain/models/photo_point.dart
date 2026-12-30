import '../../../../core/geospatial/models/geographic_coordinate.dart';
import 'device_fix.dart';
import 'photo_method.dart';
import 'photo_offset.dart';

// Satu titik foto yang tersimpan. Isi gambarnya tidak ikut dibaca.
class PhotoPoint {
  // Semua data wajib dikirim.
  const PhotoPoint({
    required this.id,
    required this.number,
    required this.name,
    required this.offset,
    required this.position,
    required this.accuracy,
    required this.fixSource,
    required this.fixedAt,
    required this.capturedAt,
    required this.fileName,
    required this.width,
    required this.height,
    required this.createdAt,
    required this.updatedAt,
  });

  // Identitas yang tidak pernah berubah.
  final String id;

  // Nomor di peta. Tidak berubah walaupun titik lain dihapus.
  final int number;

  // Nama dari pengguna.
  final String name;

  // Catatan estimasi. Null jika letaknya adalah posisi HP.
  final PhotoOffset? offset;

  // Asal koordinat.
  PhotoMethod get method =>
      offset == null ? PhotoMethod.direct : PhotoMethod.offset;

  // Letak titik dalam WGS84, tanpa pembulatan.
  final GeographicCoordinate position;

  // Akurasi mendatar posisi HP dalam meter. Bukan ketelitian objek.
  final double accuracy;

  // Cara posisi diminta dari HP.
  final FixSource fixSource;

  // Waktu posisi diukur, dalam UTC.
  final DateTime fixedAt;

  // Waktu perintah memotret dikirim, dalam UTC.
  final DateTime capturedAt;

  // Nama berkas di folder foto milik aplikasi, bukan lokasi lengkap.
  final String fileName;

  // Ukuran gambar dalam piksel.
  final int width;
  final int height;

  // Waktu disimpan, dalam UTC.
  final DateTime createdAt;

  // Waktu nama terakhir diubah, dalam UTC.
  final DateTime updatedAt;

  // Selisih waktu foto dan posisi. Positif jika posisi diukur lebih dulu.
  Duration get fixLag => capturedAt.difference(fixedAt);
}
