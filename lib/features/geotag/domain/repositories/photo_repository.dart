import '../models/new_photo.dart';
import '../models/photo_point.dart';

// Tempat menyimpan titik foto. Semua kegagalannya berupa PhotoFailure.
abstract interface class PhotoRepository {
  // Menyimpan berkas dan datanya. Selesai hanya jika keduanya sudah ada.
  // Aman diulang dengan identitas yang sama.
  Future<PhotoPoint> save(NewPhoto photo, PhotoImage image);

  // Semua titik dari yang terbaru, dikirim lagi setiap datanya berubah.
  Stream<List<PhotoPoint>> watchAll();

  // Satu titik. Null jika tidak ada atau sudah dihapus.
  Stream<PhotoPoint?> watchById(String id);

  // Lokasi berkas untuk ditampilkan. Null jika berkasnya hilang.
  Future<String?> locate(String fileName);

  // Mengganti nama tanpa menyentuh berkas dan koordinat.
  Future<void> rename(String id, String name);

  // Menghapus data dan berkasnya. Bidang tidak ikut berubah.
  Future<void> delete(String id);

  // Merapikan sisa penyimpanan atau penghapusan yang terputus.
  Future<void> reconcile();
}
