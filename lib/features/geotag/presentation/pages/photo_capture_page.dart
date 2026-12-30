import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/platform/camera/camera_failure.dart';
import '../../../../core/platform/location/location_failure.dart';
import '../../../../core/platform/location/location_text.dart';
import '../../../../core/platform/orientation/orientation_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_effects.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/buttons/app_chip.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../../shared/widgets/navigation/app_top_bar.dart';
import '../../../../shared/widgets/sheets/confirm_sheet.dart';
import '../../domain/models/photo_failure.dart';
import '../../domain/models/photo_method.dart';
import '../geotag_text.dart';
import '../offset_text.dart';
import '../providers/aim_provider.dart';
import '../providers/geotag_location_provider.dart';
import '../providers/photo_capture_provider.dart';
import '../providers/photo_capture_state.dart';
import '../providers/photo_providers.dart';
import '../widgets/aim_crosshair.dart';
import '../widgets/aim_panel.dart';
import '../widgets/aim_readout.dart';
import '../widgets/capture_readout.dart';
import '../widgets/shutter_button.dart';

// Layar kamera. Setiap jepretan menjadi satu titik foto.
class PhotoCapturePage extends ConsumerStatefulWidget {
  // Aksi wajib dikirim oleh kerangka aplikasi.
  const PhotoCapturePage({
    super.key,
    required this.method,
    required this.onOpenPhotos,
    required this.onOpenPhoto,
    required this.onCreateParcel,
  });

  // Letak yang dicatat saat layar dibuka.
  final PhotoMethod method;

  // Aksi membuka daftar titik foto.
  final VoidCallback onOpenPhotos;

  // Aksi membuka satu titik foto. Selesai saat halamannya ditutup.
  final Future<void> Function(String id) onOpenPhoto;

  // Aksi membuat bidang dari titik foto yang tersimpan.
  final VoidCallback onCreateParcel;

  // Membuat tempat menyimpan pemantau aplikasi.
  @override
  ConsumerState<PhotoCapturePage> createState() => _PhotoCapturePageState();
}

class _PhotoCapturePageState extends ConsumerState<PhotoCapturePage> {
  // Jarak panel posisi ke tepi pratinjau.
  static const _readoutInset = 12.0;

  // Pesan Estimasi Objek paling tinggi memakai bagian layar ini.
  static const _maxMessagesShare = 0.45;

  // Banyaknya titik foto paling sedikit untuk membentuk bidang.
  static const _minCorners = 3;

  // Letak yang dicatat sekarang. Bisa berganti jika sensornya tidak ada.
  late var _method = widget.method;

  // Tanda halaman hasil sedang terbuka di atas layar ini.
  var _isShowingSaved = false;

  // Pemantau aplikasi masuk ke belakang layar dan kembali.
  late final AppLifecycleListener _lifecycle;

