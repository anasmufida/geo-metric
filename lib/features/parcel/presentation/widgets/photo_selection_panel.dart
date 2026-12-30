import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_chip.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../domain/models/parcel_method.dart';
import '../../domain/models/polygon_draft.dart';
import '../draft_text.dart';
import 'metrics_card.dart';

// Isi di bawah peta saat memilih titik foto.
class PhotoSelectionPanel extends StatelessWidget {
  // Semua data wajib dikirim.
  const PhotoSelectionPanel({
    super.key,
    required this.draft,
    required this.deletedOrders,
    required this.onUndo,
  });

  // Pilihan sekarang.
  final PolygonDraft draft;

  // Urutan titik yang fotonya dihapus setelah dipilih.
  final List<int> deletedOrders;

  // Aksi tombol Urungkan.
  final VoidCallback onUndo;

  // Menyusun ukuran, status, tombol, dan petunjuk.
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s12,
    children: [
      MetricsCard.draft(draft),
      _status(),
      if (draft.canUndo)
        AppChip(
          label: 'Urungkan',
          icon: AppIcons.undoLeftRoundLinear,
          onTap: onUndo,
        ),
      Text(
        'Ikuti keliling bidang. Ketuk lagi untuk melepas pin.',
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
      ),
    ],
  );

  // Memilih satu pesan yang paling perlu diketahui.
  Widget _status() {
    if (deletedOrders.isNotEmpty) {
      return StatusBanner(
        tone: StatusTone.error,
        message:
            'Foto untuk titik ${deletedOrders.join(', ')} sudah dihapus. '
            'Ketuk pin merah untuk melepasnya.',
      );
    }
    if (problemText(draft.check, method: ParcelMethod.photo)
        case final problem?) {
      return StatusBanner(tone: StatusTone.error, message: problem);
    }
    final missing = 3 - draft.vertices.length;
    return missing > 0
        ? StatusBanner(
            tone: StatusTone.warning,
            message: 'Pilih $missing titik lagi mengikuti batas lahan.',
          )
        : const StatusBanner(
            tone: StatusTone.success,
            message: 'Batas terbentuk',
          );
  }
}
