import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/text/date_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/buttons/app_chip.dart';
import '../../../../shared/widgets/cards/facts_card.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../../shared/widgets/map/map_panel.dart';
import '../../domain/models/parcel.dart';
import '../../domain/models/parcel_failure.dart';
import '../draft_text.dart';
import '../parcel_text.dart';
import 'metrics_card.dart';

// Panel di bawah peta Detail: tindakan, ukuran, dan keterangan.
class ParcelDetailPanel extends StatelessWidget {
  // Semua data wajib dikirim oleh halaman.
  const ParcelDetailPanel({
    super.key,
    required this.parcel,
    required this.isJustSaved,
    required this.failure,
    required this.onRename,
    required this.onDelete,
    required this.onOpenReport,
    required this.onExport,
    required this.photoCount,
    this.estimateCount = 0,
    required this.documentation,
    this.sources,
  });

  // Bidang yang ditampilkan.
  final ParcelSummary parcel;

  // Tanda bidang baru saja disimpan.
  final bool isJustSaved;

  // Kegagalan tindakan terakhir. Null jika tidak ada.
  final ParcelFailure? failure;

  // Semua aksi bernilai null selama bidang sedang dihapus.
  final VoidCallback? onRename;
  final VoidCallback? onDelete;
  final VoidCallback? onOpenReport;
  final VoidCallback? onExport;

  // Jumlah sudut yang letaknya disalin dari foto.
  final int photoCount;

  // Bagian dari jumlah di atas yang letaknya estimasi objek.
  final int estimateCount;

  // Daftar foto dokumentasi. Bukan bagian dari jumlah titik.
  final Widget documentation;

  // Daftar asal titik. Null jika semua titiknya ditandai di peta.
  final Widget? sources;

  // Menyusun panel.
  @override
  Widget build(BuildContext context) {
    final measurement = parcel.measurement;
    return MapPanel(
      title: parcel.name,
      children: [
        if (failure case final failure?)
          StatusBanner(
            tone: StatusTone.error,
            message: parcelFailureText(failure),
          )
        else if (isJustSaved)
          const StatusBanner(
            tone: StatusTone.success,
            message: 'Bidang tersimpan di HP ini.',
          ),
        Row(
          spacing: AppSpacing.s12,
          children: [
            Expanded(
              child: AppChip(
                label: 'Ubah nama',
                icon: AppIcons.penLinear,
                onTap: onRename,
              ),
            ),
            Expanded(
              child: AppChip(
                label: 'Hapus',
                icon: AppIcons.trashBinMinimalisticLinear,
                isDanger: true,
                onTap: onDelete,
              ),
            ),
          ],
        ),
        MetricsCard.saved(parcel),
        FactsCard(
          rows: [
            (hectareText(measurement.area), methodText(parcel.method)),
            (
              'TM-3 ${measurement.zone.code}',
              precisionText(
                parcel.method,
                vertexCount: parcel.vertexCount,
                photoCount: photoCount,
                estimateCount: estimateCount,
              ),
            ),
            ('Disimpan', dateText(parcel.createdAt)),
          ],
        ),
        AppChip(
          label: 'Lihat laporan',
          icon: AppIcons.documentTextLinear,
          onTap: onOpenReport,
        ),
        documentation,
        ?sources,
        // Angka lama tetap ditampilkan, tetapi asalnya disebutkan.
        if (!measurement.isCurrent)
          const StatusBanner(
            tone: StatusTone.info,
            message: 'Diukur dengan versi rumus lain. Angkanya tidak diubah.',
          ),
        Text(
          estimateText(
            parcel.method,
            photoCount: photoCount,
            estimateCount: estimateCount,
          ),
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
        ),
        AppButton(label: 'Ekspor & Bagikan', onPressed: onExport),
      ],
    );
  }
}
