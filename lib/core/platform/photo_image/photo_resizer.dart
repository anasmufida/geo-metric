import 'dart:typed_data';

// Berkas masukan bukan gambar atau tidak bisa diolah.
class ResizeFailure implements Exception {
  const ResizeFailure();
}

// Kontrak pembuat salinan kecil sebuah foto.
abstract interface class PhotoResizer {
  // Membaca foto lalu membuat JPEG kecil. Berkas aslinya tidak disentuh.
  // Kegagalan dilempar sebagai ResizeFailure.
  Future<Uint8List> resize(String path);
}
