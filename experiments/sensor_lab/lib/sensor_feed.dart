import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'orientation_math.dart';

// Keadaan semua sensor pada satu saat orientasi baru datang.
class Reading {
  // Bacaan pendukung boleh kosong sampai sensornya mengirim data.
  const Reading({
    required this.nanos,
    this.attitude,
    this.force,
    this.spin,
    this.field,
    this.magStatus,
    this.headingAccuracy,
    this.emptyAttitudes = 0,
  });

  // Waktu sensor sejak HP menyala. Bukan jam dinding.
  final int nanos;

  // Orientasi gabungan. Kosong jika HP tidak punya kompas.
  final Attitude? attitude;

  // Accelerometer dalam m/s², gyroscope rad/s, magnetometer mikrotesla.
  final Vec3? force;
  final Vec3? spin;
  final Vec3? field;

  // Status magnetometer dari sistem. Ini tingkatan, bukan derajat.
  final int? magStatus;

  // Perkiraan galat arah dari sistem dalam derajat, jika ada.
  final double? headingAccuracy;

  // Banyaknya orientasi berisi nol yang dikirim sistem.
  final int emptyAttitudes;

  // Bidikan kamera belakang. Tanpa orientasi, sudut dari accelerometer.
  double get depression => switch (attitude) {
    final attitude? => depressionOf(attitude.cameraAxis),
    null => forceDepression ?? double.nan,
  };

  // Arah hanya ada kalau orientasinya ada. Tidak pernah ditebak.
  double? get heading => switch (attitude) {
    final attitude? => headingOf(attitude.cameraAxis),
    null => null,
  };

  // Kemiringan menurut accelerometer saja.
  double? get forceDepression => switch (force) {
    final force? => depressionFromForce(force),
    null => null,
  };
}

// Penghubung ke kode Kotlin dan Swift.
abstract final class SensorFeed {
  static const _events = EventChannel('sensor_lab/events');
  static const _info = MethodChannel('sensor_lab/info');

  // Model HP dan daftar sensor.
  static Future<Map<Object?, Object?>> device() async =>
      await _info.invokeMethod<Map<Object?, Object?>>('device') ?? const {};

  // Jam sensor saat ini.
  static Future<int> clock() async => (await _info.invokeMethod<int>('clock'))!;

  // Deklinasi dalam derajat, positif ke timur. Kosong jika tidak tersedia.
  static Future<double?> declination(
    double latitude,
    double longitude,
    double altitude,
  ) => _info.invokeMethod<double>('declination', [
    latitude,
    longitude,
    altitude,
  ]);

  // Bacaan baru setiap orientasi berubah. Sensor mati saat berhenti didengar.
  static Stream<Reading> watch() async* {
    Vec3? force;
    Vec3? spin;
    Vec3? field;
    int? status;
    double? accuracy;
    // Tanpa magnetometer, orientasi gabungan tidak punya arah yang sah.
    var fused = true;
    var empty = 0;
    final isApple = defaultTargetPlatform == TargetPlatform.iOS;
    await for (final event in _events.receiveBroadcastStream()) {
      final data = event as Map<Object?, Object?>;
      if (data['kind'] == 'missing') {
        final name = data['name'];
        // Tanpa accelerometer tidak ada yang bisa diukur.
        if (isApple || name == 'accel') {
          throw StateError('Sensor $name tidak tersedia');
        }
        if (name == 'mag' || name == 'attitude') fused = false;
        continue;
      }
      final v = (data['v']! as List<Object?>).cast<double>();
      switch (data['kind']) {
        case 'accel':
          force = (x: v[0], y: v[1], z: v[2]);
          // Accelerometer memimpin kalau orientasi gabungan tidak bisa dipakai.
          if (!fused && depressionFromForce(force) != null) {
            yield Reading(
              nanos: data['t']! as int,
              force: force,
              spin: spin,
              emptyAttitudes: empty,
            );
          }
        case 'gyro':
          spin = (x: v[0], y: v[1], z: v[2]);
        case 'mag':
          field = (x: v[0], y: v[1], z: v[2]);
          status = data['status'] as int?;
        case 'heading':
          accuracy = v[0] < 0 ? null : v[0];
        case 'attitude':
          // Sebagian HP mendaftarkan sensor ini tetapi hanya mengirim nol.
          if (v.take(4).every((n) => n == 0)) {
            empty++;
            continue;
          }
          if (!fused) continue;
          // Android menaruh perkiraan galat arah di angka kelima, dalam radian.
          if (!isApple) {
            accuracy = v.length > 4 && v[4] >= 0 ? degrees(v[4]) : null;
          }
          yield Reading(
            nanos: data['t']! as int,
            attitude: isApple
                ? Attitude.fromNorthWestUp(v[0], v[1], v[2], v[3])
                : Attitude(v[0], v[1], v[2], v[3]),
            force: force,
            spin: spin,
            field: field,
            magStatus: status,
            headingAccuracy: accuracy,
            emptyAttitudes: empty,
          );
      }
    }
  }
}
