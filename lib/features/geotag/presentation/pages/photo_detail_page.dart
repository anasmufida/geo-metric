import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/platform/location/location_text.dart';
import '../../../../core/text/date_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_effects.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/buttons/app_chip.dart';
import '../../../../shared/widgets/cards/facts_card.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../../shared/widgets/navigation/app_top_bar.dart';
import '../../../../shared/widgets/sheets/confirm_sheet.dart';
import '../../../../shared/widgets/sheets/name_sheet.dart';
import '../../domain/models/photo_failure.dart';
import '../../domain/models/photo_offset.dart';
import '../../domain/models/photo_point.dart';
import '../geotag_text.dart';
import '../offset_text.dart';
import '../providers/photo_providers.dart';
import '../widgets/photo_image.dart';
import '../widgets/photo_tile.dart';
import 'photo_view_page.dart';

// Halaman satu titik foto. Datanya dibaca dari database, bukan dari foto.
class PhotoDetailPage extends ConsumerStatefulWidget {
  // Semua data wajib dikirim oleh kerangka aplikasi.
  const PhotoDetailPage({
    super.key,
    required this.photoId,
    required this.onOpenMap,
    required this.onCreateParcel,
  });

  // Identitas titik yang dibuka.
  final String photoId;

  // Aksi membuka tab Peta di letak titik ini.
  final ValueChanged<PhotoPoint> onOpenMap;

  // Aksi membuat bidang yang dimulai dari titik ini.
  final ValueChanged<PhotoPoint> onCreateParcel;

  // Membuat tempat menyimpan keadaan penghapusan.
  @override
  ConsumerState<PhotoDetailPage> createState() => _PhotoDetailPageState();
}

class _PhotoDetailPageState extends ConsumerState<PhotoDetailPage> {
  // Foto paling tinggi memakai bagian layar ini.
  static const _maxPhotoShare = 0.5;

  // Titik yang sedang dihapus. Tetap tampil sampai halaman tertutup.
  PhotoPoint? _deleting;

  // Kegagalan menghapus. Null jika belum ada.
  PhotoFailure? _failure;

  // Meminta nama baru lalu menyimpannya.
  Future<void> _rename(PhotoPoint photo) async {
    final repository = ref.read(photoRepositoryProvider);
    setState(() => _failure = null);
    await NameSheet.show(
      context,
      title: 'Ubah nama titik foto',
      description: 'Foto dan koordinatnya tidak ikut berubah.',
      fieldLabel: 'Nama titik foto',
      submitLabel: 'Simpan nama',
      initialName: photo.name,
      onSubmit: (name) async {
        try {
          await repository.rename(photo.id, name);
          return null;
        } on PhotoFailure catch (failure) {
          return (
            message: photoFailureText(failure),
            isInput: failure == PhotoFailure.emptyName,
          );
        }
      },
    );
  }

  // Menghapus setelah disetujui, lalu menutup halaman.
  Future<void> _delete(PhotoPoint photo) async {
    final repository = ref.read(photoRepositoryProvider);
    final isAccepted = await ConfirmSheet.show(
      context: context,
      title: 'Hapus titik foto?',
      description:
          'Foto dan datanya hilang dari HP ini dan tidak bisa dikembalikan. '
          'Batas bidang tidak berubah, tetapi foto ini keluar dari '
          'dokumentasinya.',
      confirmLabel: 'Hapus titik foto',
      isDestructive: true,
      child: PhotoTile(photo: photo),
    );
    if (!isAccepted || !mounted) return;
    setState(() {
      _deleting = photo;
      _failure = null;
    });
    try {
      await repository.delete(photo.id);
      if (mounted) Navigator.of(context).pop();
    } on PhotoFailure catch (failure) {
      // Data masih ada, jadi halaman kembali seperti semula.
      if (!mounted) return;
      setState(() {
        _deleting = null;
        _failure = failure;
      });
    }
  }

