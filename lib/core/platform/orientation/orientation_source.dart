import 'orientation_sample.dart';

// Kontrak pembaca arah HP. Semua kegagalannya berupa OrientationFailure.
abstract interface class OrientationSource {
  // Memeriksa sensor yang dibutuhkan. Selesai tanpa galat jika lengkap.
  // Lulus di sini belum berarti isinya sah, jadi bacaannya tetap diperiksa.
  Future<void> checkSupport();

  // Aliran bacaan. Sensor menyala saat didengarkan dan mati saat dibatalkan.
  Stream<OrientationSample> watch();

  // Selisih utara magnetik dan utara sebenarnya dalam derajat, positif ke
  // timur. Null jika sistem belum bisa menentukannya.
  Future<double?> declination({
    required double latitude,
    required double longitude,
  });
}
