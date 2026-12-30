import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/geometry/segment.dart';
import 'package:geo_metric/core/geospatial/geometry/simple_polygon.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';

import 'shapes.dart';

void main() {
  group('hubungan dua sisi', () {
    for (final (name, points, expected) in const [
      ('silang', [(0.0, 0.0), (4.0, 4.0), (0.0, 4.0), (4.0, 0.0)], 'crossing'),
      (
        'terpisah',
        [(0.0, 0.0), (4.0, 0.0), (5.0, 1.0), (5.0, 4.0)],
        'separate',
      ),
      ('sejajar', [(0.0, 0.0), (4.0, 0.0), (0.0, 1.0), (4.0, 1.0)], 'separate'),
      (
        'segaris terpisah',
        [(0.0, 0.0), (1.0, 0.0), (2.0, 0.0), (4.0, 0.0)],
        'separate',
      ),
      (
        'bentuk T',
        [(0.0, 0.0), (4.0, 0.0), (2.0, 0.0), (2.0, 3.0)],
        'touching',
      ),
      (
        'ujung bertemu',
        [(0.0, 0.0), (2.0, 0.0), (2.0, 0.0), (4.0, 3.0)],
        'touching',
      ),
      (
        'berimpit',
        [(0.0, 0.0), (4.0, 0.0), (2.0, 0.0), (6.0, 0.0)],
        'overlapping',
      ),
      (
        'di dalam sisi lain',
        [(0.0, 0.0), (6.0, 0.0), (2.0, 0.0), (4.0, 0.0)],
        'overlapping',
      ),
    ]) {
      test(name, () {
        // Hasil sama di koordinat kecil dan besar.
        for (final (east, north) in const [(0.0, 0.0), (293768.0, 1498518.0)]) {
          final [a, b, c, d] = ring(points, east: east, north: north);
          for (final (p, q, r, s) in [
            (a, b, c, d),
            (c, d, a, b),
            (b, a, d, c),
          ]) {
            expect(relateSegments(p, q, r, s, tolerance: 0.001).name, expected);
          }
        }
      });
    }

    test('arah belok dibaca dari tanda perkalian silang', () {
      expect(orientation(at(0, 0), at(4, 0), at(2, 1)), 4);
      expect(orientation(at(0, 0), at(4, 0), at(2, -1)), -4);
      expect(orientation(at(0, 0), at(4, 0), at(9, 0)), 0);
    });
  });

  group('bidang sah', () {
    for (final (name, points) in const [
      ('segitiga', triangle),
      ('persegi panjang', rectangle),
      ('bentuk C', letterC),
      (
        'titik di tengah sisi lurus',
        [(0.0, 0.0), (60.0, 0.0), (120.0, 0.0), (120.0, 80.0), (0.0, 80.0)],
      ),
      (
        'sisi dua sentimeter',
        [(0.0, 0.0), (10.0, 0.0), (10.0, 0.02), (0.0, 9.0)],
      ),
    ]) {
      test(name, () {
        for (final (east, north) in const [(0.0, 0.0), (293768.0, 1498518.0)]) {
          final vertices = ring(points, east: east, north: north);
          expect(polygon(vertices).vertices, vertices);
          expect(polygon(vertices).zone, Tm3Zone.zone49_1);
        }
      });
    }

    test('sudut penutup dibuang satu kali', () {
      final vertices = ring(rectangle);
      expect(polygon([...vertices, vertices.first]).vertices, vertices);
    });

    test('daftar asli bisa berubah tanpa merusak bidang', () {
      final vertices = ring(rectangle);
      final shape = polygon(vertices);
      vertices.clear();
      expect(shape.vertices, hasLength(4));
      expect(shape.vertices.clear, throwsUnsupportedError);
    });
  });

  group('bidang ditolak', () {
    PolygonCheck check(List<(double, double)> points) =>
        SimplePolygon.check(ring(points));

    test('kurang dari tiga sudut', () {
      for (var count = 0; count < 3; count++) {
        expect(
          check(rectangle.take(count).toList()),
          isA<InsufficientVertices>().having((r) => r.count, 'count', count),
        );
      }
      // Dua sudut ditambah penutup tetap dua sudut.
      expect(check([(0, 0), (9, 0), (0, 0)]), isA<InsufficientVertices>());
    });

    test('zona bercampur', () {
      expect(
        SimplePolygon.check([at(0, 0), at(9, 0), at(9, 9, Tm3Zone.zone49_2)]),
        isA<MixedZones>().having((r) => r.vertex, 'vertex', 2),
      );
    });

    test('sisi tanpa panjang', () {
      expect(
        check([(0, 0), (120, 0), (120, 0.005), (0, 80)]),
        isA<ZeroLengthEdge>().having((r) => r.edge, 'edge', 1),
      );
      // Sudut terakhir hampir sama dengan sudut pertama.
      expect(
        check([(0, 0), (120, 0), (120, 80), (0, 0.005)]),
        isA<ZeroLengthEdge>().having((r) => r.edge, 'edge', 3),
      );
    });

    test('sudut ganda yang tidak berurutan', () {
      expect(
        check([(0, 0), (50, 50), (100, 0), (100, 90), (50, 50), (0, 90)]),
        isA<DuplicateVertex>()
            .having((r) => r.first, 'first', 1)
            .having((r) => r.second, 'second', 4),
      );
    });

    test('segaris', () {
      expect(check([(0, 0), (50, 0), (120, 0)]), isA<CollinearVertices>());
      expect(check([(0, 0), (120, 90), (40, 30)]), isA<CollinearVertices>());
    });

    test('dasi kupu-kupu', () {
      expect(
        check([(0, 0), (120, 0), (0, 80), (120, 80)]),
        isA<SelfIntersection>()
            .having((r) => r.firstEdge, 'firstEdge', 1)
            .having((r) => r.secondEdge, 'secondEdge', 3),
      );
    });

    test('sisi berbalik arah', () {
      expect(
        check([(0, 0), (120, 0), (60, 0), (60, 80)]),
        isA<OverlappingEdges>()
            .having((r) => r.firstEdge, 'firstEdge', 0)
            .having((r) => r.secondEdge, 'secondEdge', 1),
      );
    });

    test('sisi yang tidak bertetangga berimpit', () {
      expect(
        check([(0, 0), (90, 0), (90, 50), (60, 0), (30, 0), (0, 50)]),
        isA<OverlappingEdges>(),
      );
    });

    test('sudut menempel di sisi lain', () {
      expect(
        check([(0, 0), (120, 0), (120, 80), (60, 0), (0, 80)]),
        isA<SelfTouching>(),
      );
    });
  });
}
