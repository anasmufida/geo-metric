import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/geometry/point_in_polygon.dart';
import 'package:geo_metric/core/geospatial/models/geospatial_failure.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';

import 'shapes.dart';

void main() {
  const inside = PointLocation.inside;
  const outside = PointLocation.outside;
  const boundary = PointLocation.boundary;
  // Sinar dari timur melewati sudut puncak dan sudut lembah.
  const zigzag = [
    (0.0, 0.0),
    (40.0, 30.0),
    (80.0, 0.0),
    (80.0, 60.0),
    (40.0, 30.5),
    (0.0, 60.0),
  ];

  for (final (name, points, point, expected) in const [
    ('di dalam persegi', rectangle, (60.0, 40.0), inside),
    ('di timur persegi', rectangle, (130.0, 40.0), outside),
    ('di barat persegi', rectangle, (-10.0, 40.0), outside),
    ('sejajar sisi bawah', rectangle, (-10.0, 0.0), outside),
    ('sejajar sisi atas', rectangle, (-10.0, 80.0), outside),
    ('tepat di sisi', rectangle, (120.0, 40.0), boundary),
    ('tepat di sisi mendatar', rectangle, (60.0, 80.0), boundary),
    ('tepat di sudut', rectangle, (0.0, 0.0), boundary),
    ('di dalam toleransi batas', rectangle, (120.009, 40.0), boundary),
    ('di luar toleransi batas', rectangle, (120.011, 40.0), outside),
    ('di badan bentuk C', letterC, (10.0, 50.0), inside),
    ('di cekungan bentuk C', letterC, (60.0, 50.0), outside),
    ('sejajar sisi dalam bentuk C', letterC, (10.0, 20.0), inside),
    ('sejajar sudut lembah', zigzag, (5.0, 30.0), inside),
    ('sejajar sudut puncak', zigzag, (5.0, 30.5), inside),
    ('sejajar sudut bawah', zigzag, (-5.0, 0.0), outside),
  ]) {
    test(name, () {
      // Hasil sama di koordinat besar dan arah putaran terbalik.
      for (final (east, north) in const [(0.0, 0.0), (293768.0, 1498518.0)]) {
        final vertices = ring(points, east: east, north: north);
        final target = at(point.$1 + east, point.$2 + north);
        expect(locatePoint(target, polygon(vertices)), expected);
        expect(
          locatePoint(target, polygon(vertices.reversed.toList())),
          expected,
        );
      }
    });
  }

  test('zona berbeda ditolak', () {
    expect(
      () => locatePoint(at(60, 40, Tm3Zone.zone49_2), polygon(ring(rectangle))),
      throwsA(GeospatialFailure.mixedZones),
    );
  });
}
