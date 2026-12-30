import 'package:flutter/services.dart';

import '../../geospatial/orientation/device_attitude.dart';
import 'orientation_failure.dart';
import 'orientation_sample.dart';
import 'orientation_source.dart';

// Pembaca arah lewat kode Android dan iOS milik aplikasi.
class PlatformOrientationSource implements OrientationSource {
  // Jam bisa diganti saat tes.
  const PlatformOrientationSource({this._clock = DateTime.now});

  // Jalur bacaan sensor.
  static const events = EventChannel('geo_metric/orientation');

  // Jalur pertanyaan sekali jawab.
  static const calls = MethodChannel('geo_metric/orientation_info');

  // Pembaca waktu sekarang.
  final DateTime Function() _clock;

  @override
  Future<void> checkSupport() async {
    final String? answer;
    try {
      answer = await calls.invokeMethod<String>('support');
    } on PlatformException {
      throw OrientationFailure.platform;
    } on MissingPluginException {
      throw OrientationFailure.noOrientation;
    }
    switch (answer) {
      case 'ready':
        return;
      case 'noCompass':
        throw OrientationFailure.noCompass;
      default:
        throw OrientationFailure.noOrientation;
    }
  }

  @override
  Stream<OrientationSample> watch() => events
      .receiveBroadcastStream()
      .map(_sample)
      // Bentuk galat disamakan sebelum keluar dari sini.
      .handleError((Object _) => throw OrientationFailure.platform);

  @override
  Future<double?> declination({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final value = await calls.invokeMethod<double>('declination', [
        latitude,
        longitude,
      ]);
      return value != null && value.isFinite ? value : null;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  // Mengubah satu kiriman menjadi bacaan yang seragam.
  OrientationSample _sample(Object? event) {
    final data = event! as Map<Object?, Object?>;
    final values = [
      for (final value in data['q']! as List<Object?>)
        (value! as num).toDouble(),
    ];
    final [x, y, z, w] = values;
    final error = (data['error'] as num?)?.toDouble();
    return OrientationSample(
      attitude: switch (data['frame']) {
        // Android: timur, utara magnetik, atas.
        'eastNorthUp' => DeviceAttitude.tryParse(x, y, z, w),
        // iOS: utara magnetik, barat, atas.
        'northWestUp' => DeviceAttitude.tryParseNorthWestUp(x, y, z, w),
        // Kerangka yang tidak dikenal tidak ditebak.
        _ => null,
      },
      // Sistem mengirim umur, karena jam sensor berbeda dari jam HP.
      measuredAt: _clock()
          .subtract(Duration(microseconds: data['age']! as int))
          .toUtc(),
      accuracy: switch (data['status']) {
        0 => OrientationAccuracy.unreliable,
        1 => OrientationAccuracy.low,
        2 => OrientationAccuracy.medium,
        3 => OrientationAccuracy.high,
        _ => OrientationAccuracy.unknown,
      },
      // Nilai negatif berarti sistem tidak bisa memperkirakannya.
      headingError: error != null && error.isFinite && error >= 0
          ? error
          : null,
    );
  }
}
