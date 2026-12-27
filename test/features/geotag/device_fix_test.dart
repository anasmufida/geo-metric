import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/features/geotag/domain/models/device_fix.dart';

import 'sample_photos.dart';

void main() {
  DeviceFix? parse({
    double latitude = -7.7,
    double longitude = 110.35,
    double? accuracy = 3,
    Duration measuredAgo = Duration.zero,
    Duration receivedAgo = Duration.zero,
  }) => DeviceFix.tryParse(
    latitude: latitude,
    longitude: longitude,
    accuracy: accuracy,
    measuredAt: sampleTime.subtract(measuredAgo),
    receivedAt: sampleTime.subtract(receivedAgo),
    source: FixSource.stream,
  );

  test('angka yang tidak boleh dicatat ditolak', () {
    expect(parse(), isNotNull);
    expect(parse(latitude: 0, longitude: 0), isNull);
    expect(parse(latitude: double.nan), isNull);
    expect(parse(latitude: 91), isNull);
    expect(parse(longitude: double.infinity), isNull);
    expect(parse(accuracy: null), isNull);
    expect(parse(accuracy: -1), isNull);
    expect(parse(accuracy: double.nan), isNull);
    // Kota Pontianak berada di khatulistiwa, jadi lintang 0 saja tetap sah.
    expect(parse(latitude: 0, longitude: 109.3), isNotNull);
  });

  test('umur dihitung dari waktu yang paling lama', () {
    bool isFresh(Duration measured, Duration received) => parse(
      measuredAgo: measured,
      receivedAgo: received,
    )!.isFreshAt(sampleTime);
    const second = Duration(seconds: 1);
    expect(isFresh(second * 5, second), isTrue);
    expect(isFresh(second * 5.001, second), isFalse);
    // Posisi simpanan yang baru dikirim tetap dianggap lama.
    expect(isFresh(second * 60, Duration.zero), isFalse);
    // Jam GPS yang lebih maju tidak membuat posisi selalu baru.
    expect(isFresh(second * -60, second * 6), isFalse);
    expect(isFresh(second * -1, Duration.zero), isTrue);
  });

  test('akurasi buruk hanya diperingatkan', () {
    expect(parse(accuracy: 20)!.isWeak, isFalse);
    expect(parse(accuracy: 20.1)!.isWeak, isTrue);
  });
}
