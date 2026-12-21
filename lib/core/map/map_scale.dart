import 'dart:math';

// Skala peta: jarak yang mudah dibaca dan panjang garisnya di layar.
class MapScale {
  // Kedua data wajib dikirim.
  const MapScale({required this.meters, required this.width});

  // Jarak di permukaan bumi.
  final double meters;

  // Panjang garis di layar, dalam piksel logis.
  final double width;

  // Keliling bumi di khatulistiwa pada proyeksi peta web.
  static const _earthCircumference = 2 * pi * 6378137;

  // Lebar dunia pada zoom 0, sama dengan ukuran satu tile.
  static const _worldWidth = 256;

  // Menghitung jarak nyata untuk satu piksel.
  static double metersPerPixel({
    required double latitude,
    required double zoom,
  }) =>
      // Peta web makin melebar menjauhi khatulistiwa, jadi dikalikan cosinus.
      _earthCircumference *
      cos(latitude * pi / 180) /
      (_worldWidth * pow(2, zoom));

  // Memilih jarak bulat terbesar yang garisnya masih muat.
  factory MapScale.fit({
    required double latitude,
    required double zoom,
    required double maxWidth,
  }) {
    final perPixel = metersPerPixel(latitude: latitude, zoom: zoom);
    // Jarak terpanjang yang bisa digambar.
    final longest = perPixel * maxWidth;
    // Pangkat sepuluh di bawahnya, misalnya 100 untuk 340.
    final base = pow(10, (log(longest) / ln10).floor()).toDouble();
    // Pakai angka depan 5, 2, atau 1 agar mudah dibaca.
    final step = [5, 2, 1].firstWhere((step) => step * base <= longest);
    final meters = step * base;
    return MapScale(meters: meters, width: meters / perPixel);
  }

  // Tulisan jarak dengan satuan yang sesuai.
  String get label {
    if (meters >= 1000) return '${(meters / 1000).round()} km';
    // Di bawah 1 meter, tulis dalam sentimeter.
    if (meters < 1) return '${(meters * 100).round()} cm';
    return '${meters.round()} m';
  }
}
