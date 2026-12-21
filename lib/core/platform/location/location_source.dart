import 'location_fix.dart';

// Keadaan izin lokasi.
enum LocationAccess {
  // Belum pernah diminta atau pernah ditolak. Sistem tidak membedakannya.
  denied,
  // Ditolak permanen.
  deniedForever,
  // Diizinkan selama aplikasi dipakai.
  granted,
}

// Kontrak pengambil lokasi. Fitur memakai kontrak ini, bukan plugin.
abstract interface class LocationSource {
  // Memeriksa apakah layanan lokasi HP menyala.
  Future<bool> isServiceOn();

  // Membaca izin tanpa menampilkan dialog.
  Future<LocationAccess> checkAccess();

  // Meminta izin. Sistem bisa menampilkan dialog.
  Future<LocationAccess> requestAccess();

  // Memeriksa apakah pengguna hanya memberi lokasi perkiraan.
  Future<bool> isApproximate();

  // Mengambil satu posisi baru. Kegagalan dilempar sebagai LocationFailure.
  Future<LocationFix> currentFix({required Duration timeout});

  // Mengirim posisi terus-menerus selama didengarkan.
  // Kegagalan dikirim sebagai LocationFailure lewat aliran yang sama.
  Stream<LocationFix> watchFixes();

  // Membuka pengaturan izin aplikasi.
  Future<void> openAppSettings();

  // Membuka pengaturan lokasi HP.
  Future<void> openLocationSettings();
}
