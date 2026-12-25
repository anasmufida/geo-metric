import 'dart:math';

// Membuat identitas acak 128 bit dalam 32 huruf heksadesimal.
String newParcelId() {
  final random = Random.secure();
  return [
    for (var i = 0; i < 16; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}
