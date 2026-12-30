import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/estimation/estimation_failure.dart';
import 'package:geo_metric/core/geospatial/estimation/ground_distance.dart';
import 'package:geo_metric/core/geospatial/estimation/offset_estimate.dart';
import 'package:geo_metric/core/geospatial/estimation/offset_sensitivity.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/geospatial/projection/meridian_convergence.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';

import 'offset_reference.dart';

void main() {
  final origin = GeographicCoordinate(latitude: -7.7, longitude: 110.35);

  OffsetEstimate estimate({
    GeographicCoordinate? device,
    double height = 1.5,
    double depression = 30,
    double heading = 90,
  }) => OffsetEstimate.compute(
    device: device ?? origin,
    height: height,
    depression: depression,
    trueHeading: heading,
  );

  group('jarak', () {
    test('contoh acuan', () {
      expect(
        groundDistance(height: 1.5, depression: 30),
        closeTo(2.598076211353316, 1e-12),
      );
      expect(groundDistance(height: 1.5, depression: 45), closeTo(1.5, 1e-12));
      expect(slantDistance(height: 1.5, depression: 30), closeTo(3, 1e-12));
    });

    test('masukan yang tidak masuk akal ditolak dengan alasannya', () {
      void rejects(double height, double depression, EstimationFailure why) =>
          expect(
            () => groundDistance(height: height, depression: depression),
            throwsA(why),
          );
      rejects(0, 30, EstimationFailure.invalidHeight);
      rejects(-1, 30, EstimationFailure.invalidHeight);
      rejects(double.nan, 30, EstimationFailure.invalidHeight);
      rejects(double.infinity, 30, EstimationFailure.invalidHeight);
      rejects(1.5, double.nan, EstimationFailure.invalidAngle);
      rejects(1.5, 0, EstimationFailure.notDownward);
      rejects(1.5, -10, EstimationFailure.notDownward);
      rejects(1.5, 90, EstimationFailure.vertical);
      expect(
        () => estimate(heading: double.nan),
        throwsA(EstimationFailure.invalidAngle),
      );
    });
  });

  group('konvergensi dan letak objek terhadap acuan luar', () {
    for (final reference in offsetReferences) {
      final device = GeographicCoordinate(
        latitude: reference.latitude,
        longitude: reference.longitude,
      );
      test('konvergensi ${reference.name}', () {
        final zone = Tm3Zone.forCoordinate(device);
        expect(zone.epsg, reference.epsg);
        expect(
          meridianConvergence(device, zone),
          closeTo(reference.convergence, 1e-5),
        );
      });
      for (final (heading, latitude, longitude) in reference.targets) {
        test('objek ${reference.name}, arah $heading', () {
          final target = estimate(device: device, heading: heading).target;
          // Satu derajat sekitar 111 km, jadi 1e-8 derajat sekitar 1 mm.
          expect(target.latitude, closeTo(latitude, 1e-8));
          expect(target.longitude, closeTo(longitude, 1e-8));
        });
      }
    }
  });

  test('pergeseran grid untuk lima arah', () {
    for (final (grid, east, north) in const [
      (0.0, 0.0, 2.598076211),
      (90.0, 2.598076211, 0.0),
      (180.0, 0.0, -2.598076211),
      (270.0, -2.598076211, 0.0),
      (45.0, 1.837117307, 1.837117307),
    ]) {
      final convergence = meridianConvergence(origin, Tm3Zone.zone49_1);
      final result = estimate(heading: grid + convergence);
      expect(
        result.projectedTarget.easting - result.device.easting,
        closeTo(east, 1e-6),
      );
      expect(
        result.projectedTarget.northing - result.device.northing,
        closeTo(north, 1e-6),
      );
      expect(result.zone, Tm3Zone.zone49_1);
    }
  });

  test('objek di seberang batas zona tetap dihitung di zona HP', () {
    final edge = GeographicCoordinate(latitude: -7.7, longitude: 110.99999);
    final result = estimate(device: edge);
    expect(result.target.longitude, greaterThan(111));
    expect(result.projectedTarget.zone, Tm3Zone.zone49_1);
  });

  test('di luar wilayah kerja ditolak', () {
    expect(
      () => estimate(
        device: GeographicCoordinate(latitude: 48.85, longitude: 2.35),
      ),
      throwsA(EstimationFailure.outsideArea),
    );
    // HP di dalam, tetapi objeknya jatuh di luar.
    expect(
      () => estimate(
        device: GeographicCoordinate(latitude: 7.789999, longitude: 110),
        heading: 0,
      ),
      throwsA(EstimationFailure.outsideArea),
    );
  });

  test('kepekaan cocok dengan selisih rumus jarak', () {
    const small = 1e-5;
    for (final depression in <double>[8.5, 15, 30, 60, 80]) {
      final base = groundDistance(height: 1.5, depression: depression);
      expect(
        distanceShiftByHeight(depression: depression, heightError: small),
        closeTo(
          groundDistance(height: 1.5 + small, depression: depression) - base,
          1e-9,
        ),
      );
      expect(
        distanceShiftByAngle(
          height: 1.5,
          depression: depression,
          angleError: small,
        ),
        closeTo(
          groundDistance(height: 1.5, depression: depression + small) - base,
          1e-9,
        ),
      );
    }
    expect(
      sidewaysShift(distance: 5, headingError: 10),
      closeTo(5 * pi / 18, 1e-12),
    );
  });
}
