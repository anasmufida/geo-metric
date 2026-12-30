import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/features/report/domain/sketch_layout.dart';

import '../../core/geospatial/shapes.dart';
import 'report_fixture.dart';

void main() {
  SketchLayout fit(
    List<(double, double)> shape, {
    double width = 300,
    double height = 200,
  }) => SketchLayout.fit(
    ring(shape, east: 293800, north: 648600),
    width: width,
    height: height,
    markerSize: 20,
    labelWidth: 50,
    labelHeight: 14,
  );

  for (final MapEntry(key: name, value: shape) in {
    'persegi panjang': rectangle,
    'memanjang': [(0.0, 0.0), (2000.0, 0.0), (2000.0, 5.0), (0.0, 5.0)],
    'sangat kecil': [(0.0, 0.0), (0.5, 0.0), (0.5, 0.4)],
    'cekung': letterC,
    'seribu sudut': manyCorners(1000),
  }.entries) {
    test('$name: muat dan perbandingan sisinya tetap', () {
      final layout = fit(shape);
      for (final point in layout.points) {
        expect(point.x, inInclusiveRange(0, 300));
        expect(point.y, inInclusiveRange(0, 200));
      }
      // Perbandingan jarak di gambar dan di lapangan sama untuk semua sisi.
      final scale = layout.barWidth / layout.barMeters;
      for (var i = 0; i < min(shape.length, 50); i++) {
        final next = (i + 1) % shape.length;
        final real = sqrt(
          pow(shape[next].$1 - shape[i].$1, 2) +
              pow(shape[next].$2 - shape[i].$2, 2),
        );
        expect(
          layout.points[i].distanceTo(layout.points[next]),
          closeTo(real * scale, 1e-6),
        );
      }
      expect(layout.barWidth, lessThanOrEqualTo(300 / 3 + 1e-3));
    });
  }

  test('utara berada di atas dan timur di kanan', () {
    final points = fit(rectangle).points;
    expect(points[1].x, greaterThan(points[0].x));
    expect(points[3].y, lessThan(points[0].y));
  });

  test('persegi panjang menampilkan semua nomor dan sisi', () {
    final layout = fit(rectangle);
    expect(layout.markers, [0, 1, 2, 3]);
    expect([for (final side in layout.sides) side.index], [0, 1, 2, 3]);
    expect(layout.barMeters, 20);
  });

  test('tulisan yang bertumpuk tidak ditampilkan', () {
    final layout = fit(manyCorners(1000));
    expect(layout.markers.length, lessThan(100));
    for (final a in layout.markers) {
      for (final b in layout.markers) {
        if (a == b) continue;
        final gap = layout.points[a] - layout.points[b];
        expect(max(gap.x.abs(), gap.y.abs()), greaterThanOrEqualTo(20 - 1e-9));
      }
    }
  });
}
