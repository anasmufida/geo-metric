import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/text/date_text.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_effects.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../../shared/widgets/navigation/app_tab_bar.dart';
import '../../../../shared/widgets/navigation/app_top_bar.dart';
import '../../../geotag/domain/models/photo_failure.dart';
import '../../../geotag/presentation/geotag_text.dart';
import '../../../geotag/presentation/providers/photo_providers.dart';
import '../../../geotag/presentation/widgets/photo_tile.dart';
import '../../../parcel/domain/models/parcel.dart';
import '../../../parcel/domain/models/parcel_failure.dart';
import '../../../parcel/presentation/draft_text.dart';
import '../../../parcel/presentation/parcel_text.dart';
import '../../../parcel/presentation/providers/parcel_providers.dart';

// Kategori Riwayat, menurut urutan tab.
enum HistoryCategory { photos, parcels }

// Halaman daftar hasil survei yang tersimpan.
class HistoryPage extends ConsumerWidget {
  // Semua data wajib dikirim oleh kerangka aplikasi.
  const HistoryPage({
    super.key,
    required this.category,
    required this.onCategoryChanged,
    required this.onOpenPhoto,
    required this.onOpenParcel,
    required this.onGeotag,
    required this.onOpenMap,
  });

  // Kategori yang sedang tampil.
  final HistoryCategory category;

  // Aksi mengganti kategori.
  final ValueChanged<HistoryCategory> onCategoryChanged;

  // Aksi membuka satu titik foto, dengan identitasnya.
  final ValueChanged<String> onOpenPhoto;

  // Aksi Ambil Foto Geotag.
  final VoidCallback onGeotag;

  // Aksi membuka satu bidang, dengan identitasnya.
  final ValueChanged<String> onOpenParcel;

  // Aksi membuka tab Peta.
  final VoidCallback onOpenMap;

  // Menyusun judul, kategori, dan isinya.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Isi berhenti sebelum navigasi bawah.
    final bottom = MediaQuery.paddingOf(context).bottom + AppSpacing.s8;
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.screen),
      child: SafeArea(
        bottom: false,
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.s24,
          AppSpacing.s16,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppTopBar(title: 'Riwayat survei'),
            const SizedBox(height: AppSpacing.s16),
            AppTabBar(
              tabs: const ['Titik Foto', 'Bidang'],
              selectedIndex: category.index,
              onChanged: (index) =>
                  onCategoryChanged(HistoryCategory.values[index]),
            ),
            const SizedBox(height: AppSpacing.s12),
            Expanded(
              child: switch (category) {
                HistoryCategory.photos => _photoList(ref, bottom),
                HistoryCategory.parcels => _parcelList(ref, bottom),
              },
            ),
          ],
        ),
      ),
    );
  }

  // Menyusun kategori Titik Foto.
  Widget _photoList(WidgetRef ref, double bottom) => _list(
    ref.watch(photoPointsProvider),
    bottom: bottom,
    tile: (photo) => PhotoTile(
      key: ValueKey(photo.id),
      photo: photo,
      onTap: () => onOpenPhoto(photo.id),
    ),
    empty: EmptyState(
      icon: AppIcons.cameraLinear,
      title: 'Belum ada titik foto',
      description: 'Ambil foto geotag untuk mulai memetakan.',
      primaryAction: AppButton(label: 'Ambil Foto Geotag', onPressed: onGeotag),
    ),
    errorText: (error) => photoFailureText(
      error is PhotoFailure ? error : PhotoFailure.storageUnavailable,
    ),
    onRetry: () => reopenPhotos(ref),
  );

  // Menyusun kategori Bidang.
  Widget _parcelList(WidgetRef ref, double bottom) => _list(
    ref.watch(parcelSummariesProvider),
    bottom: bottom,
    tile: _parcelTile,
    empty: EmptyState(
      icon: AppIcons.rulerAngularLinear,
      title: 'Belum ada bidang',
      description: 'Gambar batas bidang di peta.',
      primaryAction: AppButton(label: 'Buka peta', onPressed: onOpenMap),
    ),
    errorText: (error) => parcelFailureText(
      error is ParcelFailure ? error : ParcelFailure.storageUnavailable,
    ),
    onRetry: () => reopenParcels(ref),
  );

  // Memilih isi kategori sesuai keadaan datanya.
  Widget _list<T>(
    AsyncValue<List<T>> saved, {
    required double bottom,
    required Widget Function(T item) tile,
    required Widget empty,
    required String Function(Object error) errorText,
    required VoidCallback onRetry,
  }) {
    if (saved case AsyncData(:final value) when value.isNotEmpty) {
      return ListView.separated(
        padding: EdgeInsets.only(bottom: bottom),
        itemCount: value.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s12),
        // Hanya baris yang terlihat yang disusun.
        itemBuilder: (_, index) => tile(value[index]),
      );
    }
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: switch (saved) {
        AsyncError(:final error) => ErrorState(
          title: 'Riwayat belum bisa dibuka',
          description: errorText(error),
          primaryAction: AppButton(label: 'Coba lagi', onPressed: onRetry),
        ),
        AsyncData() => empty,
        _ => const LoadingState(title: 'Membuka riwayat'),
      },
    );
  }

  // Menyusun satu baris bidang.
  Widget _parcelTile(ParcelSummary parcel) {
    final measurement = parcel.measurement;
    return AppListTile(
      key: ValueKey(parcel.id),
      icon: AppIcons.rulerAngularBoldDuotone,
      title: parcel.name,
      subtitle:
          '${hectareText(measurement.area)}  ·  '
          '${lengthText(measurement.perimeter)}  ·  '
          '${parcel.vertexCount} titik',
      meta: '${methodText(parcel.method)}  ·  ${dateText(parcel.createdAt)}',
      onTap: () => onOpenParcel(parcel.id),
    );
  }
}
