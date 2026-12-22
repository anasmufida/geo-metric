import 'dart:math';

// Proyeksi silinder rebah memakai deret Krüger pada ellipsoid WGS84.
// Hasilnya meter dari meridian tengah dan khatulistiwa, sebelum digeser.
abstract final class TransverseMercator {
  // Jari-jari khatulistiwa dalam meter.
  static const semiMajorAxis = 6378137.0;

  // Kepepatan bumi: selisih jari-jari khatulistiwa dan kutub.
  static const flattening = 1 / 298.257223563;

  // Kepepatan ketiga, bilangan kecil yang dipakai deret.
  static const _n = flattening / (2 - flattening);

  // Eksentrisitas, ukuran kelonjongan ellipsoid.
  static final _e = sqrt(flattening * (2 - flattening));

  // Jari-jari rata-rata supaya panjang meridian tetap benar.
  static const _radius =
      semiMajorAxis / (1 + _n) * (1 + _n * _n / 4 + _n * _n * _n * _n / 64);

  // Koefisien deret dari bola ke bidang datar.
  static const _forward = [
    _n * (1 / 2 + _n * (-2 / 3 + _n * (5 / 16 + _n * 41 / 180))),
    _n * _n * (13 / 48 + _n * (-3 / 5 + _n * 557 / 1440)),
    _n * _n * _n * (61 / 240 - _n * 103 / 140),
    _n * _n * _n * _n * 49561 / 161280,
  ];

  // Koefisien deret dari bidang datar kembali ke bola.
  static const _inverse = [
    _n * (1 / 2 + _n * (-2 / 3 + _n * (37 / 96 - _n / 360))),
    _n * _n * (1 / 48 + _n * (1 / 15 - _n * 437 / 1440)),
    _n * _n * _n * (17 / 480 - _n * 37 / 840),
    _n * _n * _n * _n * 4397 / 161280,
  ];

  // Setiap ulangan memperkecil galat lintang sekitar 150 kali.
  static const _latitudeSteps = 8;

  // Mengubah sudut dalam radian menjadi meter.
  static ({double x, double y}) forward({
    required double latitude,
    required double deltaLongitude,
    required double scale,
  }) {
    final sine = sin(latitude);
    // Ganti lintang ellipsoid dengan lintang bola yang setara.
    final t = _sinh(_atanh(sine) - _e * _atanh(_e * sine));
    // Proyeksikan bola ke silinder rebah.
    final xi = atan2(t, cos(deltaLongitude));
    final eta = _atanh(sin(deltaLongitude) / sqrt(1 + t * t));
    // Tambahkan koreksi kecil karena bumi tidak bulat sempurna.
    var x = eta;
    var y = xi;
    for (final (i, a) in _forward.indexed) {
      final k = 2 * (i + 1);
      x += a * cos(k * xi) * _sinh(k * eta);
      y += a * sin(k * xi) * _cosh(k * eta);
    }
    return (x: scale * _radius * x, y: scale * _radius * y);
  }

  // Mengubah meter kembali menjadi sudut dalam radian.
  static ({double latitude, double deltaLongitude}) inverse({
    required double x,
    required double y,
    required double scale,
  }) {
    final eta = x / (scale * _radius);
    final xi = y / (scale * _radius);
    // Buang koreksi ellipsoid untuk mendapat posisi di bola.
    var etaSphere = eta;
    var xiSphere = xi;
    for (final (i, b) in _inverse.indexed) {
      final k = 2 * (i + 1);
      etaSphere -= b * cos(k * xi) * _sinh(k * eta);
      xiSphere -= b * sin(k * xi) * _cosh(k * eta);
    }
    // Lintang bola, lalu bentuk isometriknya.
    final isometric = _atanh(sin(xiSphere) / _cosh(etaSphere));
    // Cari lintang ellipsoid dengan perbaikan berulang.
    var sine = _tanh(isometric);
    for (var step = 0; step < _latitudeSteps; step++) {
      sine = _tanh(isometric + _e * _atanh(_e * sine));
    }
    return (
      latitude: asin(sine),
      deltaLongitude: atan2(_sinh(etaSphere), cos(xiSphere)),
    );
  }

  // Fungsi hiperbolik yang tidak tersedia di pustaka Dart.
  static double _sinh(double v) => (exp(v) - exp(-v)) / 2;
  static double _cosh(double v) => (exp(v) + exp(-v)) / 2;
  static double _tanh(double v) => _sinh(v) / _cosh(v);
  static double _atanh(double v) => log((1 + v) / (1 - v)) / 2;
}
