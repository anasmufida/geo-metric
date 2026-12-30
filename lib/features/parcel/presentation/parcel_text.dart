import '../../../core/geospatial/geometry/point_in_polygon.dart';
import '../domain/models/parcel_failure.dart';
import '../domain/models/parcel_method.dart';

// Nama cara membuat bidang.
String methodText(ParcelMethod method) => switch (method) {
  ParcelMethod.manual => 'Gambar Manual',
  ParcelMethod.photo => 'Dari Titik Foto',
};

// Keterangan ketelitian di samping zona.
// Gambar Manual boleh memuat sudut yang ditempelkan ke foto.
String precisionText(
  ParcelMethod method, {
  required int vertexCount,
  required int photoCount,
  // Bagian dari titik foto yang letaknya perkiraan.
  int estimateCount = 0,
}) {
  final text = switch (method) {
    ParcelMethod.manual when photoCount > 0 =>
      '$photoCount dari $vertexCount titik dari foto',
    ParcelMethod.manual => 'Tanpa akurasi GPS',
    ParcelMethod.photo => '$vertexCount titik foto',
  };
  return estimateCount > 0 ? '$text, $estimateCount estimasi objek' : text;
}

// Penjelasan bahwa ukurannya hanya perkiraan.
String estimateText(
  ParcelMethod method, {
  required int photoCount,
  int estimateCount = 0,
}) => switch (method) {
  _ when estimateCount > 0 =>
    '$estimateCount titik adalah estimasi posisi objek, bukan hasil GPS. '
        'Batas resmi perlu pengukuran teliti.',
  ParcelMethod.manual when photoCount > 0 =>
    'Estimasi dari gambar di peta dan posisi HP saat memotret. '
        'Batas resmi perlu pengukuran teliti.',
  ParcelMethod.manual =>
    'Estimasi dari gambar di peta. '
        'Batas resmi perlu pengukuran teliti.',
  ParcelMethod.photo =>
    'Estimasi dari posisi HP saat memotret. '
        'Batas resmi perlu pengukuran teliti.',
};

// Letak foto terhadap bidang.
String locationText(PointLocation location) => switch (location) {
  PointLocation.inside => 'Di dalam bidang',
  PointLocation.boundary => 'Tepat di batas',
  PointLocation.outside => 'Di luar bidang',
};

// Pesan kegagalan beserta langkah berikutnya, tanpa istilah database.
String parcelFailureText(ParcelFailure failure) => switch (failure) {
  ParcelFailure.emptyName => 'Isi nama bidang dulu.',
  ParcelFailure.invalidBoundary => 'Batas bidang belum bisa diukur.',
  ParcelFailure.invalidSource => 'Asal titik bidang tidak sesuai.',
  ParcelFailure.sourceDeleted =>
    'Ada titik foto yang sudah dihapus. Tutup pesan ini, '
        'lalu lepaskan titiknya.',
  ParcelFailure.documentationDeleted =>
    'Ada foto dokumentasi yang sudah dihapus. '
        'Periksa lagi pilihan fotonya.',
  ParcelFailure.notFound => 'Bidang ini sudah tidak ada.',
  ParcelFailure.damaged => 'Data bidang tidak lengkap.',
  ParcelFailure.storageFull =>
    'Penyimpanan HP penuh. Kosongkan ruang, lalu coba lagi.',
  ParcelFailure.storageBusy => 'Penyimpanan sedang dipakai. Coba lagi.',
  ParcelFailure.storageCorrupt =>
    'Berkas data tidak bisa dibaca. Isinya tidak dihapus.',
  ParcelFailure.storageUnsupported =>
    'Data dibuat versi aplikasi lain. Perbarui aplikasi untuk membukanya.',
  ParcelFailure.storageUnavailable =>
    'Penyimpanan aplikasi tidak bisa dibuka. Coba lagi.',
};
