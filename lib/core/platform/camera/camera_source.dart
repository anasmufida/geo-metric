import 'package:flutter/widgets.dart';

import 'camera_failure.dart';

// Satu jepretan yang masih berupa berkas sementara.
class CapturedImage {
  // Semua data wajib dikirim.
  const CapturedImage({
    required this.path,
    required this.requestedAt,
    required this.completedAt,
  });

  // Letak berkas JPEG sementara.
  final String path;

  // Waktu perintah memotret dikirim. Bukan waktu cahaya ditangkap sensor.
  final DateTime requestedAt;

  // Waktu berkas selesai ditulis.
  final DateTime completedAt;
}

// Kontrak kamera. Fitur memakai kontrak ini, bukan plugin.
abstract interface class CameraSource {
  // Membuka kamera belakang. Sistem bisa menampilkan dialog izin.
  // Kegagalan dilempar sebagai CameraFailure.
  Future<CameraSession> open();

  // Membuang berkas sementara. Berkas yang sudah tidak ada dianggap selesai.
  Future<void> discard(CapturedImage image);
}

// Kamera yang sedang menyala. Harus ditutup oleh yang membukanya.
abstract interface class CameraSession {
  // Pratinjau dengan perbandingan sisi asli kamera.
  Widget buildPreview();

  // Mengirim galat yang terjadi setelah kamera menyala.
  Stream<CameraFailure> get failures;

  // Mengambil satu foto. Kegagalan dilempar sebagai CameraFailure.
  Future<CapturedImage> capture();

  // Mematikan kamera. Aman dipanggil lebih dari sekali.
  Future<void> close();
}
