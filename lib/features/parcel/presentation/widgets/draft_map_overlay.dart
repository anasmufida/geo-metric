import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/map/basemap.dart';
import '../../../../core/map/map_load.dart';
import '../../../../core/map/widgets/map_scale_builder.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/map/map_footer.dart';
import '../../../../shared/widgets/map/map_scale_label.dart';

// Tombol, kredit, dan skala di atas peta saat membuat bidang.
class DraftMapOverlay extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const DraftMapOverlay({
    super.key,
    required this.controller,
    required this.basemap,
    required this.load,
    required this.onRetry,
    required this.onChooseBasemap,
    this.onShowAll,
  });

  // Pengendali peta di bawahnya, untuk menghitung skala.
  final MapController controller;

  // Peta dasar yang sedang dipakai.
  final BasemapType basemap;

  // Keadaan pemuatan peta.
  final MapLoad load;

  // Aksi memuat ulang peta.
  final VoidCallback onRetry;

  // Aksi tombol ganti peta dasar.
  final VoidCallback onChooseBasemap;

  // Aksi menampilkan semua titik. Null jika tombolnya tidak diperlukan.
  final VoidCallback? onShowAll;

  // Jarak titik ke tepi peta, supaya tidak tertutup tombol dan kredit.
  // Bagian bawah juga menampung pesan jaringan.
  static const fitPadding = EdgeInsets.fromLTRB(
    AppSpacing.s40,
    80,
    AppSpacing.s40,
    136,
  );

  // Menyusun tombol dan keterangan.
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        top: AppSpacing.s12,
        right: AppSpacing.s12,
        // Berjajar mendatar, supaya tidak menutupi pin di pojok peta.
        child: Row(
          spacing: AppSpacing.s8,
          children: [
            if (onShowAll != null)
              AppIconButton(
                icon: AppIcons.targetLinear,
                semanticLabel: 'Tampilkan semua titik foto',
                size: AppIconButtonSize.small,
                onPressed: onShowAll,
              ),
            AppIconButton(
              icon: AppIcons.layersLinear,
              semanticLabel: 'Ganti peta dasar',
              size: AppIconButtonSize.small,
              onPressed: onChooseBasemap,
            ),
          ],
        ),
      ),
      Positioned(
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        bottom: AppSpacing.s8,
        child: MapFooter(
          message: load.message,
          isMapEmpty: load.status == MapLoadStatus.failed,
          onRetry: load.canRetry ? onRetry : null,
          attribution: basemap.attribution,
          credit: basemap.credit,
          creditUrl: basemap.creditUrl,
          trailing: MapScaleBuilder(
            controller: controller,
            builder: (scale) =>
                MapScaleLabel(width: scale.width, label: scale.label),
          ),
        ),
      ),
    ],
  );
}
