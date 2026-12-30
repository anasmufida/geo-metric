import '../../../core/platform/orientation/orientation_failure.dart';
import '../../../core/text/measure_text.dart';
import '../domain/models/aim_reading.dart';
import '../domain/models/offset_assessment.dart';
import '../domain/models/photo_offset.dart';

// Delapan arah mata angin, searah jarum jam dari utara.
const _compassPoints = [
  'utara',
  'timur laut',
  'timur',
  'tenggara',
  'selatan',
  'barat daya',
  'barat',
  'barat laut',
];

// Nama mata angin terdekat, misalnya "timur".
String compassPointText(double heading) =>
    _compassPoints[(heading / 45).round() % _compassPoints.length];

// Tulisan arah, misalnya "90° timur".
String headingText(double heading) =>
    // Pembulatan ke 360 ditulis sebagai 0.
    '${heading.round() % 360}° ${compassPointText(heading)}';

// Tulisan sudut dengan satu angka desimal, misalnya "26,6°".
String angleText(double degrees) {
  final text = numberText(degrees.abs(), 1, keepsZeros: true);
  // Tanda kurang yang sebenarnya, bukan tanda hubung.
  return '${degrees < 0 ? '−' : ''}$text°';
}

// Tulisan jarak dengan satu angka desimal, misalnya "3,0 m".
String distanceText(double meters) =>
    '${numberText(meters, 1, keepsZeros: true)} m';

// Tulisan tinggi lensa sampai sentimeter, misalnya "1,50 m".
String heightText(double meters) =>
    '${numberText(meters, 2, keepsZeros: true)} m';

// Ringkasan letak objek dari HP, misalnya "3,0 m ke timur".
String offsetReachText(PhotoOffset offset) =>
    '${distanceText(offset.distance)} ke '
    '${compassPointText(offset.trueHeading)}';

// Mutu kompas dalam kata-kata.
String compassQualityText(CompassQuality quality) => switch (quality) {
  CompassQuality.unknown => 'Mutu kompas tidak diketahui',
  CompassQuality.unreliable => 'Kompas belum siap',
  CompassQuality.low => 'Mutu kompas rendah',
  CompassQuality.medium => 'Mutu kompas sedang',
  CompassQuality.high => 'Mutu kompas tinggi',
};

// Membaca tinggi yang diketik. Koma dan titik sama-sama diterima.
// Null jika bukan angka biasa.
double? parseHeight(String text) {
  final cleaned = text.trim().replaceFirst(',', '.');
  // Bentuk seperti 1e2, NaN, dan tanda kurang ditolak.
  return RegExp(r'^\d+(\.\d+)?$').hasMatch(cleaned)
      ? double.parse(cleaned)
      : null;
}

// Pesan untuk satu temuan beserta langkah berikutnya.
String offsetIssueText(OffsetIssue issue) => switch (issue) {
  OffsetIssue.badHeight => 'Tinggi lensa harus antara 0,5 dan 2,5 m.',
  OffsetIssue.noAim => 'Sensor arah belum siap. Tunggu sebentar.',
  OffsetIssue.staleAim => 'Sensor arah berhenti. Tunggu sebentar.',
  OffsetIssue.compassUnreliable || OffsetIssue.compassErrorTooLarge =>
    'Kompas belum akurat. Jauhkan dari besi, lalu gerakkan HP '
        'membentuk angka 8.',
  OffsetIssue.notDownward => 'Arahkan ke dasar objek di permukaan tanah.',
  OffsetIssue.tooSteep => 'Objek terlalu dekat. Mundur sedikit.',
  OffsetIssue.tooFar => 'Objek terlalu jauh. Dekati sampai kurang dari 10 m.',
  OffsetIssue.unstable => 'Sensor belum stabil. Tahan HP sebentar.',
  OffsetIssue.noPosition => 'Mencari posisi GPS.',
  OffsetIssue.stalePosition => 'Posisi GPS sudah lama. Tunggu yang baru.',
  OffsetIssue.approximatePosition =>
    'Aktifkan lokasi akurat di pengaturan untuk memotret.',
  OffsetIssue.noTrueNorth => 'Menentukan utara sebenarnya.',
  OffsetIssue.outsideArea => 'Lokasi ini di luar wilayah Indonesia.',
  OffsetIssue.heightUnchecked =>
    'Ukur dari tanah ke lensa, lalu sesuaikan tingginya. '
        'Ketuk jika sudah benar.',
  OffsetIssue.compassLow => 'Mutu kompas rendah. Arahnya bisa meleset.',
  OffsetIssue.compassErrorLarge =>
    'Arah kompas bisa meleset lebih dari 10 derajat.',
  OffsetIssue.compassUnknown =>
    'Mutu kompas tidak diketahui. Arahnya bisa meleset.',
  OffsetIssue.far => 'Objek cukup jauh. Mendekat agar estimasinya lebih baik.',
  OffsetIssue.weakPosition =>
    'Akurasi GPS perangkat rendah. Tunggu di tempat terbuka.',
};

// Judul dan penjelasan saat arah HP tidak bisa dibaca.
({String title, String description}) orientationFailureText(
  OrientationFailure failure,
) => switch (failure) {
  OrientationFailure.noCompass => (
    title: 'Estimasi tidak tersedia',
    description:
        'HP ini tidak punya kompas, jadi sensornya tidak mendukung '
        'Estimasi Objek. Anda tetap bisa mencatat posisi HP.',
  ),
  OrientationFailure.noOrientation || OrientationFailure.emptyReadings => (
    title: 'Estimasi tidak tersedia',
    description:
        'Sensor arah di HP ini tidak mendukung Estimasi Objek. '
        'Anda tetap bisa mencatat posisi HP.',
  ),
  OrientationFailure.silent || OrientationFailure.platform => (
    title: 'Sensor arah tidak merespons',
    description: 'Coba lagi, atau catat posisi HP saja.',
  ),
};
