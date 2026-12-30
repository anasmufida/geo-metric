import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/camera/camera_failure.dart';
import '../../../../core/platform/camera/camera_source.dart';
import '../../../../core/platform/location/location_failure.dart';
import '../../../../core/platform/photo_image/photo_stamper.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../domain/models/new_photo.dart';
import '../../domain/models/photo_failure.dart';
import '../../domain/models/photo_id.dart';
import '../../domain/models/photo_method.dart';
import '../../domain/repositories/photo_repository.dart';
import '../geotag_text.dart';
import 'aim_provider.dart';
import 'geotag_location_provider.dart';
import 'photo_capture_state.dart';
import 'photo_providers.dart';

// Sesi kamera. Dibuang saat layar kamera ditutup.
final photoCaptureProvider =
    NotifierProvider.autoDispose<PhotoCapture, PhotoCaptureState>(
      PhotoCapture.new,
    );

// Foto yang sudah diambil tetapi belum pasti tersimpan.
typedef _Pending = ({NewPhoto photo, CapturedImage image});

// Pemilik kamera dan urutan pengerjaan setiap foto.
class PhotoCapture extends Notifier<PhotoCaptureState> {
  // Alat dibaca sekali, supaya tetap bisa dipakai setelah layar ditutup.
  late CameraSource _source;
  late PhotoStamper _stamper;
  late PhotoRepository _repository;
  late GeotagLocation _location;
  late Aim _aim;

  // Letak yang dicatat oleh sesi ini.
  var _method = PhotoMethod.direct;

  // Nomor pembukaan kamera. Hasil dari nomor lama langsung ditutup.
  var _opening = 0;

  // Kamera yang sedang menyala dan pemantau galatnya.
  CameraSession? _session;
  StreamSubscription<CameraFailure>? _failures;

  // Foto yang menunggu dicoba lagi.
  _Pending? _pending;

  // Tanda pengguna dikirim ke pengaturan HP dari layar ini.
  var _visitedSettings = false;

  // Tanda layar sudah ditutup.
  var _isDisposed = false;

  // Kamera belum menyala saat dibuat.
  @override
  PhotoCaptureState build() {
    _source = ref.read(cameraSourceProvider);
    _stamper = ref.read(photoStamperProvider);
    _repository = ref.read(photoRepositoryProvider);
    _location = ref.watch(geotagLocationProvider.notifier);
    _aim = ref.watch(aimProvider.notifier);
    // Kamera tidak dibiarkan menyala jika arahnya tidak bisa dibaca lagi.
    ref.listen(aimProvider.select((aim) => aim.failure), (_, failure) {
      if (failure != null) unawaited(pause());
    });
    ref.onDispose(() {
      _isDisposed = true;
      unawaited(_closeCamera());
      // Foto yang belum tersimpan tidak ditinggalkan di folder sementara.
      if (_pending case final pending?) unawaited(_discard(pending));
    });
    return const PhotoCaptureState();
  }

  // Menyalakan GPS lalu kamera. Dialog izinnya tampil bergantian.
  // Tanpa method, letak yang dicatat sama dengan sebelumnya.
  Future<void> open({bool mayAsk = true, PhotoMethod? method}) async {
    final opening = ++_opening;
    _method = method ?? _method;
    state = state.withCamera(const CameraOpening());
    if (_method == PhotoMethod.offset) {
      // Sensor diperiksa lebih dulu, sebelum meminta izin apa pun.
      final isReady = await _aim.start();
      if (!isReady || !_isCurrent(opening)) return;
    } else {
      _aim.stop();
    }
    await _location.start(mayAsk: mayAsk);
    if (!_isCurrent(opening)) return;
    await _closeCamera();
    if (!_isCurrent(opening)) return;
    try {
      final session = await _source.open();
      if (!_isCurrent(opening)) {
        // Layar ditutup selama kamera menyala, jadi matikan lagi.
        await session.close();
        return;
      }
      _session = session;
      _failures = session.failures.listen(_lost);
      state = state.withCamera(CameraReady(session));
    } on CameraFailure catch (failure) {
      if (_isCurrent(opening)) _fail(failure);
    }
  }

  // Mematikan kamera dan GPS saat aplikasi tidak terlihat.
  Future<void> pause() async {
    _opening++;
    _location.stop();
    // Alasan sensor gagal tetap ditampilkan.
    if (ref.read(aimProvider).failure == null) _aim.stop();
    // Pesan izin ditahan, supaya dialognya tidak muncul lagi tanpa diminta.
    if (!_isDenied) state = state.withCamera(const CameraClosed());
    await _closeCamera();
  }

  // Menyalakan lagi setelah aplikasi terlihat.
  Future<void> resume() async {
    if (_isDenied && !_visitedSettings) return;
    _visitedSettings = false;
    await open(mayAsk: false);
  }

  // Membuka pengaturan HP. Izin diperiksa lagi setelah pengguna kembali.
  Future<void> openSettings({bool isLocationService = false}) async {
    final source = ref.read(locationSourceProvider);
    _visitedSettings = true;
    try {
      await (isLocationService
          ? source.openLocationSettings()
          : source.openAppSettings());
    } on LocationFailure {
      // Halaman tetap menampilkan masalah yang sama.
      _visitedSettings = false;
    }
  }

