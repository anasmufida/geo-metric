import 'location_failure.dart';
import 'location_fix.dart';

// Tulisan akurasi, misalnya "± 3,4 m".
String accuracyText(double? accuracy) {
  if (accuracy == null) return 'Akurasi tidak diketahui';
  // Satu angka desimal hanya berguna untuk nilai kecil.
  final value = accuracy < 10
      ? accuracy
            .toStringAsFixed(1)
            .replaceFirst('.0', '')
            .replaceFirst('.', ',')
      : accuracy.round().toString();
  return '± $value m';
}

// Tulisan lintang dan bujur dengan enam angka desimal.
String coordinateText(LocationFix fix) =>
    '${fix.latitude.toStringAsFixed(6)}, ${fix.longitude.toStringAsFixed(6)}';

// Tulisan waktu ukur menurut jam HP.
String timeText(DateTime time) {
  final local = time.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  final clock = '${two(local.hour)}.${two(local.minute)}.${two(local.second)}';
  return '${two(local.day)}/${two(local.month)}/${local.year} $clock';
}

// Pesan singkat untuk setiap penyebab kegagalan.
String failureText(LocationFailure failure) => switch (failure) {
  LocationFailure.serviceOff => 'Lokasi HP mati. Nyalakan di pengaturan',
  LocationFailure.denied => 'Izin lokasi ditolak. Tekan untuk meminta lagi',
  LocationFailure.deniedForever =>
    'Akses lokasi ditolak. Aktifkan di pengaturan',
  LocationFailure.timeout =>
    'Posisi belum ditemukan. Pindah ke tempat terbuka, lalu coba lagi',
  LocationFailure.unavailable => 'HP belum bisa menentukan posisi. Coba lagi',
  LocationFailure.invalid => 'Posisi yang diterima tidak sah. Coba lagi',
  LocationFailure.platform => 'Lokasi gagal dibaca. Coba lagi',
};

// Judul, penjelasan, dan tulisan tombol saat masalahnya ada di pengaturan.
({String title, String description, String action}) settingsText(
  LocationFailure failure,
) => switch (failure) {
  // Bedakan lokasi HP yang mati dengan izin yang ditolak.
  LocationFailure.serviceOff => (
    title: 'Lokasi HP mati',
    description:
        'Nyalakan lokasi HP untuk melihat posisi Anda. '
        'Peta tetap bisa digunakan tanpa lokasi.',
    action: 'Buka pengaturan lokasi',
  ),
  _ => (
    title: 'Akses lokasi ditolak',
    description:
        'Aktifkan izin lokasi untuk melihat posisi Anda. '
        'Peta tetap bisa digunakan tanpa lokasi.',
    action: 'Buka pengaturan',
  ),
};
