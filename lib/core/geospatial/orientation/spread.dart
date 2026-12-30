import 'dart:math';

import 'angles.dart';

// Lebar rentang bacaan biasa: nilai terbesar dikurangi terkecil.
double linearSpread(List<double> values) =>
    values.reduce(max) - values.reduce(min);

// Lebar busur yang memuat semua arah, dalam derajat.
// Dihitung dari celah terbesar, jadi benar juga saat melewati utara.
double headingSpread(List<double> headings) {
  final sorted = [for (final heading in headings) normalizeHeading(heading)]
    ..sort();
  // Celah dari arah terakhir kembali ke arah pertama.
  var widest = sorted.first + 360 - sorted.last;
  for (var i = 1; i < sorted.length; i++) {
    widest = max(widest, sorted[i] - sorted[i - 1]);
  }
  return 360 - widest;
}
