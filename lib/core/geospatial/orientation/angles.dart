import 'dart:math';

// Mengubah derajat menjadi radian.
double toRadians(double degrees) => degrees * pi / 180;

// Mengubah radian menjadi derajat.
double toDegrees(double radians) => radians * 180 / pi;

// Membawa arah ke rentang 0 sampai kurang dari 360 derajat.
double normalizeHeading(double degrees) {
  final wrapped = degrees % 360;
  // Angka negatif yang sangat kecil bisa membulat menjadi tepat 360.
  return wrapped == 360 ? 0 : wrapped;
}

// Selisih terpendek dari b ke a, dari -180 sampai kurang dari 180 derajat.
double headingGap(double a, double b) => normalizeHeading(a - b + 180) - 180;
