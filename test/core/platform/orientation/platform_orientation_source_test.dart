import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/orientation/aim_direction.dart';
import 'package:geo_metric/core/platform/orientation/orientation_failure.dart';
import 'package:geo_metric/core/platform/orientation/orientation_sample.dart';
import 'package:geo_metric/core/platform/orientation/platform_orientation_source.dart';

import '../../geospatial/attitudes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime.utc(2026, 12, 30, 3);
  final source = PlatformOrientationSource(clock: () => now);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void answer(Object? Function(MethodCall call)? handler) {
    messenger.setMockMethodCallHandler(
      PlatformOrientationSource.calls,
      handler == null ? null : (call) async => handler(call),
    );
    addTearDown(
      () => messenger.setMockMethodCallHandler(
        PlatformOrientationSource.calls,
        null,
      ),
    );
  }

  // Mengirim kejadian lewat jalur sensor yang sebenarnya.
  final log = <String>[];
  void stream(void Function(MockStreamHandlerEventSink sink) send) {
    log.clear();
    messenger.setMockStreamHandler(
      PlatformOrientationSource.events,
      MockStreamHandler.inline(
        onListen: (_, sink) {
          log.add('listen');
          send(sink);
        },
        onCancel: (_) => log.add('cancel'),
      ),
    );
    addTearDown(
      () => messenger.setMockStreamHandler(
        PlatformOrientationSource.events,
        null,
      ),
    );
  }

  Map<String, Object?> event({
    List<double>? q,
    String frame = 'eastNorthUp',
    int age = 20000,
    int? status = 3,
    double? error,
  }) {
    final a = aimed(heading: 90, depression: 30);
    return {
      'frame': frame,
      'q': q ?? [a.x, a.y, a.z, a.w],
      'age': age,
      'status': status,
      'error': ?error,
    };
  }

  test('kelengkapan sensor', () async {
    answer((_) => 'ready');
    await source.checkSupport();
    for (final (reply, failure) in [
      ('noCompass', OrientationFailure.noCompass),
      ('noOrientation', OrientationFailure.noOrientation),
      (null, OrientationFailure.noOrientation),
    ]) {
      answer((_) => reply);
      await expectLater(source.checkSupport(), throwsA(failure));
    }
    answer((_) => throw PlatformException(code: 'x'));
    await expectLater(
      source.checkSupport(),
      throwsA(OrientationFailure.platform),
    );
    answer(null);
    await expectLater(
      source.checkSupport(),
      throwsA(OrientationFailure.noOrientation),
    );
  });

  test('bacaan Android diterjemahkan dan sensornya dimatikan', () async {
    stream((sink) => sink.success(event(error: 12)));
    final sample = await source.watch().first;
    final direction = AimDirection.of(sample.attitude!.cameraAxis);
    expect(direction.heading, closeTo(90, 1e-9));
    expect(direction.depression, closeTo(30, 1e-9));
    expect(sample.measuredAt, now.subtract(const Duration(milliseconds: 20)));
    expect(sample.accuracy, OrientationAccuracy.high);
    expect(sample.headingError, 12);
    await pumpEventQueue();
    expect(log, ['listen', 'cancel']);
  });

  test('kerangka iOS, kerangka asing, dan quaternion nol', () async {
    stream((sink) {
      sink
        ..success(event(frame: 'northWestUp', q: [0, 0, 0, 1]))
        ..success(event(frame: 'asing'))
        ..success(event(q: [0, 0, 0, 0]))
        ..success(event(status: null, error: -1))
        ..success(event(status: 0));
    });
    final samples = await source.watch().take(5).toList();
    expect(samples[0].isValid, isTrue);
    expect(samples[1].isValid, isFalse);
    expect(samples[2].isValid, isFalse);
    expect(samples[3].accuracy, OrientationAccuracy.unknown);
    expect(samples[3].headingError, isNull);
    expect(samples[4].accuracy, OrientationAccuracy.unreliable);
  });

  test('galat dan bentuk data yang salah', () async {
    stream((sink) => sink.error(code: 'unavailable'));
    await expectLater(
      source.watch().first,
      throwsA(OrientationFailure.platform),
    );
    stream((sink) => sink.success({'q': 'bukan angka'}));
    await expectLater(
      source.watch().first,
      throwsA(OrientationFailure.platform),
    );
  });

  test('selisih utara', () async {
    MethodCall? received;
    answer((call) {
      received = call;
      return 0.78;
    });
    expect(await source.declination(latitude: -7.7, longitude: 110.35), 0.78);
    expect(received!.method, 'declination');
    expect(received!.arguments, [-7.7, 110.35]);
    answer((_) => null);
    expect(await source.declination(latitude: 0, longitude: 0), isNull);
    answer((_) => double.nan);
    expect(await source.declination(latitude: 0, longitude: 0), isNull);
    answer(null);
    expect(await source.declination(latitude: 0, longitude: 0), isNull);
  });
}
