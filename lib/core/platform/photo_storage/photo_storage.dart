import 'dart:typed_data';

// Tempat sebuah berkas foto berada.
enum PhotoPlace {
  // Baru ditulis dan belum dipakai.
  staged,
  // Foto yang sudah jadi.
  kept,
  // Menunggu dihapus.
  trashed,
}

// Satu berkas foto yang ditemukan di penyimpanan.
typedef StoredPhoto = ({String name, PhotoPlace place, DateTime changedAt});

// Kontrak penyimpanan berkas foto di folder pribadi aplikasi.
// Semua nama berupa nama berkas saja. Kegagalannya PhotoStorageFailure.
abstract interface class PhotoStorage {
  // Menulis berkas ke folder sementara sampai benar-benar sampai di disk.
  Future<void> stage(String name, Uint8List bytes);

  // Memindahkan berkas sementara menjadi foto jadi, sekaligus atau tidak.
  Future<void> promote(String name);

  // Lokasi lengkap foto jadi. Null jika tidak ada.
  Future<String?> locate(String name);

  // Memindahkan foto jadi ke tempat hapus. Foto yang tidak ada dilewati.
  Future<void> trash(String name);

  // Mengembalikan foto dari tempat hapus.
  Future<void> restore(String name);

  // Menghapus berkas dari satu tempat. Berkas yang tidak ada dilewati.
  Future<void> remove(String name, PhotoPlace place);

  // Mendaftar berkas buatan aplikasi. Berkas lain tidak disebut.
  Future<List<StoredPhoto>> list();
}
