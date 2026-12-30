import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../../../shared/widgets/sheets/app_bottom_sheet.dart';
import '../../domain/models/photo_method.dart';

// Sheet pilihan letak yang dicatat oleh foto.
class GeotagModeSheet extends StatelessWidget {
  // Dibuka lewat show.
  const GeotagModeSheet._();

  // Membuka sheet. Null berarti pengguna batal.
  static Future<PhotoMethod?> show(BuildContext context) => AppBottomSheet.show(
    context: context,
    builder: (_) => const GeotagModeSheet._(),
  );

  // Menyusun pilihan.
  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: 'Ambil Foto Geotag',
      description: 'Pilih letak yang ingin dicatat.',
      secondaryAction: AppButton(
        label: 'Batal',
        variant: AppButtonVariant.text,
        onPressed: () => AppBottomSheet.close(context),
      ),
      child: Column(
        spacing: AppSpacing.s12,
        children: [
          AppListTile(
            icon: AppIcons.gpsBoldDuotone,
            title: 'Posisi Saya (GPS)',
            subtitle: 'Koordinat HP saat memotret',
            onTap: () => AppBottomSheet.close(context, PhotoMethod.direct),
          ),
          AppListTile(
            icon: AppIcons.targetBoldDuotone,
            title: 'Estimasi Objek',
            subtitle: 'Perkiraan letak objek yang dibidik',
            // Ketelitiannya belum diuji di lapangan.
            meta: 'Eksperimental · perlu kompas',
            onTap: () => AppBottomSheet.close(context, PhotoMethod.offset),
          ),
        ],
      ),
    );
  }
}
