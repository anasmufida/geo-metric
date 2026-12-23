import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import 'camera_failure.dart';
import 'camera_source.dart';

// Kamera memakai plugin camera.
// Hanya berkas ini yang boleh mengenal tipe milik plugin.
class FlutterCameraSource implements CameraSource {
  // Tidak menyimpan data, jadi bisa const.
  const FlutterCameraSource();

  // Cari kamera belakang, lalu nyalakan tanpa suara.
  @override
  Future<CameraSession> open() => _guard(CameraFailure.platform, () async {
    final cameras = await availableCameras();
    final back = cameras
        .where((camera) => camera.lensDirection == CameraLensDirection.back)
        .firstOrNull;
    if (back == null) throw CameraFailure.unavailable;
    final controller = CameraController(
      back,
      // Ukuran penuh sensor. Ukuran berkas dibatasi saat foto diolah.
      ResolutionPreset.max,
      // Tanpa suara, jadi izin mikrofon tidak diminta.
      enableAudio: false,
    );
    try {
      await controller.initialize();
      // Lampu kilat tidak ada di rancangan, jadi tidak menyala sendiri.
      await controller.setFlashMode(FlashMode.off);
      return _FlutterCameraSession(controller);
    } catch (_) {
      // Jangan tinggalkan kamera menyala setelah gagal.
      await _closeQuietly(controller);
      rethrow;
    }
  });

  // Hapus berkas di folder sementara milik plugin.
  @override
  Future<void> discard(CapturedImage image) async {
    try {
      await File(image.path).delete();
    } on FileSystemException {
      // Sudah terhapus, atau akan dibersihkan sistem.
      return;
    }
  }
}

// Satu kamera yang sedang menyala.
class _FlutterCameraSession implements CameraSession {
  // Mulai memantau galat dari kamera.
  _FlutterCameraSession(this._controller) {
    _controller.addListener(_watch);
  }

  // Batas tunggu satu foto, supaya tombol tidak macet selamanya.
  static const _captureTimeout = Duration(seconds: 15);

  // Pengendali milik plugin.
  final CameraController _controller;

  // Penyalur galat ke pemakai kamera.
  final _failures = StreamController<CameraFailure>.broadcast();

  // Penutupan yang sedang atau sudah berjalan.
  Future<void>? _closing;

  @override
  Stream<CameraFailure> get failures => _failures.stream;

  // Teruskan galat dari sistem, misalnya kamera direbut aplikasi lain.
  void _watch() {
    if (_controller.value.hasError) _failures.add(CameraFailure.interrupted);
  }

  @override
  Widget buildPreview() => CameraPreview(_controller);

  @override
  Future<CapturedImage> capture() => _guard(CameraFailure.capture, () async {
    final requestedAt = DateTime.now();
    final file = await _controller.takePicture().timeout(_captureTimeout);
    return CapturedImage(
      path: file.path,
      requestedAt: requestedAt,
      completedAt: DateTime.now(),
    );
  });

  @override
  Future<void> close() => _closing ??= _close();

  // Lepaskan pemantau dulu, supaya tidak ada galat yang terlambat.
  Future<void> _close() async {
    _controller.removeListener(_watch);
    await _failures.close();
    await _closeQuietly(_controller);
  }
}

// Matikan kamera. Galat saat menutup tidak bisa ditindaklanjuti pengguna.
Future<void> _closeQuietly(CameraController controller) async {
  try {
    await controller.dispose();
  } on Exception {
    return;
  }
}

// Mengubah semua galat plugin menjadi penyebab yang dikenal aplikasi.
Future<T> _guard<T>(CameraFailure other, Future<T> Function() action) async {
  try {
    return await action();
  } on CameraFailure {
    rethrow;
  } on CameraException catch (error) {
    throw switch (error.code) {
      'CameraAccessDenied' => CameraFailure.denied,
      // iOS memakai dua kode ini saat dialog tidak bisa tampil lagi.
      'CameraAccessDeniedWithoutPrompt' ||
      'CameraAccessRestricted' => CameraFailure.deniedForever,
      _ => other,
    };
  } on Exception {
    throw other;
  }
}