  // Tanda kamera ditolak pengguna.
  bool get _isDenied => switch (state.camera) {
    CameraFailed(:final failure) => failure.needsSettings,
    _ => false,
  };

  // Mengambil satu foto. Tekanan berulang diabaikan sampai selesai.
  Future<void> shoot() async {
    final camera = state.camera;
    if (state.step != CaptureStep.idle || camera is! CameraReady) return;
    // Posisi dikunci sebelum memotret, jadi foto tanpa posisi tidak pernah ada.
    // Arah, sudut, tinggi, dan hasil hitungnya dikunci pada saat yang sama.
    final isOffset = _method == PhotoMethod.offset;
    final aimed = isOffset ? _aim.freeze() : null;
    final fix = _location.lock();
    if (fix == null) {
      state = state.withStep(
        CaptureStep.idle,
        failure: PhotoFailure.noPosition,
      );
      return;
    }
    if (aimed != null && !aimed.canCapture) {
      state = state.withStep(
        CaptureStep.idle,
        failure: PhotoFailure.aimNotReady,
      );
      return;
    }
    state = state.withStep(CaptureStep.capturing);
    final CapturedImage image;
    try {
      image = await camera.session.capture();
    } on CameraFailure {
      _update(CaptureStep.idle, failure: PhotoFailure.captureFailed);
      return;
    }
    final offset = aimed?.offset;
    // Foto yang bidikannya bergeser dibuang, bukan dihitung ulang.
    if (offset != null &&
        (_isDisposed ||
            !_aim.heldStill(offset, requestedAt: image.requestedAt))) {
      _update(CaptureStep.idle, failure: PhotoFailure.aimMoved);
      await _source.discard(image);
      return;
    }
    _pending = (
      photo: NewPhoto(
        id: newPhotoId(),
        fix: fix,
        capturedAt: image.requestedAt,
        estimate: offset == null
            ? null
            : (target: aimed!.target!, offset: offset),
      ),
      image: image,
    );
    await _finish();
  }

  // Menyimpan ulang foto yang sama, dengan identitas dan posisi yang sama.
  Future<void> retry() async {
    if (state.step == CaptureStep.unsaved) await _finish();
  }

  // Membuang foto yang belum tersimpan.
  Future<void> discard() async {
    final pending = _pending;
    if (state.step != CaptureStep.unsaved || pending == null) return;
    _pending = null;
    state = state.withStep(CaptureStep.idle);
    await _discard(pending);
  }

  // Mencetak keterangan, menyimpan, lalu menambah hitungan.
  Future<void> _finish() async {
    final pending = _pending!;
    try {
      _update(CaptureStep.processing);
      final stamped = await _stamper.stamp(
        pending.image.path,
        stampLines(pending.photo),
      );
      _update(CaptureStep.saving);
      await _repository.save(
        pending.photo,
        PhotoImage(
          bytes: stamped.bytes,
          width: stamped.width,
          height: stamped.height,
        ),
      );
    } on StampFailure {
      _keepPending(PhotoFailure.invalidImage);
      return;
    } on PhotoFailure catch (failure) {
      _keepPending(failure);
      return;
    }
    // Hitungan baru naik setelah berkas dan data dipastikan ada.
    _pending = null;
    if (!_isDisposed) {
      state = state.withStep(
        CaptureStep.idle,
        savedCount: state.savedCount + 1,
        lastSavedId: pending.photo.id,
      );
    }
    await _discard(pending);
  }

  // Menahan foto supaya bisa dicoba lagi. Dibuang jika layar sudah ditutup.
  void _keepPending(PhotoFailure failure) {
    final pending = _pending;
    if (_isDisposed && pending != null) {
      _pending = null;
      unawaited(_discard(pending));
      return;
    }
    _update(CaptureStep.unsaved, failure: failure);
  }

  // Mengganti tahap, kecuali layar sudah ditutup.
  void _update(CaptureStep step, {PhotoFailure? failure}) {
    if (!_isDisposed) state = state.withStep(step, failure: failure);
  }

  // Kamera direbut aplikasi lain atau diputus sistem.
  void _lost(CameraFailure failure) {
    if (_isDisposed) return;
    _fail(failure);
    unawaited(_closeCamera());
  }

  // Mencatat kegagalan kamera. GPS tidak dibiarkan menyala tanpa kamera.
  void _fail(CameraFailure failure) {
    _location.stop();
    _aim.stop();
    state = state.withCamera(CameraFailed(failure));
  }

  // Tanda pembukaan ini masih yang terbaru.
  bool _isCurrent(int opening) => opening == _opening && !_isDisposed;

  // Matikan kamera yang menyala, jika ada.
  Future<void> _closeCamera() async {
    final session = _session;
    _session = null;
    final failures = _failures;
    _failures = null;
    // Kamera dimatikan tanpa menunggu pemantaunya berhenti.
    unawaited(failures?.cancel());
    await session?.close();
  }

  // Hapus berkas sementara dari kamera.
  Future<void> _discard(_Pending pending) => _source.discard(pending.image);
}
