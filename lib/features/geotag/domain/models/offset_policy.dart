import '../../../../core/geospatial/orientation/angles.dart';

// Batas pemakaian Estimasi Objek. Semua angkanya kebijakan sementara dari
// hitungan rumus, belum dibuktikan dengan pengukuran di lapangan.
class OffsetPolicy {
  // Setiap batas bisa diganti tanpa menyentuh rumus.
  const OffsetPolicy({
    this.minDepression = 8.5,
    this.clearDepression = 15,
    this.maxDepression = 80,
    this.clearDistance = 5,
    this.maxDistance = 10,
    this.minHeight = 0.5,
    this.maxHeight = 2.5,
    this.maxReadingAge = const Duration(milliseconds: 200),
    this.window = const Duration(seconds: 1),
    this.minWindowSpan = const Duration(milliseconds: 800),
    this.minReadings = 10,
    this.maxDepressionSpread = 2,
    this.maxHeadingSpread = 4,
    this.clearHeadingError = 10,
    this.maxHeadingError = 20,
  });

  // Sudut ke bawah dalam derajat: terendah yang diterima, terendah tanpa
  // peringatan, dan tertinggi yang diterima.
  final double minDepression;
  final double clearDepression;
  final double maxDepression;

  // Jarak dalam meter: terjauh tanpa peringatan dan terjauh yang diterima.
  final double clearDistance;
  final double maxDistance;

  // Tinggi lensa dari tanah yang masuk akal, dalam meter.
  final double minHeight;
  final double maxHeight;

  // Bacaan sensor yang lebih tua dari ini tidak dipakai untuk foto.
  final Duration maxReadingAge;

  // Lama pengamatan untuk menilai HP cukup diam.
  final Duration window;

  // Rentang waktu dan jumlah bacaan terkecil di dalam jendela.
  final Duration minWindowSpan;
  final int minReadings;

  // Lebar goyangan terbesar selama jendela, dalam derajat.
  // Setengahnya, yaitu 1 derajat, menggeser jarak 5 m sebesar 0,34 m.
  final double maxDepressionSpread;
  final double maxHeadingSpread;

  // Perkiraan galat arah dari HP: batas tanpa peringatan dan batas terima.
  // Salah 20 derajat menggeser objek pada jarak 5 m sebesar 1,7 m.
  final double clearHeadingError;
  final double maxHeadingError;

  // Tanda tinggi lensa masuk akal. NaN dianggap tidak.
  bool acceptsHeight(double height) =>
      height >= minHeight && height <= maxHeight;

  // Tanda bidikan bergeser terlalu jauh dari yang sudah dikunci.
  bool hasMoved({
    required double fromDepression,
    required double toDepression,
    required double fromHeading,
    required double? toHeading,
  }) =>
      (toDepression - fromDepression).abs() > maxDepressionSpread ||
      toHeading == null ||
      headingGap(toHeading, fromHeading).abs() > maxHeadingSpread;
}
