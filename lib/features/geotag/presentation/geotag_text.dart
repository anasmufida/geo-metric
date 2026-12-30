import '../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../core/geospatial/models/geospatial_failure.dart';
import '../../../core/geospatial/projection/tm3_transformer.dart';
import '../../../core/platform/camera/camera_failure.dart';
import '../../../core/platform/location/location_text.dart';
import '../../../core/platform/photo_image/photo_stamper.dart';
import '../../../core/text/date_text.dart';
import '../domain/models/new_photo.dart';
import '../domain/models/photo_failure.dart';
import '../domain/models/photo_method.dart';
import 'offset_text.dart';

// Tulisan lintang dan bujur dengan enam angka desimal.
String positionText(GeographicCoordinate position) =>
    '${position.latitude.toStringAsFixed(6)}, '
    '${position.longitude.toStringAsFixed(6)}';

// Tulisan TM-3 dalam meter. Null jika titiknya di luar zona Indonesia.
String? gridText(GeographicCoordinate position) {
  try {
    final (:vertices, :zone, crossesBoundary: _) =
        Tm3Transformer.projectVertices([position]);
    final point = vertices.single;
    return 'TM-3 ${zone.code}   E ${point.easting.round()}   '
        'N ${point.northing.round()} m';
  } on GeospatialFailure {
    return null;
  }
}

// Nama asal koordinat.
String photoMethodText(PhotoMethod method) => switch (method) {
  PhotoMethod.direct => 'GPS langsung',
  PhotoMethod.offset => 'Estimasi objek',
};

// Baris yang dicetak ke foto. Isinya sama dengan data yang disimpan.
List<StampLine> stampLines(NewPhoto photo) => [
  if (photo.estimate?.offset case final offset?) ...[
    // Koordinatnya disebut estimasi sebelum angkanya terbaca.
    (text: 'ESTIMASI OBJEK', style: StampStyle.status),
    (text: positionText(photo.position), style: StampStyle.main),
    (
      text:
          '${headingText(offset.trueHeading)}   '
          '${distanceText(offset.distance)} dari HP',
      style: StampStyle.detail,
    ),
    // Akurasi GPS milik HP, jadi tidak ditulis di samping koordinat objek.
    (
      text: 'GPS perangkat ${accuracyText(photo.fix.accuracy)}',
      style: StampStyle.detail,
    ),
  ] else ...[
    (
      text:
          '${photoMethodText(photo.method)}   '
          '${accuracyText(photo.fix.accuracy)}',
      style: StampStyle.status,
    ),
    (text: positionText(photo.position), style: StampStyle.main),
  ],
  if (gridText(photo.position) case final grid?)
    (text: grid, style: StampStyle.detail),
  (text: zonedDateText(photo.capturedAt), style: StampStyle.detail),
];

// Judul, penjelasan, dan pesan tambahan saat kamera tidak bisa dipakai.
({String title, String description}) cameraFailureText(CameraFailure failure) =>
    switch (failure) {
      CameraFailure.denied || CameraFailure.deniedForever => (
        title: 'Akses kamera ditolak',
        description: 'Izinkan kamera di pengaturan perangkat.',
      ),
      CameraFailure.unavailable => (
        title: 'Kamera tidak ditemukan',
        description: 'Perangkat ini tidak punya kamera belakang.',
      ),
      CameraFailure.interrupted => (
        title: 'Kamera terputus',
        description: 'Kamera mungkin dipakai aplikasi lain. Coba lagi.',
      ),
      CameraFailure.capture || CameraFailure.platform => (
        title: 'Kamera gagal dibuka',
        description: 'Tutup aplikasi lain yang memakai kamera, lalu coba lagi.',
      ),
    };

// Pesan kegagalan beserta langkah berikutnya, tanpa istilah database.
String photoFailureText(PhotoFailure failure) => switch (failure) {
  PhotoFailure.noPosition =>
    'Posisi GPS belum siap. Tunggu sebentar, lalu coba lagi.',
  PhotoFailure.aimNotReady =>
    'Bidikan belum siap. Ikuti petunjuk di layar, lalu coba lagi.',
  PhotoFailure.aimMoved =>
    'HP bergerak saat memotret, jadi foto tidak disimpan. '
        'Tahan HP, lalu ulangi.',
  PhotoFailure.captureFailed => 'Foto gagal diambil. Coba lagi.',
  PhotoFailure.invalidImage => 'Foto tidak bisa diolah. Ambil ulang.',
  PhotoFailure.emptyName => 'Isi nama titik foto dulu.',
  PhotoFailure.notFound => 'Titik foto ini sudah tidak ada.',
  PhotoFailure.damaged => 'Data titik foto tidak lengkap.',
  PhotoFailure.storageFull =>
    'Penyimpanan HP penuh. Kosongkan ruang, lalu coba lagi.',
  PhotoFailure.storageBusy => 'Penyimpanan sedang dipakai. Coba lagi.',
  PhotoFailure.storageCorrupt =>
    'Berkas data tidak bisa dibaca. Isinya tidak dihapus.',
  PhotoFailure.storageUnsupported =>
    'Data dibuat versi aplikasi lain. Perbarui aplikasi untuk membukanya.',
  PhotoFailure.storageUnavailable =>
    'Penyimpanan aplikasi tidak bisa dibuka. Coba lagi.',
};

// Selisih waktu posisi dan foto, misalnya "0,8 detik sebelum foto".
String lagText(Duration lag) {
  final seconds = (lag.inMilliseconds.abs() / 1000)
      .toStringAsFixed(1)
      .replaceFirst('.', ',');
  // Jam GPS dan jam HP bisa sedikit berbeda.
  return '$seconds detik ${lag.isNegative ? 'setelah' : 'sebelum'} foto';
}