  // Membuka foto selebar layar.
  void _openPhoto(PhotoPoint photo) {
    final duration = AppMotion.dissolveOf(context);
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        transitionsBuilder: (_, animation, _, page) =>
            FadeTransition(opacity: animation, child: page),
        pageBuilder: (_, _, _) =>
            PhotoViewPage(fileName: photo.fileName, name: photo.name),
      ),
    );
  }

  // Memilih isi halaman sesuai keadaan data.
  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(photoPointProvider(widget.photoId));
    final photo = _deleting ?? (saved.hasError ? null : saved.value);
    return PopScope(
      // Tunggu kepastian dari penyimpanan sebelum halaman ditutup.
      canPop: _deleting == null,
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s16,
              children: [
                AppTopBar(
                  title: photo?.name ?? 'Titik foto',
                  onBack: _deleting == null
                      ? () => Navigator.of(context).pop()
                      : null,
                ),
                if (photo == null)
                  Expanded(child: _message(saved))
                else ...[
                  Expanded(child: _detail(photo)),
                  AppButton(
                    label: 'Buat Bidang dari Titik Ini',
                    onPressed: _deleting == null
                        ? () => widget.onCreateParcel(photo)
                        : null,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Menyusun pesan saat titik belum atau tidak bisa ditampilkan.
  Widget _message(AsyncValue<PhotoPoint?> saved) => switch (saved) {
    AsyncError(:final error) => ErrorState(
      title: 'Titik foto belum bisa dibuka',
      description: photoFailureText(
        error is PhotoFailure ? error : PhotoFailure.storageUnavailable,
      ),
      primaryAction: AppButton(
        label: 'Coba lagi',
        onPressed: () => reopenPhotos(ref),
      ),
    ),
    AsyncData() => ErrorState(
      title: 'Titik foto tidak ditemukan',
      description: photoFailureText(PhotoFailure.notFound),
      primaryAction: AppButton(
        label: 'Kembali',
        onPressed: () => Navigator.of(context).pop(),
      ),
    ),
    _ => const LoadingState(title: 'Membuka titik foto'),
  };

  // Menyusun foto, tindakan, dan keterangan yang bisa digulir.
  Widget _detail(PhotoPoint photo) {
    final canAct = _deleting == null;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          _photo(photo),
          if (_failure case final failure?)
            StatusBanner(
              tone: StatusTone.error,
              message: photoFailureText(failure),
            ),
          Row(
            spacing: AppSpacing.s12,
            children: [
              Expanded(
                child: AppChip(
                  label: 'Ubah nama',
                  icon: AppIcons.penLinear,
                  onTap: canAct ? () => _rename(photo) : null,
                ),
              ),
              Expanded(
                child: AppChip(
                  label: 'Hapus',
                  icon: AppIcons.trashBinMinimalisticLinear,
                  isDanger: true,
                  onTap: canAct ? () => _delete(photo) : null,
                ),
              ),
            ],
          ),
          AppChip(
            label: 'Lihat pada peta',
            icon: AppIcons.mapLinear,
            onTap: canAct ? () => widget.onOpenMap(photo) : null,
          ),
          FactsCard(
            rows: [
              ('Lintang', photo.position.latitude.toStringAsFixed(6)),
              ('Bujur', photo.position.longitude.toStringAsFixed(6)),
              if (photo.offset == null)
                ('Akurasi', accuracyText(photo.accuracy)),
              ('Sumber', photoMethodText(photo.method)),
              ('Difoto', dateText(photo.capturedAt)),
              ('Posisi diukur', lagText(photo.fixLag)),
            ],
          ),
          if (photo.offset case final offset?) _offsetFacts(photo, offset),
          Text(
            photo.offset == null
                ? 'Posisi HP saat memotret, bukan posisi objek.'
                : 'Estimasi posisi objek di tanah datar, belum diuji di '
                      'lapangan. Galat bidikan menambah ketidakpastian GPS.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  // Menyusun cara letak objek diperkirakan, menurut catatan saat memotret.
  Widget _offsetFacts(PhotoPoint photo, PhotoOffset offset) => FactsCard(
    rows: [
      ('Posisi perangkat', positionText(offset.device)),
      ('Akurasi GPS perangkat', accuracyText(photo.accuracy)),
      ('Jarak estimasi', distanceText(offset.distance)),
      ('Arah', headingText(offset.trueHeading)),
      (
        'Tinggi dan sudut',
        '${heightText(offset.height)} · ${angleText(-offset.depression)}',
      ),
      ('Kompas', compassQualityText(offset.quality)),
      if (offset.hasWarning) ('Catatan', 'Diambil dengan peringatan'),
    ],
  );

  // Menyusun foto utuh. Menekannya membuka foto selebar layar.
  Widget _photo(PhotoPoint photo) => LayoutBuilder(
    builder: (context, constraints) {
      final ratio = photo.width / photo.height;
      final height = min(
        constraints.maxWidth / ratio,
        MediaQuery.sizeOf(context).height * _maxPhotoShare,
      );
      return Center(
        child: Semantics(
          button: true,
          image: true,
          label: 'Foto ${photo.name}',
          onTapHint: 'perbesar foto',
          child: GestureDetector(
            onTap: () => _openPhoto(photo),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.mapPage),
              child: SizedBox(
                width: height * ratio,
                height: height,
                child: SavedPhotoImage(
                  fileName: photo.fileName,
                  decodeSide: max(height, height * ratio),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
