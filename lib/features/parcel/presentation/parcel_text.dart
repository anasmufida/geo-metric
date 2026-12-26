import '../domain/models/parcel_failure.dart';
import '../domain/models/parcel_method.dart';

// Nama cara membuat bidang.
String methodText(ParcelMethod method) => switch (method) {
  ParcelMethod.manual => 'Gambar Manual',
  ParcelMethod.photo => 'Dari Titik Foto',
};

// Keterangan ketelitian di samping zona.
String precisionText(ParcelMethod method, int vertexCount) => switch (method) {
  ParcelMethod.manual => 'Tanpa akurasi GPS',
  ParcelMethod.photo => '$vertexCount titik foto',
};

// Penjelasan bahwa ukurannya hanya perkiraan.
String estimateText(ParcelMethod method) => switch (method) {
  ParcelMethod.manual =>
    'Estimasi dari gambar di peta. '
        'Batas resmi perlu pengukuran teliti.',
  ParcelMethod.photo =>
    'Estimasi dari posisi HP saat memotret. '
        'Batas resmi perlu pengukuran teliti.',
};

// Pesan kegagalan beserta langkah berikutnya, tanpa istilah database.
String parcelFailureText(ParcelFailure failure) => switch (failure) {
  ParcelFailure.emptyName => 'Isi nama bidang dulu.',
  ParcelFailure.invalidBoundary => 'Batas bidang belum bisa diukur.',
  ParcelFailure.invalidSource => 'Asal titik bidang tidak sesuai.',
  ParcelFailure.sourceDeleted =>
    'Ada titik foto yang sudah dihapus. Tutup pesan ini, '
        'lalu lepaskan titiknya.',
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
