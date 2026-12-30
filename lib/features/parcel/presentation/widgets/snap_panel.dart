import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_chip.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../geotag/domain/models/photo_failure.dart';
import '../../../geotag/domain/models/photo_method.dart';
import '../../../geotag/domain/models/photo_point.dart';
import '../../../geotag/presentation/geotag_text.dart';
import '../../../geotag/presentation/providers/photo_providers.dart';
import '../../../geotag/presentation/widgets/photo_tile.dart';
import '../../domain/models/polygon_draft.dart';
import '../draft_text.dart';
import 'metrics_card.dart';

// Isi di bawah peta saat memilih titik foto untuk satu sudut.
class SnapPanel extends ConsumerWidget {
  // Semua data wajib dikirim oleh halaman.
  const SnapPanel({
    super.key,
    required this.draft,
    required this.isDeleted,
    required this.usedOrder,
  });

  // Draf dengan pratinjau letak foto.
  final PolygonDraft draft;

  // Tanda foto yang dipilih baru saja dihapus.
  final bool isDeleted;

  // Urutan sudut yang sudah memakai foto terakhir yang ditekan.
  final int? usedOrder;

  // Memilih isi sesuai keadaan titik foto.
  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(photoPointsProvider)) {
        AsyncError(:final error) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s12,
          children: [
            StatusBanner(
              tone: StatusTone.error,
              message:
                  'Titik foto belum bisa dibaca. '
                  '${photoFailureText(_failureOf(error))}',
            ),
            AppChip(label: 'Coba lagi', onTap: () => reopenPhotos(ref)),
          ],
        ),
        AsyncValue(value: final photos?) => _content(context, photos),
        _ => const StatusBanner(
          tone: StatusTone.info,
          message: 'Membuka titik foto',
        ),
      };

  // Kegagalan yang tidak dikenal dianggap penyimpanan tidak bisa dibuka.
  static PhotoFailure _failureOf(Object error) =>
      error is PhotoFailure ? error : PhotoFailure.storageUnavailable;

  // Menyusun foto terpilih, status, ukuran, dan keterangan.
  Widget _content(BuildContext context, List<PhotoPoint> photos) {
    final vertex = draft.vertices.firstWhere(
      (vertex) => vertex.id == draft.edit?.vertexId,
    );
    final chosen = photos
        .where((photo) => photo.id == vertex.photoId)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        if (chosen != null) PhotoTile(photo: chosen),
        _status(
          draft.vertices.indexOf(vertex) + 1,
          hasPhotos: photos.isNotEmpty,
          isChosen: chosen != null,
        ),
        MetricsCard.draft(draft),
        Text(
          chosen?.method == PhotoMethod.offset
              ? 'Estimasi posisi objek, bukan hasil GPS.'
              : 'Posisi HP saat memotret, bukan posisi objek.',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }

  // Memilih satu pesan yang paling perlu diketahui.
  Widget _status(int order, {required bool hasPhotos, required bool isChosen}) {
    if (isDeleted) {
      return const StatusBanner(
        tone: StatusTone.error,
        message: 'Foto yang dipilih sudah dihapus. Pilih foto lain.',
      );
    }
    if (!hasPhotos) {
      return const StatusBanner(
        tone: StatusTone.warning,
        message:
            'Belum ada titik foto. Ambil Foto Geotag dari Beranda atau Peta.',
      );
    }
    if (usedOrder case final used?) {
      return StatusBanner(
        tone: StatusTone.warning,
        message: 'Foto itu sudah dipakai titik $used. Pilih foto lain.',
      );
    }
    if (!isChosen) {
      return StatusBanner(
        tone: StatusTone.info,
        message: 'Ketuk penanda foto di peta untuk titik $order.',
      );
    }
    if (problemText(draft.check) case final problem?) {
      return StatusBanner(tone: StatusTone.error, message: problem);
    }
    return StatusBanner(tone: StatusTone.success, message: _movedText(order));
  }

  // Keterangan letak foto dan jaraknya dari letak semula.
  String _movedText(int order) {
    final moved = draft.movedDistance;
    return moved == null
        ? 'Titik $order · Koordinat foto tersedia'
        : 'Titik $order · Bergeser ${lengthText(moved)}';
  }
}
