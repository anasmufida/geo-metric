import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../../../shared/widgets/sheets/app_bottom_sheet.dart';
import '../../domain/models/parcel_method.dart';

// Sheet pilihan cara membuat bidang.
class ParcelMethodSheet extends StatelessWidget {
  // Dibuka lewat show.
  const ParcelMethodSheet._();

  // Membuka sheet. Null berarti pengguna batal.
  static Future<ParcelMethod?> show(BuildContext context) =>
      AppBottomSheet.show(
        context: context,
        builder: (_) => const ParcelMethodSheet._(),
      );

  // Menyusun pilihan.
  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: 'Buat Bidang',
      description: 'Bidang membutuhkan minimal 3 titik.',
      secondaryAction: AppButton(
        label: 'Batal',
        variant: AppButtonVariant.text,
        onPressed: () => AppBottomSheet.close(context),
      ),
      child: Column(
        spacing: AppSpacing.s12,
        children: [
          AppListTile(
            icon: AppIcons.cameraBoldDuotone,
            title: 'Dari Titik Foto',
            subtitle: 'Pilih pin foto sesuai urutan batas.',
            onTap: () => AppBottomSheet.close(context, ParcelMethod.photo),
          ),
          AppListTile(
            icon: AppIcons.rulerAngularBoldDuotone,
            title: 'Gambar Manual',
            subtitle: 'Ketuk peta untuk menandai sudut.',
            onTap: () => AppBottomSheet.close(context, ParcelMethod.manual),
          ),
        ],
      ),
    );
  }
}
