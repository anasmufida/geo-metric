import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/orientation/aim_direction.dart';
import 'package:geo_metric/core/geospatial/orientation/angles.dart';
import 'package:geo_metric/core/geospatial/orientation/device_attitude.dart';
import 'package:geo_metric/core/geospatial/orientation/spread.dart';

import 'attitudes.dart';

void main() {
  group('quaternion', () {
    test('isi yang bukan perputaran ditolak', () {
      expect(DeviceAttitude.tryParse(0, 0, 0, 0), isNull);
      expect(DeviceAttitude.tryParse(0, 0, 0, 0.5), isNull);
      expect(DeviceAttitude.tryParse(double.nan, 0, 0, 1), isNull);
      expect(DeviceAttitude.tryParse(0, 0, double.infinity, 1), isNull);
      expect(DeviceAttitude.tryParseNorthWestUp(0, 0, 0, 0), isNull);
    });

    test('sisa pembulatan sensor dirapikan', () {
      final attitude = DeviceAttitude.tryParse(0, 0, 0, 1.01)!;
      expect(attitude.w, 1);
    });

    test('tanda terbalik berarti perputaran yang sama', () {
      final a = aimed(heading: 70, depression: 25);
      final b = DeviceAttitude.tryParse(-a.x, -a.y, -a.z, -a.w)!;
      expect(b.cameraAxis.east, closeTo(a.cameraAxis.east, 1e-12));
      expect(b.cameraAxis.up, closeTo(a.cameraAxis.up, 1e-12));
    });
  });

  group('sumbu kamera', () {
    test('HP telentang: kamera belakang menghadap tanah', () {
      final direction = AimDirection.of(
        DeviceAttitude.tryParse(0, 0, 0, 1)!.cameraAxis,
      );
      expect(direction.depression, 90);
      expect(direction.heading, isNull);
    });

    test('HP telungkup: kamera belakang menghadap langit', () {
      final direction = AimDirection.of(
        DeviceAttitude.tryParse(0, 1, 0, 0)!.cameraAxis,
      );
      expect(direction.depression, -90);
    });

    test('HP berdiri menghadap utara', () {
      // Layar diputar 90 derajat pada sumbu x HP.
      final direction = AimDirection.of(
        DeviceAttitude.tryParse(sqrt1_2, 0, 0, sqrt1_2)!.cameraAxis,
      );
      expect(direction.depression, closeTo(0, 1e-9));
      expect(headingGap(direction.heading!, 0), closeTo(0, 1e-9));
    });

    for (final heading in <double>[0, 45, 90, 135, 180, 270, 359.5]) {
      for (final depression in <double>[-20, 0, 8.5, 30, 60, 80]) {
        test('arah $heading sudut $depression, tegak dan rebah', () {
          for (final roll in <double>[0, 90, -90, 180, 37]) {
            final direction = AimDirection.of(
              aimed(
                heading: heading,
                depression: depression,
                roll: roll,
              ).cameraAxis,
            );
            expect(direction.depression, closeTo(depression, 1e-9));
            expect(
              headingGap(direction.heading!, heading),
              closeTo(0, 1e-9),
              reason: 'roll $roll',
            );
          }
        });
      }
    }

    test('kerangka iOS memberi arah yang sama', () {
      // Identitas di kerangka utara, barat, atas: sisi kanan HP ke utara.
      final flat = DeviceAttitude.tryParseNorthWestUp(0, 0, 0, 1)!;
      expect(AimDirection.of(flat.cameraAxis).depression, closeTo(90, 1e-6));
      // HP berdiri dengan sisi kanan ke utara menghadap barat.
      final upright = DeviceAttitude.tryParseNorthWestUp(
        sqrt1_2,
        0,
        0,
        sqrt1_2,
      )!;
      final direction = AimDirection.of(upright.cameraAxis);
      expect(direction.depression, closeTo(0, 1e-9));
      expect(direction.heading, closeTo(270, 1e-9));
    });
  });

  group('statistik arah', () {
    test('rata-rata melewati utara tidak berbalik ke selatan', () {
      final mean = AimDirection.mean([
        aimed(heading: 359, depression: 20).cameraAxis,
        aimed(heading: 1, depression: 20).cameraAxis,
      ]);
      expect(headingGap(mean.heading!, 0), closeTo(0, 1e-9));
      expect(mean.depression, closeTo(20, 0.01));
    });

    test('lebar busur melewati utara', () {
      expect(headingSpread([359, 1, 0]), closeTo(2, 1e-12));
      expect(headingSpread([10, 14]), closeTo(4, 1e-12));
      expect(headingSpread([90]), 0);
      expect(headingSpread([5, 5]), 0);
      expect(linearSpread([3, -1, 2]), 4);
    });

    test('pembungkusan sudut', () {
      expect(normalizeHeading(-90), 270);
      expect(normalizeHeading(720), 0);
      expect(normalizeHeading(-1e-20), 0);
      expect(headingGap(1, 359), 2);
      expect(headingGap(359, 1), -2);
      expect(headingGap(180, 0).abs(), 180);
      expect(toRadians(180), pi);
      expect(toDegrees(pi / 2), 90);
    });
  });
}
