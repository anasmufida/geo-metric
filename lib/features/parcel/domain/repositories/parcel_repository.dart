import '../models/documentation_photo.dart';
import '../models/new_parcel.dart';
import '../models/parcel.dart';

// Isi lengkap satu bidang pada satu saat.
typedef ParcelRecord = ({
  Parcel parcel,
  List<DocumentationPhoto> documentation,
});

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

  // Membaca bidang dan foto dokumentasinya sekali, dari keadaan yang sama.
  // Null jika tidak ada atau sudah dihapus.
  Future<ParcelRecord?> read(String id);

  // Mengganti nama tanpa menyentuh batas dan ukuran.
  Future<void> rename(String id, String name);

  // Menghapus bidang, sudut, dan relasi fotonya.
  // Titik foto tidak ikut terhapus.
  Future<void> delete(String id);

  // Foto dokumentasi satu bidang dari yang terbaru.
  Stream<List<DocumentationPhoto>> watchDocumentation(String parcelId);

  // Menautkan foto sebagai dokumentasi, semuanya atau tidak sama sekali.
  // Foto yang sudah tertaut dilewati.
  Future<void> addDocumentation(String parcelId, Set<String> photoIds);

  // Melepas foto dari bidang. Titik foto dan berkasnya tetap ada.
  Future<void> removeDocumentation(String parcelId, String photoId);
}
