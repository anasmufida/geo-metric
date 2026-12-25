import '../models/new_parcel.dart';
import '../models/parcel.dart';

// Tempat menyimpan bidang. Semua kegagalannya berupa ParcelFailure.
abstract interface class ParcelRepository {
  // Menyimpan bidang utuh. Aman diulang dengan identitas yang sama.
  Future<void> save(NewParcel parcel);

  // Daftar ringkas dari yang terbaru, dikirim lagi setiap datanya berubah.
  Stream<List<ParcelSummary>> watchSummaries();

  // Semua bidang beserta batasnya, untuk digambar di peta.
  Stream<List<Parcel>> watchAll();

  // Satu bidang. Null jika tidak ada atau sudah dihapus.
  Stream<Parcel?> watchById(String id);

  // Mengganti nama tanpa menyentuh batas dan ukuran.
  Future<void> rename(String id, String name);

  // Menghapus bidang dan sudutnya. Titik foto tidak ikut terhapus.
  Future<void> delete(String id);
}