  // Kamera dan GPS menyala setelah layar tampil.
  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _capture.pause(),
      onShow: () {
        // Kamera tidak menyala di belakang halaman hasil.
        if (!_isShowingSaved) _capture.resume();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _capture.open(method: _method);
    });
  }

  // Lepaskan pemantau. Kamera ditutup oleh pemiliknya.
  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  // Pemilik sesi kamera.
  PhotoCapture get _capture => ref.read(photoCaptureProvider.notifier);

  // Menutup layar. Foto yang belum tersimpan ditanyakan dulu.
  Future<void> _leave(VoidCallback next) async {
    final state = ref.read(photoCaptureProvider);
    // Tunggu foto yang sedang disimpan.
    if (state.isBusy) return;
    if (state.step == CaptureStep.unsaved) {
      final isAccepted = await ConfirmSheet.show(
        context: context,
        title: 'Buang foto ini?',
        description:
            'Foto terakhir belum tersimpan dan tidak bisa dikembalikan. '
            'Foto lain tetap aman.',
        confirmLabel: 'Buang foto',
        isDestructive: true,
      );
      if (!isAccepted || !mounted) return;
      await _capture.discard();
      if (!mounted) return;
    }
    next();
  }

  // Tanda letak yang dicatat adalah perkiraan letak objek.
  bool get _isOffset => _method == PhotoMethod.offset;

  // Beralih mencatat posisi HP, misalnya karena HP tidak punya kompas.
  void _useDirect() {
    setState(() => _method = PhotoMethod.direct);
    _capture.open(method: PhotoMethod.direct);
  }

  // Membuka hasil foto terakhir. Kamera dan sensor mati sementara.
  Future<void> _openSaved(String id) async {
    _isShowingSaved = true;
    await _capture.pause();
    if (!mounted) return;
    await widget.onOpenPhoto(id);
    _isShowingSaved = false;
    // Layar ini bisa ikut ditutup dari halaman hasil.
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) {
      await _capture.resume();
    }
  }

  // Kembali ke halaman sebelumnya.
  void _close() => _leave(() => Navigator.of(context).pop());

  // Menyusun layar.
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(photoCaptureProvider);
    final location = ref.watch(geotagLocationProvider);
    final sensorFailure = _isOffset
        ? ref.watch(aimProvider.select((aim) => aim.failure))
        : null;
    // Hanya disusun ulang saat boleh atau tidaknya berganti.
    final isAimReady =
        !_isOffset ||
        ref.watch(offsetAssessmentProvider.select((now) => now.canCapture));
    return PopScope(
      canPop: state.step == CaptureStep.idle,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.screen),
          child: SafeArea(
            minimum: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s24,
              AppSpacing.s16,
              AppSpacing.s20,
            ),
            child: Column(
              spacing: AppSpacing.s16,
              children: [
                AppTopBar(
                  title: _isOffset ? 'Estimasi Objek' : 'Foto Geotag',
                  onBack: state.isBusy ? null : _close,
                ),
                Expanded(
                  child: switch (state.camera) {
                    _ when sensorFailure != null => _sensorError(sensorFailure),
                    CameraFailed(:final failure) => _cameraError(failure),
                    _ => LayoutBuilder(
                      builder: (_, constraints) => _content(
                        state,
                        location,
                        isWide: constraints.maxWidth > constraints.maxHeight,
                        height: constraints.maxHeight,
                        isAimReady: isAimReady,
                      ),
                    ),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Menyusun pratinjau, pesan, dan tombol. Layar mendatar memakai dua kolom.
  Widget _content(
    PhotoCaptureState state,
    GeotagLocationState location, {
    required bool isWide,
    required double height,
    required bool isAimReady,
  }) {
    final preview = Expanded(child: _preview(state.camera, location));
    final messages = _messages(state, location);
    if (isWide) {
      return Row(
        spacing: AppSpacing.s16,
        children: [
          preview,
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: SingleChildScrollView(child: messages)),
                _controls(state, location, isAimReady: isAimReady),
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      spacing: AppSpacing.s16,
      children: [
        preview,
        if (_isOffset)
          // Pesan panjang digulir, supaya pratinjaunya tidak hilang.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: height * _maxMessagesShare),
            child: SingleChildScrollView(child: messages),
          )
        else
          messages,
        _controls(state, location, isAimReady: isAimReady),
      ],
    );
  }

  // Menyusun pratinjau utuh, tanpa bagian yang terpotong.
  Widget _preview(CameraStatus camera, GeotagLocationState location) {
    if (camera is! CameraReady) {
      return const LoadingState(title: 'Menyiapkan kamera');
    }
    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.mapPage),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Semantics(
              label: 'Pratinjau kamera',
              child: camera.session.buildPreview(),
            ),
            if (_isOffset) ...[
              const AimCrosshair(),
              const Positioned(
                left: _readoutInset,
                right: _readoutInset,
                top: _readoutInset,
                child: AimReadout(),
              ),
            ] else
              Positioned(
                left: _readoutInset,
                right: _readoutInset,
                bottom: _readoutInset,
                child: CaptureReadout(location: location),
              ),
          ],
        ),
      ),
    );
  }

  // Menyusun pesan di bawah pratinjau, dari yang paling mendesak.
  Widget _messages(PhotoCaptureState state, GeotagLocationState location) {
    final failure = state.failure;
    final isUnsaved = state.step == CaptureStep.unsaved;
    // Izin dan layanan lokasi lebih mendesak daripada mutu bidikan.
    final locationNotice = failure == null ? _locationNotice(location) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        if (failure != null)
          StatusBanner(
            tone: isUnsaved ? StatusTone.error : StatusTone.warning,
            message: photoFailureText(failure),
          )
        else
          ?locationNotice,
        if (_isOffset && !isUnsaved) ...[
          if (locationNotice == null)
            AimNotice(onOpenSettings: _capture.openSettings),
          LensHeightRow(isEnabled: !state.isBusy),
        ],
        if (isUnsaved)
          Row(
            spacing: AppSpacing.s12,
            children: [
              Expanded(
                child: AppButton(
                  label: 'Buang foto',
                  variant: AppButtonVariant.secondary,
                  onPressed: _capture.discard,
                ),
              ),
              // Foto yang rusak akan gagal lagi, jadi tidak ditawarkan.
              if (failure != PhotoFailure.invalidImage)
                Expanded(
                  child: AppButton(
                    label: 'Coba lagi',
                    onPressed: _capture.retry,
                  ),
                ),
            ],
          ),
        if (state.savedCount > 0)
          StatusBanner(
            tone: StatusTone.success,
            message: _isOffset
                ? '${state.savedCount} estimasi tersimpan. Lihat hasil terakhir'
                : '${state.savedCount} foto tersimpan',
            onTap: switch (state.lastSavedId) {
              final id? when _isOffset && state.step == CaptureStep.idle =>
                () => _openSaved(id),
              _ => null,
            },
          ),
        // Titik dari sesi sebelumnya ikut dihitung.
        if (state.savedCount > 0 &&
            ref.watch(
              photoPointsProvider.select(
                (photos) => (photos.value?.length ?? 0) >= _minCorners,
              ),
            ))
          AppChip(
            label: 'Buat Bidang dari titik foto',
            icon: AppIcons.rulerAngularLinear,
            onTap: state.isBusy ? null : () => _leave(widget.onCreateParcel),
          ),
        Text(
          _isOffset
              ? 'Bidik dasar objek di permukaan tanah yang datar. '
                    'Fitur eksperimental, hasilnya berupa estimasi.'
              : state.savedCount == 0
              ? 'Setiap foto tersimpan di posisi HP, bukan posisi objek.'
              : 'Pindah ke titik berikutnya, lalu tekan tombol kamera.',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }

  // Memilih pesan GPS. Null jika posisinya baik atau masih dicari.
  Widget? _locationNotice(GeotagLocationState location) {
    // Estimasi Objek menilai mutu GPS bersama syarat lainnya.
    if (_isOffset && (location.isReady || location.isApproximate)) return null;
    if (location.isApproximate) {
      return StatusBanner(
        tone: StatusTone.warning,
        message: 'Aktifkan lokasi akurat di pengaturan untuk memotret.',
        onTap: _capture.openSettings,
      );
    }
    final failure = location.failure;
    if (failure != null && !location.isReady) {
      return StatusBanner(
        tone: StatusTone.warning,
        message: failureText(failure),
        onTap: () => _fixLocation(failure),
      );
    }
    if (location.fix case final fix? when location.isReady && fix.isWeak) {
      return StatusBanner(
        tone: StatusTone.warning,
        message:
            'Akurasi ${accuracyText(fix.accuracy)}. '
            'Tunggu di tempat terbuka agar lebih teliti.',
      );
    }
    return null;
  }

  // Membuka pengaturan yang sesuai, atau mencari posisi lagi.
  void _fixLocation(LocationFailure failure) {
    if (failure.needsSettings) {
      _capture.openSettings(
        isLocationService: failure == LocationFailure.serviceOff,
      );
    } else {
      ref.read(geotagLocationProvider.notifier).start();
    }
  }

  // Menyusun tombol daftar foto, rana, dan cari posisi.
  Widget _controls(
    PhotoCaptureState state,
    GeotagLocationState location, {
    required bool isAimReady,
  }) {
    final canShoot =
        state.camera is CameraReady &&
        state.step == CaptureStep.idle &&
        location.isReady &&
        isAimReady;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppIconButton(
          icon: AppIcons.galleryLinear,
          semanticLabel: 'Lihat titik foto',
          onPressed: state.isBusy ? null : () => _leave(widget.onOpenPhotos),
        ),
        ShutterButton(
          isBusy: state.isBusy,
          onPressed: canShoot ? _capture.shoot : null,
        ),
        AppIconButton(
          icon: AppIcons.gpsLinear,
          semanticLabel: 'Cari ulang posisi',
          onPressed: state.isBusy
              ? null
              : ref.read(geotagLocationProvider.notifier).start,
        ),
      ],
    );
  }

  // Menyusun penjelasan saat arah HP tidak bisa dibaca.
  // Tidak ada arah pengganti, jadi yang ditawarkan mencatat posisi HP.
  Widget _sensorError(OrientationFailure failure) {
    final (:title, :description) = orientationFailureText(failure);
    return ErrorState(
      title: title,
      description: description,
      primaryAction: AppButton(label: 'Catat posisi HP', onPressed: _useDirect),
      secondaryAction: failure.isUnsupported
          ? null
          : AppButton(
              label: 'Coba lagi',
              variant: AppButtonVariant.text,
              onPressed: _capture.open,
            ),
      child: const StatusBanner(
        tone: StatusTone.info,
        message: 'Peta, bidang, dan laporan tetap bisa dipakai.',
      ),
    );
  }

  // Menyusun penjelasan saat kamera tidak bisa dipakai.
  Widget _cameraError(CameraFailure failure) {
    final (:title, :description) = cameraFailureText(failure);
    return ErrorState(
      title: title,
      description: description,
      primaryAction: failure.needsSettings
          ? AppButton(
              label: 'Buka pengaturan',
              onPressed: _capture.openSettings,
            )
          : AppButton(label: 'Coba lagi', onPressed: _capture.open),
      secondaryAction: AppButton(
        label: 'Lihat titik foto',
        variant: AppButtonVariant.text,
        onPressed: () => _leave(widget.onOpenPhotos),
      ),
      child: const StatusBanner(
        tone: StatusTone.info,
        message: 'Foto yang sudah tersimpan tetap bisa dibuka.',
      ),
    );
  }
}
