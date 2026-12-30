import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_chip.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../domain/models/polygon_draft.dart';
import '../draft_text.dart';
import 'metrics_card.dart';

// Isi di bawah peta saat menggambar atau menyeret sudut.
class DrawingPanel extends StatelessWidget {
  // Semua data wajib dikirim.
  const DrawingPanel({
    super.key,
    required this.draft,
    required this.deletedOrders,
    required this.onUndo,
  });

  // Draf yang sedang digambar.
  final PolygonDraft draft;

  // Urutan sudut yang foto asalnya dihapus setelah ditempelkan.
  final List<int> deletedOrders;

  // Aksi tombol Urungkan.
  final VoidCallback onUndo;

  // Menyusun pesan, ukuran, tombol, dan petunjuk.
  @override
  Widget build(BuildContext context) {
    final problem = deletedOrders.isEmpty
        ? problemText(draft.check)
        : 'Foto asal titik ${deletedOrders.join(', ')} sudah dihapus. '
              'Geser titiknya, atau tempelkan ke foto lain.';
    final isDragging = draft.edit != null;
    final moved = draft.movedDistance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        // Masalah bentuk lebih penting daripada jarak geseran.
        if (problem != null)
          StatusBanner(tone: StatusTone.error, message: problem)
        else if (isDragging)
          StatusBanner(
            tone: StatusTone.info,
            message: moved == null
                ? 'Pratinjau'
                : 'Titik bergeser ${lengthText(moved)} · Pratinjau',
          ),
        MetricsCard.draft(draft),
        if (draft.canUndo && !isDragging)
          AppChip(
            label: 'Urungkan',
            icon: AppIcons.undoLeftRoundLinear,
            onTap: onUndo,
          ),
        if (problem == null && !isDragging)
          Text(
            draft.vertices.length < 3
                ? 'Ketuk peta sesuai urutan batas lahan, atau geser peta '
                      'lalu tekan tombol di bawah.'
                : 'Geser titik untuk mengubah batas. '
                      'Tekan titik untuk mengisi koordinatnya.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
      ],
    );
  }
}
