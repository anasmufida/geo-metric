import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/features/report/data/qr/qr_encoder.dart';
import 'package:geo_metric/features/report/domain/export_file_name.dart';
import 'package:geo_metric/features/report/domain/location_link.dart';
import 'package:geo_metric/features/report/domain/models/qr_matrix.dart';

void main() {
  group('nama berkas', () {
    final time = DateTime(2026, 12, 30, 9);
    for (final (input, expected) in [
      ('Kebun Sleman', 'Kebun Sleman'),
      ('  Kebun   A ', 'Kebun A'),
      ('../../etc/passwd', 'etc passwd'),
      (r'a\b:c*d?e"f<g>h|i', 'a b c d e f g h i'),
      ('.tersembunyi.', 'tersembunyi'),
      ('baris\nbaru\u0000', 'baris baru'),
      ('Sawah \u202Egpj.exe', 'Sawah gpj.exe'),
      ('Lahan Ñandú 🌾', 'Lahan Ñandú 🌾'),
      ('///', 'Bidang'),
      ('', 'Bidang'),
    ]) {
      test('"$input"', () {
        expect(exportFileName(input, time), '$expected 2026-12-30');
      });
    }

    test('nama terpanjang masih di bawah batas sistem berkas', () {
      final name = '${exportFileName('🌾' * 200, time)}.pdf';
      expect(utf8.encode(name).length, lessThan(255));
    });
  });

  group('tautan peta', () {
    test('lintang lebih dulu, koma ditulis %2C', () {
      final point = GeographicCoordinate(
        latitude: -7.700723123456,
        longitude: 110.351088654321,
      );
      final link = mapsLink(point);
      expect(
        link,
        'https://www.google.com/maps/search/?api=1'
        '&query=-7.7007231%2C110.3510887',
      );
      expect(Uri.parse(link).queryParameters, {
        'api': '1',
        'query': '-7.7007231,110.3510887',
      });
    });

    test('angka sangat kecil tidak ditulis dengan huruf e', () {
      final point = GeographicCoordinate(latitude: 1e-9, longitude: 95);
      expect(mapsLink(point), endsWith('=0.0000000%2C95.0000000'));
    });
  });

  group('kode QR', () {
    test('ukurannya sah dan tepi putihnya empat kotak', () {
      final qr = encodeQr('https://www.google.com/maps/search/?api=1');
      expect((qr.rows.length - 17) % 4, 0);
      expect(qr.rows.every((row) => row.length == qr.rows.length), isTrue);
      expect(qr.side, qr.rows.length + 8);
      // Pojok kiri atas selalu penanda tujuh kotak hitam.
      expect(qr.rows.first.take(8), [...List.filled(7, true), false]);
      final dark = qr.rows.expand((row) => row).where((value) => value).length;
      expect(qr.runs.fold(0, (sum, run) => sum + run.$3), dark);
      for (final (x, y, length) in qr.runs) {
        expect(x, greaterThanOrEqualTo(4));
        expect(y, greaterThanOrEqualTo(4));
        expect(x + length, lessThanOrEqualTo(qr.side - 4));
      }
    });

    test('isi terpanjang diterima, satu huruf lebih ditolak', () {
      // Batas versi 40 dengan koreksi M adalah 2.331 bita.
      expect(encodeQr('a' * 2331).rows, hasLength(177));
      expect(() => encodeQr('a' * 2332), throwsA(isA<QrTooLong>()));
    });
  });
}
