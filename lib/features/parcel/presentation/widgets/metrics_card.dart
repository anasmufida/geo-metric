import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../domain/models/draft_check.dart';
import '../../domain/models/parcel.dart';
import '../../domain/models/polygon_draft.dart';
import '../draft_text.dart';

// Kartu luas, keliling, dan jumlah titik.
class MetricsCard extends StatelessWidget {
  // Angka draf, dihitung dari bentuk yang sedang tampil.
  MetricsCard.draft(PolygonDraft draft, {super.key, this.showHectares = true})
    : area = _measured(draft)?.area,
      perimeter = _measured(draft)?.perimeter,
      vertexCount = draft.vertices.length,
      isPreview = draft.edit != null;

  // Memakai ukuran yang sudah jadi, misalnya dari laporan.
  const MetricsCard.measured({
    super.key,
    required double this.area,
    required double this.perimeter,
    required this.vertexCount,
  }) : isPreview = false,
       showHectares = false;

  // Angka bidang tersimpan, dibaca apa adanya.
  MetricsCard.saved(ParcelSummary parcel, {super.key})
    : area = parcel.measurement.area,
      perimeter = parcel.measurement.perimeter,
      vertexCount = parcel.vertexCount,
      isPreview = false,
      showHectares = false;

  // Luas dalam meter persegi. Null selama belum bisa diukur.
  final double? area;

  // Keliling dalam meter. Null selama belum bisa diukur.
  final double? perimeter;

  // Jumlah titik.
  final int vertexCount;

  // Tanda angkanya masih berubah mengikuti seretan.
  final bool isPreview;

  // Tanda hektare ditulis di samping judul luas.
  final bool showHectares;

  // Null selama bentuknya belum bisa diukur.
  static DraftMeasured? _measured(PolygonDraft draft) => switch (draft.check) {
    final DraftMeasured measured => measured,
    _ => null,
  };

  // Menyusun tiga angka.
  @override
  Widget build(BuildContext context) {
    final area = this.area;
    final perimeter = this.perimeter;
    final suffix = isPreview
        ? ' sementara'
        : area != null && showHectares
        ? ' · ${hectareText(area)}'
        : '';
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          Expanded(
            child: _metric(
              context,
              'Luas$suffix',
              area == null ? null : areaText(area),
            ),
          ),
          Expanded(
            child: _metric(
              context,
              isPreview ? 'Keliling sementara' : 'Keliling',
              perimeter == null ? null : lengthText(perimeter),
            ),
          ),
          _metric(context, 'Titik', '$vertexCount'),
        ],
      ),
    );
  }

  // Menyusun satu nama dan angkanya. Null ditulis garis, bukan nol.
  Widget _metric(BuildContext context, String name, String? value) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s4,
        children: [
          Text(name, style: text.bodySmall?.copyWith(color: AppColors.muted)),
          Text(
            value ?? '—',
            semanticsLabel: value ?? 'belum ada',
            style: text.titleMedium,
          ),
        ],
      ),
    );
  }
}
