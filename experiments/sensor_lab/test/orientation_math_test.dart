import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sensor_lab/orientation_math.dart';
import 'package:sensor_lab/sensor_feed.dart';
import 'package:sensor_lab/trial.dart';

// Perkalian quaternion baku.
Attitude _times(Attitude a, Attitude b) => Attitude(
  a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
  a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x,
  a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w,
  a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z,
);

// Putaran pada satu sumbu, aturan tangan kanan.
Attitude _turn(double degrees, {double x = 0, double y = 0, double z = 0}) {
  final half = radians(degrees) / 2;
  return Attitude(x * sin(half), y * sin(half), z * sin(half), cos(half));
}

// HP yang membidik arah dan sudut tertentu, lalu diputar pada garis bidiknya.
// Dimulai dari HP telentang: layar ke atas, sisi atas ke utara.
Attitude _aim(double heading, double depression, {double roll = 0}) => _times(
  _times(_turn(-heading, z: 1), _turn(90 - depression, x: 1)),
  _turn(roll, z: 1),
);

Reading _reading(double heading, double depression, {int nanos = 0}) =>
    Reading(nanos: nanos, attitude: _aim(heading, depression));

Trial _trial(
  Experiment experiment,
  List<Reading> readings, {
  double? reference,
}) => Trial(
  number: 1,
  experiment: experiment,
  readings: readings,
  height: 1.5,
  note: 'a "b"\nc, d',
  reference: reference,
  declination: 0.8,
  gridOffset: 0.2,
);

void main() {
  test('HP telentang membidik lurus ke bawah dan tidak punya arah', () {
    final axis = _turn(0, z: 1).cameraAxis;
    expect(depressionOf(axis), closeTo(90, 1e-9));
    expect(headingOf(axis), isNull);
  });

  test('bidikan kembali ke arah dan sudut yang diminta', () {
    for (final heading in [0.0, 45.0, 90.0, 180.0, 270.0, 359.0]) {
      for (final depression in [-20.0, 0.0, 10.0, 30.0, 60.0]) {
        final axis = _aim(heading, depression).cameraAxis;
        expect(angleGap(headingOf(axis)!, heading), closeTo(0, 1e-9));
        expect(depressionOf(axis), closeTo(depression, 1e-9));
      }
    }
  });

  test('memutar HP ke mendatar tidak mengubah arah bidik', () {
    for (final roll in [-90.0, 30.0, 90.0, 180.0]) {
      final axis = _aim(123, 26.6, roll: roll).cameraAxis;
      expect(headingOf(axis), closeTo(123, 1e-9));
      expect(depressionOf(axis), closeTo(26.6, 1e-9));
    }
  });

  test('acuan Core Motion menghasilkan arah yang sama', () {
    // Ubah dulu dari timur-utara-atas ke utara-barat-atas.
    final apple = _times(_turn(-90, z: 1), _aim(70, 20));
    final axis = Attitude.fromNorthWestUp(
      apple.x,
      apple.y,
      apple.z,
      apple.w,
    ).cameraAxis;
    expect(headingOf(axis), closeTo(70, 1e-9));
    expect(depressionOf(axis), closeTo(20, 1e-9));
  });

  test('accelerometer memberi sudut yang sama dengan quaternion', () {
    // Gaya saat diam selalu ke atas, dilihat dari sumbu HP.
    final up = _aim(200, 35, roll: 40).matrix[2];
    final force = (x: up[0] * 9.8, y: up[1] * 9.8, z: up[2] * 9.8);
    expect(depressionFromForce(force), closeTo(35, 1e-9));
  });

  test('jarak hanya ada untuk bidikan ke tanah', () {
    expect(
      groundDistance(height: 1.5, depression: 30),
      closeTo(2.598076211, 1e-9),
    );
    for (final depression in [-5.0, 0.0, 90.0, double.nan]) {
      expect(groundDistance(height: 1.5, depression: depression), isNull);
    }
    expect(groundDistance(height: 0, depression: 30), isNull);
  });

  test('rata-rata arah di sekitar utara tidak menjadi selatan', () {
    final result = circular([359, 1]);
    expect(angleGap(result.mean, 0), closeTo(0, 1e-9));
    expect(result.deviation, closeTo(1, 1e-3));
  });

  test('sudut dinormalkan di tepi rentang', () {
    expect(normalize(-1), 359);
    expect(normalize(360), 0);
    expect(normalize(-1e-20), 0);
    expect(angleGap(1, 359), 2);
  });

  test('quaternion rusak ditolak', () {
    expect(() => Attitude(0, 0, 0, 0), throwsFormatException);
    expect(() => Attitude(double.nan, 0, 0, 1), throwsFormatException);
  });

  test('HP tanpa kompas memakai accelerometer dan tidak punya arah', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('sensor_lab/events'),
          MockStreamHandler.inline(
            onListen: (_, sink) {
              for (final name in ['gyro', 'mag']) {
                sink.success({'kind': 'missing', 'name': name});
              }
              sink
                ..success({
                  'kind': 'attitude',
                  't': 1,
                  'v': [0.0, 0.0, 0.0, 0.0, 0.0],
                  'status': 0,
                })
                ..success({
                  'kind': 'accel',
                  't': 2,
                  'v': [0.0, 0.0, 9.8],
                  'status': 3,
                });
            },
          ),
        );
    final reading = await SensorFeed.watch().first;
    expect(reading.attitude, isNull);
    expect(reading.heading, isNull);
    expect(reading.depression, closeTo(90, 1e-9));
    expect(reading.emptyAttitudes, 1);
  });

  test('rekaman meringkas jeda, bacaan hilang, dan galat', () {
    final trial = _trial(Experiment.heading, [
      for (final ms in [0, 20, 40, 80, 100])
        _reading(90, 10, nanos: ms * 1000000),
    ], reference: 90);
    expect(trial.interval!.median, 20);
    expect(trial.gaps, 1);
    // Arah magnetik 90 ditambah deklinasi 0,8.
    expect(trial.error, closeTo(0.8, 1e-9));
    expect(trial.gridHeading, closeTo(90.6, 1e-9));
  });

  test('galat jarak dan sudut memakai acuan masing-masing', () {
    final readings = [_reading(0, 30), _reading(0, 30, nanos: 1)];
    expect(
      _trial(Experiment.distance, readings, reference: 2.5).error,
      closeTo(0.098, 1e-3),
    );
    expect(
      _trial(Experiment.angle, readings, reference: 29).error,
      closeTo(1, 1e-9),
    );
    expect(_trial(Experiment.still, readings, reference: 1).error, isNull);
  });

  test('jumlah kolom CSV selalu sama dengan judulnya', () {
    final trial = _trial(Experiment.still, [_reading(0, 30), _reading(0, 30)]);
    // Koma di dalam catatan bertanda petik bukan pemisah kolom.
    final row = trial.summaryRow.replaceAll(RegExp('"[^"]*"'), 'x');
    expect(row.split(','), hasLength(Trial.summaryHeader.split(',').length));
    expect(row, isNot(contains('\n')));
    expect(
      trial.sampleRows.first.split(','),
      hasLength(Trial.sampleHeader.split(',').length),
    );
  });
}
