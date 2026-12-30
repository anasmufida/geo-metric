import '../../../../core/platform/camera/camera_failure.dart';
import '../../../../core/platform/camera/camera_source.dart';
import '../../domain/models/photo_failure.dart';

// Keadaan kamera.
sealed class CameraStatus {
  const CameraStatus();
}

// Kamera mati, misalnya saat aplikasi di belakang layar.
class CameraClosed extends CameraStatus {
  const CameraClosed();
}

// Kamera sedang dinyalakan atau menunggu izin.
class CameraOpening extends CameraStatus {
  const CameraOpening();
}

// Kamera menyala.
class CameraReady extends CameraStatus {
  const CameraReady(this.session);

  // Kamera yang sedang dipakai.
  final CameraSession session;
}

// Kamera tidak bisa dipakai.
class CameraFailed extends CameraStatus {
  const CameraFailed(this.failure);

  // Penyebab kegagalan.
  final CameraFailure failure;
}

// Tahap pengerjaan satu foto.
enum CaptureStep {
  // Siap memotret.
  idle,
  // Kamera sedang memotret.
  capturing,
  // Keterangan sedang dicetak ke foto.
  processing,
  // Berkas dan data sedang disimpan.
  saving,
  // Foto sudah diambil, tetapi belum tersimpan.
  unsaved,
}

// Keadaan layar kamera. Keadaan GPS dipegang terpisah.
class PhotoCaptureState {
  const PhotoCaptureState({
    this.camera = const CameraClosed(),
    this.step = CaptureStep.idle,
    this.failure,
    this.savedCount = 0,
    this.lastSavedId,
  });

  // Keadaan kamera.
  final CameraStatus camera;

  // Tahap foto yang sedang dikerjakan.
  final CaptureStep step;

  // Kegagalan foto terakhir. Null jika tidak ada.
  final PhotoFailure? failure;

  // Jumlah foto yang sudah pasti tersimpan di sesi ini.
  final int savedCount;

  // Identitas foto terakhir yang tersimpan di sesi ini. Null jika belum ada.
  final String? lastSavedId;

  // Tanda foto sedang dikerjakan, jadi layar belum boleh ditutup.
  bool get isBusy => switch (step) {
    CaptureStep.idle || CaptureStep.unsaved => false,
    _ => true,
  };

  // Keadaan yang sama dengan kamera berbeda.
  PhotoCaptureState withCamera(CameraStatus camera) => PhotoCaptureState(
    camera: camera,
    step: step,
    failure: failure,
    savedCount: savedCount,
    lastSavedId: lastSavedId,
  );

  // Keadaan yang sama dengan tahap berbeda. Kegagalan lama dihapus.
  PhotoCaptureState withStep(
    CaptureStep step, {
    PhotoFailure? failure,
    int? savedCount,
    String? lastSavedId,
  }) => PhotoCaptureState(
    camera: camera,
    step: step,
    failure: failure,
    savedCount: savedCount ?? this.savedCount,
    lastSavedId: lastSavedId ?? this.lastSavedId,
  );
}
