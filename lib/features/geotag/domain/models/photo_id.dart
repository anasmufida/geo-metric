import 'dart:math';

// Panjang identitas dalam huruf heksadesimal.
const photoIdLength = 32;

// Membuat identitas acak 128 bit. Dipakai juga sebagai nama berkas.
String newPhotoId() {
  final random = Random.secure();
  return [
    for (var i = 0; i < photoIdLength ~/ 2; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}
