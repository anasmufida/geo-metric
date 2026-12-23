import 'dart:typed_data';

// Peran satu baris tulisan di foto.
enum StampStyle {
  // Baris kecil berwarna hijau muda, misalnya mutu posisi.
  status,
  // Baris paling besar, misalnya koordinat.
  main,
  // Baris kecil biasa.
  detail,
}

// Satu baris tulisan yang dicetak ke foto.
typedef StampLine = ({String text, StampStyle style});

// Foto yang sudah diberi tulisan, dalam format JPEG.
typedef StampedImage = ({Uint8List bytes, int width, int height});

// Berkas masukan bukan gambar atau tidak bisa diolah.
class StampFailure implements Exception {
  const StampFailure();
}

// Kontrak pencetak tulisan ke piksel foto.
abstract interface class PhotoStamper {
  // Membaca foto, menegakkannya, mencetak tulisan, lalu membuat JPEG baru.
  // Kegagalan dilempar sebagai StampFailure.
  Future<StampedImage> stamp(String path, List<StampLine> lines);
}
