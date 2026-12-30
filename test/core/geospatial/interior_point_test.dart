import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/geometry/interior_point.dart';
import 'package:geo_metric/core/geospatial/geometry/point_in_polygon.dart';
import 'package:geo_metric/core/geospatial/geometry/polygon_centroid.dart';

import 'shapes.dart';

void main() {
  // Bentuk U: pusatnya jatuh di celah tengah.
  const letterU = [
    (0.0, 0.0),
    (90.0, 0.0),
    (90.0, 90.0),
    (80.0, 90.0),
    (80.0, 10.0),
    (10.0, 10.0),
    (10.0, 90.0),
    (0.0, 90.0),
  ];

  for (final MapEntry(key: name, value: shape) in {
    'persegi panjang': rectangle,
    'segitiga': triangle,
    'huruf C': letterC,
    'huruf U': letterU,
    'irisan tipis': [(0.0, 0.0), (500.0, 1.0), (500.0, 2.0)],
    'bintang': [
      (0.0, 50.0), (40.0, 40.0), (50.0, 0.0), (60.0, 40.0), //
      (100.0, 50.0), (60.0, 60.0), (50.0, 100.0), (40.0, 60.0),
    ],
  }.entries) {
    test('$name: titiknya di dalam, dari arah mana pun', () {
      final forward = polygon(ring(shape));
      final backward = polygon(ring(shape.reversed.toList()));
      final point = interiorPoint(forward);
      expect(locatePoint(point, forward), PointLocation.inside);
      // Arah dan sudut awal tidak mengubah hasil.
      final other = interiorPoint(backward);
      expect(other.easting, closeTo(point.easting, 1e-6));
      expect(other.northing, closeTo(point.northing, 1e-6));
      expect(interiorPoint(forward), point);
    });
  }

  test('pusat huruf U memang di luar, jadi titik pengganti dibutuhkan', () {
    final shape = polygon(ring(letterU));
    expect(locatePoint(polygonCentroid(shape), shape), PointLocation.outside);
  });
}
