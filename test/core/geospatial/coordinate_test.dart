import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/geospatial/models/geospatial_failure.dart';
import 'package:geo_metric/core/geospatial/models/projected_coordinate.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';
import 'package:geo_metric/core/platform/location/location_fix.dart';

import 'shapes.dart';

void main() {
  const broken = [double.nan, double.infinity, double.negativeInfinity];

  group('koordinat geografis', () {
    test('menerima nilai tepat di batas', () {
      for (final (lat, lon) in const [(90.0, 180.0), (-90.0, -180.0)]) {
        final point = GeographicCoordinate(latitude: lat, longitude: lon);
        expect((point.latitude, point.longitude), (lat, lon));
      }
    });

    test('menolak lintang yang tidak sah tanpa menggesernya', () {
      for (final value in [90.0000001, -91.0, ...broken]) {
        expect(
          () => GeographicCoordinate(latitude: value, longitude: 0),
          throwsA(GeospatialFailure.invalidLatitude),
        );
      }
    });

    test('menolak bujur yang tidak sah', () {
      for (final value in [180.0000001, -181.0, ...broken]) {
        expect(
          () => GeographicCoordinate(latitude: 0, longitude: value),
          throwsA(GeospatialFailure.invalidLongitude),
        );
      }
    });

    test('lintang dan bujur Indonesia yang tertukar ditolak', () {
      expect(
        () => GeographicCoordinate(latitude: 109.34, longitude: -0.03),
        throwsA(GeospatialFailure.invalidLatitude),
      );
    });

    test('dibuat dari posisi HP tanpa membawa akurasi', () {
      final fix = LocationFix(
        latitude: -0.03,
        longitude: 109.34,
        accuracy: 5,
        timestamp: DateTime(2026),
      );
      expect(
        fix.coordinate,
        GeographicCoordinate(latitude: -0.03, longitude: 109.34),
      );
    });
  });

  group('koordinat proyeksi', () {
    test('menolak angka yang tidak mungkin', () {
      for (final value in [2.1e7, -2.1e7, ...broken]) {
        expect(() => at(value, 0), throwsA(GeospatialFailure.invalidProjected));
        expect(() => at(0, value), throwsA(GeospatialFailure.invalidProjected));
      }
    });

    test('angka sama di zona berbeda bukan titik yang sama', () {
      expect(at(1, 2), at(1, 2));
      expect(at(1, 2).hashCode, at(1, 2).hashCode);
      expect(at(1, 2), isNot(at(1, 2, Tm3Zone.zone49_2)));
    });

    test('kedua jenis koordinat tidak bisa saling menggantikan', () {
      expect(at(1, 2), isNot(isA<GeographicCoordinate>()));
      expect(
        GeographicCoordinate(latitude: 1, longitude: 2),
        isNot(isA<ProjectedCoordinate>()),
      );
    });
  });
}
