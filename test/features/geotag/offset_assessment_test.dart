import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/features/geotag/domain/models/aim_reading.dart';
import 'package:geo_metric/features/geotag/domain/models/device_fix.dart';
import 'package:geo_metric/features/geotag/domain/models/offset_assessment.dart';
import 'package:geo_metric/features/geotag/domain/models/offset_policy.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_offset.dart';
import 'package:geo_metric/features/geotag/presentation/offset_text.dart';

import 'sample_photos.dart';

void main() {
  AimReading aim({
    double depression = 30,
    double? heading = 90,
    double? declination = 0.8,
    CompassQuality quality = CompassQuality.high,
    double? error,
    Duration age = const Duration(milliseconds: 20),
    bool isStable = true,
  }) => AimReading(
    depression: depression,
    magneticHeading: heading,
    declination: declination,
    quality: quality,
    headingError: error,
    measuredAt: sampleTime.subtract(age),
    isStable: isStable,
  );

  OffsetAssessment assess({
    AimReading? reading,
    bool hasAim = true,
    DeviceFix? fix,
    bool hasFix = true,
    bool isApproximate = false,
    double height = 1.5,
    bool isHeightChecked = true,
  }) => OffsetAssessment.of(
    fix: hasFix ? fix ?? deviceFix() : null,
    isApproximate: isApproximate,
    aim: hasAim ? reading ?? aim() : null,
    height: height,
    isHeightChecked: isHeightChecked,
    now: sampleTime,
  );

  // Setiap temuan harus menentukan boleh tidaknya memotret.
  void expectIssue(OffsetAssessment result, OffsetIssue issue) {
    expect(result.issues, contains(issue));
    expect(result.canCapture, issue.status == OffsetStatus.warning);
    expect(result.target == null, !result.canCapture);
    expect(offsetIssueText(result.mainIssue!), isNotEmpty);
  }

  test('semua syarat terpenuhi', () {
    final result = assess();
    expect(result.issues, isEmpty);
    expect(result.status, OffsetStatus.valid);
    expect(result.mainIssue, isNull);
    final offset = result.offset!;
    expect(offset.distance, closeTo(2.598076211, 1e-9));
    // Deklinasi ditambah sekali, konvergensi dikurangi sekali.
    expect(offset.magneticHeading, 90);
    expect(offset.trueHeading, closeTo(90.8, 1e-9));
    expect(
      offset.gridHeading,
      closeTo(offset.trueHeading - offset.convergence, 1e-9),
    );
    expect(offset.device, deviceFix().position);
    expect(offset.hasWarning, isFalse);
    expect(offset.version, PhotoOffset.currentVersion);
    expect(result.target!.longitude, greaterThan(offset.device.longitude));
  });

  test('batas sudut dan jarak dinilai bersama', () {
    OffsetStatus at(double depression, {double height = 1.5}) => assess(
      reading: aim(depression: depression),
      height: height,
    ).status;
    expect(at(80), OffsetStatus.valid);
    expect(at(80.1), OffsetStatus.invalid);
    // Pada 1,5 m, sudut 15 derajat sudah lebih dari 5 meter.
    expect(at(16.8), OffsetStatus.valid);
    expect(at(15), OffsetStatus.warning);
    expect(at(14.9), OffsetStatus.warning);
    // Tepat 8,5 derajat sedikit lebih dari 10 meter pada tinggi 1,5 m.
    expect(at(8.5), OffsetStatus.invalid);
    expect(at(8.6), OffsetStatus.warning);
    expect(at(8.5, height: 1.2), OffsetStatus.warning);
    expect(at(8.4, height: 0.5), OffsetStatus.invalid);
    // HP yang tinggi melewati 10 meter walaupun sudutnya cukup.
    expect(at(13.5, height: 2.5), OffsetStatus.invalid);
    expect(at(0), OffsetStatus.invalid);
    expect(at(-5), OffsetStatus.invalid);
  });

  test('setiap syarat yang gagal melarang memotret', () {
    expectIssue(assess(hasAim: false), OffsetIssue.noAim);
    expectIssue(
      assess(reading: aim(age: const Duration(milliseconds: 201))),
      OffsetIssue.staleAim,
    );
    expectIssue(
      assess(reading: aim(quality: CompassQuality.unreliable)),
      OffsetIssue.compassUnreliable,
    );
    expectIssue(
      assess(reading: aim(error: 21)),
      OffsetIssue.compassErrorTooLarge,
    );
    expectIssue(assess(reading: aim(isStable: false)), OffsetIssue.unstable);
    expectIssue(
      assess(reading: aim(declination: null)),
      OffsetIssue.noTrueNorth,
    );
    expectIssue(assess(reading: aim(heading: null)), OffsetIssue.tooSteep);
    expectIssue(
      assess(reading: aim(depression: double.nan)),
      OffsetIssue.notDownward,
    );
    expectIssue(assess(hasFix: false), OffsetIssue.noPosition);
    expectIssue(
      assess(
        fix: deviceFix(at: sampleTime.subtract(const Duration(seconds: 6))),
      ),
      OffsetIssue.stalePosition,
    );
    expectIssue(assess(isApproximate: true), OffsetIssue.approximatePosition);
    expectIssue(
      assess(fix: deviceFix(latitude: 48.85, longitude: 2.35)),
      OffsetIssue.outsideArea,
    );
    for (final height in [0.0, -1.0, 0.49, 2.51, double.nan]) {
      expectIssue(assess(height: height), OffsetIssue.badHeight);
    }
  });

  test('peringatan tidak melarang, tetapi ikut dicatat', () {
    for (final (result, issue) in [
      (assess(isHeightChecked: false), OffsetIssue.heightUnchecked),
      (
        assess(reading: aim(quality: CompassQuality.low)),
        OffsetIssue.compassLow,
      ),
      (
        assess(reading: aim(quality: CompassQuality.unknown)),
        OffsetIssue.compassUnknown,
      ),
      (assess(reading: aim(error: 15)), OffsetIssue.compassErrorLarge),
      (assess(reading: aim(depression: 12)), OffsetIssue.far),
      (assess(fix: deviceFix(accuracy: 25)), OffsetIssue.weakPosition),
    ]) {
      expectIssue(result, issue);
      expect(result.offset!.hasWarning, isTrue);
    }
  });

  test('yang paling ketat ditampilkan lebih dulu', () {
    final result = assess(
      reading: aim(depression: -5, isStable: false),
      isHeightChecked: false,
    );
    expect(result.status, OffsetStatus.invalid);
    expect(result.mainIssue, OffsetIssue.notDownward);
  });

  test('arah melewati utara', () {
    final offset = assess(
      reading: aim(heading: 359.8, declination: 0.5),
    ).offset!;
    expect(offset.trueHeading, closeTo(0.3, 1e-9));
    expect(offset.gridHeading, inInclusiveRange(0, 360));
  });

  test('batas pergeseran selama memotret', () {
    const policy = OffsetPolicy();
    bool moved(double depression, double? heading) => policy.hasMoved(
      fromDepression: 30,
      toDepression: depression,
      fromHeading: 359,
      toHeading: heading,
    );
    expect(moved(31.9, 2.9), isFalse);
    expect(moved(32.1, 359), isTrue);
    expect(moved(30, 3.1), isTrue);
    expect(moved(30, null), isTrue);
  });

  test('tinggi yang diketik', () {
    expect(parseHeight('1,55'), 1.55);
    expect(parseHeight(' 1.6 '), 1.6);
    expect(parseHeight('2'), 2);
    for (final text in ['', ' ', '-1', '1e2', 'NaN', '1,2,3', 'abc', ',5']) {
      expect(parseHeight(text), isNull, reason: text);
    }
  });

  test('tulisan arah, sudut, dan jarak', () {
    expect(headingText(359.6), '0° utara');
    expect(headingText(90), '90° timur');
    expect(headingText(337.4), '337° barat laut');
    expect(angleText(-26.56), '−26,6°');
    expect(distanceText(2.598), '2,6 m');
    expect(distanceText(3), '3,0 m');
    expect(heightText(1.5), '1,50 m');
  });
}
