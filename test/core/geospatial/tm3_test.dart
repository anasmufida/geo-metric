import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/geometry/polygon_centroid.dart';
import 'package:geo_metric/core/geospatial/measurement/polygon_area.dart';
import 'package:geo_metric/core/geospatial/measurement/polygon_perimeter.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/geospatial/models/geospatial_failure.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_transformer.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';

import 'reference_values.dart';
import 'shapes.dart';

// Angka acuan ditulis sampai satu mikrometer.
const projectionTolerance = 1e-6;

GeographicCoordinate geo(double latitude, double longitude) =>
    GeographicCoordinate(latitude: latitude, longitude: longitude);

Tm3Zone zoneAt(double longitude) => Tm3Zone.forCoordinate(geo(0, longitude));

void main() {
  group('zona', () {
    test('kode, nama, dan meridian tengah sama dengan EPSG', () {
      expect([
        for (final zone in Tm3Zone.values)
          (zone.epsg, zone.code, zone.centralMeridian),
      ], epsgZones);
    });

    test('Kalimantan Barat memakai tiga zona', () {
      expect(zoneAt(107.99), Tm3Zone.zone48_2);
      expect(zoneAt(109.34), Tm3Zone.zone49_1);
      expect(zoneAt(111.5), Tm3Zone.zone49_2);
    });

    test('garis batas masuk ke zona sebelah timur', () {
      for (final zone in Tm3Zone.values) {
        expect(zoneAt(zone.west), zone);
        expect(zoneAt(zone.west + 1e-9), zone);
        expect(zoneAt(zone.east - 1e-9), zone);
      }
    });

    test('ujung timur Papua tetap di zona terakhir', () {
      expect(zoneAt(141.005), Tm3Zone.zone54_1);
    });

    test('titik di luar Indonesia ditolak', () {
      for (final point in [
        geo(0, 92.99),
        geo(0, 141.02),
        geo(8, 110),
        geo(-14, 110),
      ]) {
        expect(
          () => Tm3Zone.forCoordinate(point),
          throwsA(GeospatialFailure.outsideIndonesia),
        );
        expect(
          () => Tm3Zone.forVertices([geo(0, 110), point]),
          throwsA(GeospatialFailure.outsideIndonesia),
        );
      }
    });

    test('satu zona dari tengah rentang bujur, apa pun urutannya', () {
      final points = [geo(0, 110.9), geo(0, 111.3), geo(1, 111.0)];
      for (final order in [points, points.reversed.toList()]) {
        final result = Tm3Zone.forVertices(order);
        expect(result.zone, Tm3Zone.zone49_2);
        expect(result.crossesBoundary, isTrue);
      }
      expect(
        Tm3Zone.forVertices([geo(0, 109), geo(0, 110)]).crossesBoundary,
        isFalse,
      );
    });

    test('daftar kosong ditolak', () {
      expect(
        () => Tm3Zone.forVertices([]),
        throwsA(GeospatialFailure.noVertices),
      );
    });
  });

  group('transformasi', () {
    for (final reference in projReferences) {
      test('${reference.name} sama dengan PROJ', () {
        final zone = Tm3Zone.values.byEpsg(reference.epsg);
        final point = geo(reference.latitude, reference.longitude);
        final projected = Tm3Transformer.project(point, zone);
        expect(
          projected.easting,
          closeTo(reference.easting, projectionTolerance),
        );
        expect(
          projected.northing,
          closeTo(reference.northing, projectionTolerance),
        );
        // Arah balik dimulai dari angka PROJ, bukan dari hasil di atas.
        final back = Tm3Transformer.unproject(
          at(reference.easting, reference.northing, zone),
        );
        expect(back.latitude, closeTo(reference.latitude, 2e-11));
        expect(back.longitude, closeTo(reference.longitude, 2e-11));
      });
    }

    test('titik terlalu jauh dari zona ditolak di kedua arah', () {
      expect(
        () => Tm3Transformer.project(geo(0, 112.6), Tm3Zone.zone49_1),
        throwsA(GeospatialFailure.outsideZoneReach),
      );
      expect(
        () => Tm3Transformer.unproject(at(900000, 1500000)),
        throwsA(GeospatialFailure.outsideZoneReach),
      );
      expect(
        () => Tm3Transformer.projectVertices([geo(0, 100), geo(0, 110)]),
        throwsA(GeospatialFailure.outsideZoneReach),
      );
    });

    test('batas jangkauan bisa dikembalikan ke derajat', () {
      for (final longitude in [106.5, 112.5]) {
        final edge = Tm3Transformer.project(
          geo(-8, longitude),
          Tm3Zone.zone49_1,
        );
        expect(
          Tm3Transformer.unproject(edge).longitude,
          closeTo(longitude, 2e-11),
        );
      }
    });

    test('bidang contoh sesuai hitungan terpisah', () {
      final result = Tm3Transformer.projectVertices([
        geo(-7.7, 110.35),
        geo(-7.7, 110.351088),
        geo(-7.700723, 110.351088),
        geo(-7.700723, 110.35),
      ]);
      expect(result.zone, Tm3Zone.zone49_1);
      expect(result.crossesBoundary, isFalse);
      final shape = polygon(result.vertices);
      expect(polygonArea(shape), closeTo(9597.78, 0.005));
      expect(polygonPerimeter(shape), closeTo(399.98, 0.005));
      final center = Tm3Transformer.unproject(polygonCentroid(shape));
      expect(center.latitude, closeTo(-7.7003615, 1e-8));
      expect(center.longitude, closeTo(110.350544, 1e-8));
    });

    test('bidang di garis batas memakai satu zona', () {
      // Bidang contoh yang dipindah ke bujur 111. Luas acuannya dari PROJ.
      const half = 0.000544;
      final result = Tm3Transformer.projectVertices([
        geo(-7.7, 111 - half),
        geo(-7.7, 111 + half),
        geo(-7.700723, 111 + half),
        geo(-7.700723, 111 - half),
      ]);
      expect(result.crossesBoundary, isTrue);
      expect(result.vertices.map((v) => v.zone).toSet(), hasLength(1));
      expect(polygonArea(polygon(result.vertices)), closeTo(9602.189, 0.001));
    });
  });
}

extension on List<Tm3Zone> {
  Tm3Zone byEpsg(int epsg) => singleWhere((zone) => zone.epsg == epsg);
}
