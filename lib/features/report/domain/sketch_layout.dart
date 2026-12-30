import 'dart:math';

import '../../../core/geospatial/models/projected_coordinate.dart';

// Letak setiap bagian sketsa di dalam sebuah kotak gambar.
// Titik nol di kiri atas, dan utara grid selalu ke atas.
class SketchLayout {
  // Dibuat lewat fit.
  const SketchLayout._({
    required this.points,
    required this.markers,
    required this.sides,
    required this.barMeters,
    required this.barWidth,
  });

  // Mengatur bidang supaya muat tanpa mengubah perbandingan sisinya.
  factory SketchLayout.fit(
    List<ProjectedCoordinate> vertices, {
    required double width,
    required double height,
    // Garis tengah lingkaran nomor sudut.
    required double markerSize,
    // Ukuran kotak tulisan panjang sisi.
    required double labelWidth,
    required double labelHeight,
  }) {
    final eastings = vertices.map((vertex) => vertex.easting);
    final northings = vertices.map((vertex) => vertex.northing);
    final west = eastings.reduce(min);
    final south = northings.reduce(min);
    final spanEast = eastings.reduce(max) - west;
    final spanNorth = northings.reduce(max) - south;
    // Sisakan tempat supaya nomor dan tulisan di tepi tidak terpotong.
    final marginX = max(markerSize, labelWidth) / 2;
    final marginY = max(markerSize, labelHeight) / 2;
    // Skala mendatar dan tegak selalu sama, jadi pakai yang paling kecil.
    final scale = min(
      (width - marginX * 2) / spanEast,
      (height - marginY * 2) / spanNorth,
    );
    final left = (width - spanEast * scale) / 2;
    final bottom = (height + spanNorth * scale) / 2;
    final points = [
      for (final vertex in vertices)
        Point(
          // Kurangi asal dulu, supaya angka jutaan tidak membuang digit kecil.
          left + (vertex.easting - west) * scale,
          bottom - (vertex.northing - south) * scale,
        ),
    ];
    final taken = <Rectangle<double>>[];
    final markers = <int>[
      for (final (index, point) in points.indexed)
        if (_claim(taken, point, markerSize, markerSize)) index,
    ];
    final meters = _roundLength(width / 3 / scale);
    return SketchLayout._(
      points: List.unmodifiable(points),
      markers: List.unmodifiable(markers),
      sides: List.unmodifiable(
        _placeSides(points, taken, markerSize, labelWidth, labelHeight),
      ),
      barMeters: meters,
      barWidth: meters * scale,
    );
  }

  // Letak semua sudut.
  final List<Point<double>> points;

  // Sudut yang nomornya muat, dihitung dari nol. Sisanya cukup titik.
  final List<int> markers;

  // Sisi yang tulisan panjangnya muat, beserta tengah tulisannya.
  final List<({int index, Point<double> center})> sides;

  // Jarak yang diwakili garis skala, dalam meter.
  final double barMeters;

  // Panjang garis skala di gambar.
  final double barWidth;

  // Menempatkan tulisan di tengah sisi, dimulai dari sisi terpanjang.
  static List<({int index, Point<double> center})> _placeSides(
    List<Point<double>> points,
    List<Rectangle<double>> taken,
    double markerSize,
    double labelWidth,
    double labelHeight,
  ) {
    double drawn(int i) =>
        points[i].distanceTo(points[(i + 1) % points.length]);
    final order = [for (var i = 0; i < points.length; i++) i]
      ..sort((a, b) {
        final longer = drawn(b).compareTo(drawn(a));
        // Urutan sudut memastikan hasilnya selalu sama.
        return longer != 0 ? longer : a.compareTo(b);
      });
    final placed = <({int index, Point<double> center})>[];
    for (final index in order) {
      // Sisi yang lebih pendek dari nomornya tidak terbaca.
      if (drawn(index) < markerSize) break;
      final next = points[(index + 1) % points.length];
      final center = Point(
        (points[index].x + next.x) / 2,
        (points[index].y + next.y) / 2,
      );
      if (_claim(taken, center, labelWidth, labelHeight)) {
        placed.add((index: index, center: center));
      }
    }
    return placed..sort((a, b) => a.index.compareTo(b.index));
  }

  // Memesan tempat untuk satu tulisan. False jika menimpa tulisan lain.
  static bool _claim(
    List<Rectangle<double>> taken,
    Point<double> center,
    double width,
    double height,
  ) {
    final box = Rectangle(
      center.x - width / 2,
      center.y - height / 2,
      width,
      height,
    );
    if (taken.any(box.intersects)) return false;
    taken.add(box);
    return true;
  }

  // Angka 1, 2, atau 5 kali pangkat sepuluh yang masih muat.
  static double _roundLength(double longest) {
    final base = pow(10, (log(longest) / ln10).floor()).toDouble();
    return base *
        [5, 2, 1].firstWhere((step) => step * base <= longest * 1.000001);
  }
}
