import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/geometry/point_in_polygon.dart';
import 'package:geo_metric/core/geospatial/geometry/polygon_centroid.dart';
import 'package:geo_metric/core/geospatial/geometry/simple_polygon.dart';
import 'package:geo_metric/core/geospatial/measurement/grid_distance.dart';
import 'package:geo_metric/core/geospatial/measurement/polygon_area.dart';
import 'package:geo_metric/core/geospatial/measurement/polygon_perimeter.dart';
import 'package:geo_metric/core/geospatial/models/projected_coordinate.dart';

import 'shapes.dart';

// Banyaknya bentuk acak. Angka awal tetap supaya hasilnya bisa diulang.
const samples = 200;

void main() {
  late Random random;
  setUp(() => random = Random(20261229));

  double between(double low, double high) =>
      low + random.nextDouble() * (high - low);

  // Sudut acak mengelilingi satu pusat, jadi tidak pernah bersilangan.
  List<(double, double)> star() {
    final count = 3 + random.nextInt(12);
    return [
      for (var i = 0; i < count; i++)
        () {
          final angle = 2 * pi * (i + between(0.1, 0.9)) / count;
          final radius = between(20, 90);
          return (radius * cos(angle), radius * sin(angle));
        }(),
    ];
  }

  // Menggeser urutan supaya dimulai dari sudut lain.
  List<ProjectedCoordinate> rotate(List<ProjectedCoordinate> list, int by) => [
    ...list.skip(by),
    ...list.take(by),
  ];

  test('jarak simetris, tidak negatif, dan memenuhi segitiga', () {
    for (var i = 0; i < samples; i++) {
      final [a, b, c] = [
        for (var k = 0; k < 3; k++) at(between(-1e5, 1e6), between(0, 3e6)),
      ];
      expect(gridDistance(a, b), gridDistance(b, a));
      expect(gridDistance(a, b), greaterThanOrEqualTo(0));
      expect(gridDistance(a, a), 0);
      expect(
        gridDistance(a, c),
        lessThanOrEqualTo(gridDistance(a, b) + gridDistance(b, c) + 1e-8),
      );
    }
  });

  test('ukuran tidak bergantung arah, awal, dan letak', () {
    for (var i = 0; i < samples; i++) {
      final points = star();
      final base = polygon(ring(points));
      final area = polygonArea(base);
      final perimeter = polygonPerimeter(base);
      final center = polygonCentroid(base);
      expect(area, greaterThan(0));
      const east = 293768.0;
      const north = 1498518.0;
      final by = 1 + random.nextInt(points.length - 1);
      for (final (vertices, dx, dy) in [
        (ring(points).reversed.toList(), 0.0, 0.0),
        (rotate(ring(points), by), 0.0, 0.0),
        (ring(points, east: east, north: north), east, north),
      ]) {
        final shape = polygon(vertices);
        expect(polygonArea(shape), closeTo(area, 1e-6));
        expect(polygonPerimeter(shape), closeTo(perimeter, 1e-7));
        final moved = polygonCentroid(shape);
        expect(moved.easting - dx, closeTo(center.easting, 1e-7));
        expect(moved.northing - dy, closeTo(center.northing, 1e-7));
      }
    }
  });

  test('skala k mengubah keliling k kali dan luas k kuadrat kali', () {
    for (var i = 0; i < samples; i++) {
      final points = star();
      final k = between(0.5, 20);
      final base = polygon(ring(points));
      final scaled = polygon(
        ring([for (final (e, n) in points) (e * k, n * k)]),
      );
      final area = polygonArea(base) * k * k;
      expect(polygonArea(scaled), closeTo(area, area * 1e-12));
      final perimeter = polygonPerimeter(base) * k;
      expect(polygonPerimeter(scaled), closeTo(perimeter, perimeter * 1e-12));
    }
  });

  test('letak titik tidak berubah saat dibalik atau digeser bersama', () {
    final seen = <PointLocation>{};
    for (var i = 0; i < samples; i++) {
      final points = star();
      final (e, n) = (between(-90, 90), between(-90, 90));
      final expected = locatePoint(at(e, n), polygon(ring(points)));
      seen.add(expected);
      expect(
        locatePoint(at(e, n), polygon(ring(points).reversed.toList())),
        expected,
      );
      expect(
        locatePoint(
          at(e + 293768, n + 1498518),
          polygon(ring(points, east: 293768, north: 1498518)),
        ),
        expected,
      );
    }
    // Pastikan contoh acak memang memuat titik dalam dan luar.
    expect(seen, containsAll([PointLocation.inside, PointLocation.outside]));
  });

  test('sah atau tidaknya bidang tidak bergantung awal dan arah', () {
    var valid = 0;
    var crossed = 0;
    for (var i = 0; i < samples; i++) {
      // Titik bebas, sehingga banyak bentuknya bersilangan.
      final vertices = ring([
        for (var k = 0; k < 5; k++) (between(0, 100), between(0, 100)),
      ]);
      final expected = SimplePolygon.check(vertices).runtimeType;
      if (expected == ValidPolygon) valid++;
      if (expected == SelfIntersection) crossed++;
      for (var by = 0; by < vertices.length; by++) {
        final turned = rotate(vertices, by);
        expect(SimplePolygon.check(turned).runtimeType, expected);
        expect(
          SimplePolygon.check(turned.reversed.toList()).runtimeType,
          expected,
        );
      }
    }
    expect(valid, greaterThan(0));
    expect(crossed, greaterThan(0));
  });
}
