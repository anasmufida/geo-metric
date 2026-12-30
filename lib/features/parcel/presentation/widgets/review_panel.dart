import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_chip.dart';
import '../../../../shared/widgets/cards/facts_card.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../domain/models/draft_check.dart';
import '../../domain/models/parcel_method.dart';
import '../../domain/models/polygon_draft.dart';
import '../draft_text.dart';
import '../parcel_text.dart';
import 'documentation_field.dart';
import 'metrics_card.dart';

// Isi di bawah peta saat meninjau draf yang sudah sah.
class ReviewPanel extends StatelessWidget {
  // Semua data wajib dikirim oleh halaman.
  const ReviewPanel({
    super.key,
    required this.method,
    required this.draft,
    required this.measured,
    required this.onContinue,
    required this.onDiscard,
  });

  // Cara bidang dibuat, menentukan tulisan tombol dan keterangan.
  final ParcelMethod method;

  // Draf yang ditinjau.
  final PolygonDraft draft;

  // Hasil ukur draf itu.
  final DraftMeasured measured;

  // Aksi kembali mengubah draf.
  final VoidCallback onContinue;

  // Aksi membuang draf.
  final VoidCallback onDiscard;

  // Menyusun status, ukuran, keterangan, foto, dan tombol buang.
  @override
  Widget build(BuildContext context) {
    final (continueLabel, discardLabel) = switch (method) {
      ParcelMethod.manual => ('Lanjut menggambar', 'Buang gambar'),
      ParcelMethod.photo => ('Lanjut memilih', 'Buang pilihan'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        const StatusBanner(
          tone: StatusTone.warning,
          message: 'Draf ini belum tersimpan dan hilang jika ditutup.',
        ),
        MetricsCard.draft(draft, showHectares: false),
        FactsCard(
          rows: [
            (hectareText(measured.area), methodText(method)),
            (
              'TM-3 ${measured.zone.code}',
              precisionText(
                method,
                vertexCount: draft.vertices.length,
                photoCount: draft.photoCount,
                estimateCount: draft.estimateCount,
              ),
            ),
          ],
        ),
        DocumentationField(method: method),
        if (measured.crossesBoundary)
          StatusBanner(
            tone: StatusTone.info,
            message:
                'Bidang melintasi batas zona. '
                'Semua titik dihitung di zona ${measured.zone.code}.',
          ),
        Text(
          estimateText(
            method,
            photoCount: draft.photoCount,
            estimateCount: draft.estimateCount,
          ),
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
        ),
        AppChip(label: continueLabel, onTap: onContinue),
        AppChip(
          label: discardLabel,
          icon: AppIcons.trashBinMinimalisticLinear,
          isDanger: true,
          onTap: onDiscard,
        ),
      ],
    );
  }
}
