import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/map/map_scale.dart';

void main() {
  test('zoom 0 di khatulistiwa cocok dengan keliling bumi', () {
    // Keliling 40.075.016,686 m dibagi 256 piksel.
    expect(
      MapScale.metersPerPixel(latitude: 0, zoom: 0),
      closeTo(156543.034, 0.001),
    );
  });

  test('satu tingkat zoom membagi dua jarak per piksel', () {
    final far = MapScale.metersPerPixel(latitude: -7.7, zoom: 15);
    final near = MapScale.metersPerPixel(latitude: -7.7, zoom: 16);
    expect(far / near, closeTo(2, 1e-9));
  });

  test('lintang 60 derajat memiliki setengah jarak khatulistiwa', () {
    final equator = MapScale.metersPerPixel(latitude: 0, zoom: 15);
    final north = MapScale.metersPerPixel(latitude: 60, zoom: 15);
    expect(north / equator, closeTo(0.5, 1e-9));
  });

  test('contoh hitungan tangan di zoom 15', () {
    // 156543,034 / 2^15 = 4,777 m per piksel, 64 piksel = 305,8 m.
    final scale = MapScale.fit(latitude: 0, zoom: 15, maxWidth: 64);
    expect(scale.label, '200 m');
    expect(scale.width, closeTo(200 / 4.7773, 0.01));
  });

  test('garis selalu muat dan angkanya bulat', () {
    for (var zoom = 3.0; zoom <= 19; zoom += 0.25) {
      for (final latitude in [-85.0, -7.7, 0.0, 60.0]) {
        final scale = MapScale.fit(
          latitude: latitude,
          zoom: zoom,
          maxWidth: 64,
        );
        expect(scale.width, lessThanOrEqualTo(64 + 1e-9));
        // Loncatan terbesar dari 2 ke 5, jadi garis tidak lebih pendek dari ini.
        expect(scale.width, greaterThan(64 / 2.5 - 1e-9));
        final front =
            scale.meters / pow(10, (log(scale.meters) / ln10 + 1e-9).floor());
        expect([1, 2, 5].any((step) => (front - step).abs() < 1e-6), isTrue);
      }
    }
  });

  test('satuan mengikuti besar jarak', () {
    expect(const MapScale(meters: 5000, width: 1).label, '5 km');
    expect(const MapScale(meters: 50, width: 1).label, '50 m');
    expect(const MapScale(meters: 0.5, width: 1).label, '50 cm');
  });
}
