import 'dart:typed_data';

// Satu berkas yang siap ditulis.
typedef ExportFile = ({String name, Uint8List bytes});

// Penyebab berkas ekspor gagal ditulis.
enum ExportStorageFailure implements Exception {
  // Ruang penyimpanan HP habis.
  full,
  // Folder tidak bisa ditulis, atau berkasnya tidak utuh.
  unavailable,
}

// Kontrak penyimpanan berkas ekspor di folder sementara milik aplikasi.
abstract interface class ExportStorage {
  // Menulis semua berkas sebagai satu paket, lalu mengembalikan lokasinya.
  // Jika satu berkas gagal, tidak ada berkas yang tersisa.
  Future<List<String>> write(List<ExportFile> files);

  // Membuang paket yang batal dipakai. Kegagalannya diabaikan.
  Future<void> discard(List<String> paths);
}
