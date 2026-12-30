import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/geometry/polygon_centroid.dart';
import 'package:geo_metric/core/geospatial/geometry/point_in_polygon.dart';
import 'package:geo_metric/core/geospatial/measurement/grid_distance.dart';
import 'package:geo_metric/core/geospatial/measurement/polygon_area.dart';
import 'package:geo_metric/core/geospatial/measurement/polygon_perimeter.dart';
import 'package:geo_metric/core/geospatial/models/geospatial_failure.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';

import 'reference_values.dart';
import 'shapes.dart';

void main() {
  group('jarak', () {
    for (final (name, a, b, expected) in [
      ('diagonal 3-4-5', at(0, 0), at(3, 4), 5.0),
      ('mendatar', at(10, 7), at(130, 7), 120.0),
      ('tegak', at(10, 7), at(10, 87), 80.0),
      ('koordinat negatif', at(-3, -4), at(0, 0), 5.0),
      ('koordinat besar', at(293768, 1498518), at(293771, 1498522), 5.0),
    ]) {
      test(name, () {
        expect(gridDistance(a, b), expected);
        // Arah sebaliknya sama.
        expect(gridDistance(b, a), expected);
      });
    }

    test('diagonal persegi panjang', () {
      expect(gridDistance(at(0, 0), at(120, 80)), closeTo(144.222, 5e-4));
    });

    test('titik yang sama berjarak nol', () {
      expect(gridDistance(at(5, 5), at(5, 5)), 0);
    });

    test('tidak dibulatkan diam-diam', () {
      expect(gridDistance(at(0, 0), at(1, 1)), closeTo(1.41421356237, 1e-11));
    });

    test('zona berbeda ditolak', () {
      expect(
        () => gridDistance(at(0, 0), at(3, 4, Tm3Zone.zone49_2)),
        throwsA(GeospatialFailure.mixedZones),
      );
    });

    test('jarak antar titik terjauh tetap terhingga', () {
      expect(gridDistance(at(-2e7, -2e7), at(2e7, 2e7)).isFinite, isTrue);
    });
  });

  group('keliling', () {
    test('persegi panjang 400 meter dengan sisi penutup', () {
      final shape = polygon(ring(rectangle));
      expect(sideLengths(shape), [120, 80, 120, 80]);
      expect(polygonPerimeter(shape), 400);
    });

    test('segitiga', () {
      expect(
        polygonPerimeter(polygon(ring(triangle))),
        closeTo(344.222051, 1e-6),
      );
    });

    test('sudut penutup tidak dihitung dua kali', () {
      final closed = [...ring(rectangle), at(0, 0)];
      expect(polygonPerimeter(polygon(closed)), 400);
    });
  });

  group('luas', () {
    test('persegi panjang 9.600 meter persegi atau 0,96 hektare', () {
      final area = polygonArea(polygon(ring(rectangle)));
      expect(area, 9600);
      expect(toHectares(area), 0.96);
    });

    test('segitiga 4.800 dan bentuk C 5.200 meter persegi', () {
      expect(polygonArea(polygon(ring(triangle))), 4800);
      expect(polygonArea(polygon(ring(letterC))), 5200);
    });

    test('tanda menunjukkan arah putaran', () {
      expect(signedPolygonArea(polygon(ring(rectangle))), 9600);
      final reversed = polygon(ring(rectangle).reversed.toList());
      expect(signedPolygonArea(reversed), -9600);
      expect(polygonArea(reversed), 9600);
    });

    test('sudut penutup tidak mengubah luas', () {
      expect(polygonArea(polygon([...ring(rectangle), at(0, 0)])), 9600);
    });

    test('titik tambahan di sisi lurus tidak mengubah luas', () {
      final shape = polygon(
        ring([(0, 0), (60, 0), (120, 0), (120, 80), (0, 80)]),
      );
      expect(polygonArea(shape), 9600);
    });
  });

  group('titik berat', () {
    test('persegi panjang di tengah', () {
      expect(polygonCentroid(polygon(ring(rectangle))), at(60, 40));
    });

    test('segitiga di sepertiga', () {
      final center = polygonCentroid(polygon(ring(triangle)));
      expect(center.easting, closeTo(40, 1e-9));
      expect(center.northing, closeTo(80 / 3, 1e-9));
    });

    test('tidak tertarik ke sisi yang sudutnya rapat', () {
      final shape = polygon(
        ring([(0, 0), (30, 0), (60, 0), (90, 0), (120, 0), (120, 80), (0, 80)]),
      );
      final center = polygonCentroid(shape);
      expect(center.easting, closeTo(60, 1e-9));
      expect(center.northing, closeTo(40, 1e-9));
    });

    test('bentuk C mempunyai titik berat di luar bidang', () {
      final shape = polygon(ring(letterC));
      final center = polygonCentroid(shape);
      expect(center.easting, closeTo(212000 / 5200, 1e-9));
      expect(center.northing, closeTo(50, 1e-9));
      expect(locatePoint(center, shape), PointLocation.outside);
    });
  });

  for (final reference in polygonReferences) {
    test('${reference.name} di koordinat besar sama dengan GEOS', () {
      final shape = polygon(ring(reference.points));
      // Kesalahan dibatasi pembulatan koordinat, sekitar 2e-10 meter.
      expect(
        polygonArea(shape),
        closeTo(reference.area, reference.perimeter * 1e-9),
      );
      expect(polygonPerimeter(shape), closeTo(reference.perimeter, 1e-8));
      final center = polygonCentroid(shape);
      expect(center.easting, closeTo(reference.centroid.$1, 1e-7));
      expect(center.northing, closeTo(reference.centroid.$2, 1e-7));
    });
  }
}
