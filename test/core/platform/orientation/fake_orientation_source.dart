import 'dart:async';

import 'package:geo_metric/core/geospatial/orientation/device_attitude.dart';
import 'package:geo_metric/core/platform/orientation/orientation_failure.dart';
import 'package:geo_metric/core/platform/orientation/orientation_sample.dart';
import 'package:geo_metric/core/platform/orientation/orientation_source.dart';

import '../../geospatial/attitudes.dart';

// Sensor arah tiruan. Hanya ada di folder tes.
class FakeOrientationSource implements OrientationSource {
  // Galat pemeriksaan. Null berarti sensornya lengkap.
  OrientationFailure? supportFailure;

  // Jawaban selisih ke utara sebenarnya.
  double? north = 0.8;

  // Urutan panggilan yang diterima.
  final calls = <String>[];

  // Semua aliran yang pernah dibuka.
  final streams = <StreamController<OrientationSample>>[];

  // Aliran yang masih didengarkan.
  int get active => streams.where((stream) => stream.hasListener).length;

  void send(OrientationSample sample) {
    if (streams.lastOrNull case final stream? when stream.hasListener) {
      stream.add(sample);
    }
  }

  void fail(OrientationFailure failure) => streams.last.addError(failure);

  @override
  Future<void> checkSupport() async {
    calls.add('support');
    if (supportFailure case final failure?) throw failure;
  }

  @override
  Stream<OrientationSample> watch() {
    calls.add('watch');
    final stream = StreamController<OrientationSample>(sync: true);
    streams.add(stream);
    return stream.stream;
  }

  @override
  Future<double?> declination({
    required double latitude,
    required double longitude,
  }) async {
    calls.add('declination');
    return north;
  }
}

// Bacaan buatan, bukan hasil sensor.
OrientationSample sampleAim(
  DateTime at, {
  double heading = 90,
  double depression = 30,
  OrientationAccuracy accuracy = OrientationAccuracy.high,
  double? headingError,
  bool isValid = true,
}) => OrientationSample(
  attitude: isValid
      ? aimed(heading: heading, depression: depression)
      : DeviceAttitude.tryParse(0, 0, 0, 0),
  measuredAt: at,
  accuracy: accuracy,
  headingError: headingError,
);
