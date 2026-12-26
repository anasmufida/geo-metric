import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/buttons/app_chip.dart';
import '../../../../shared/widgets/map/map_panel.dart';

// Panel awal halaman Peta berisi dua tindakan utama.
class SurveyPanel extends StatelessWidget {
  // Kedua aksi wajib dikirim oleh halaman.
  const SurveyPanel({
    super.key,
    required this.onGeotag,
    required this.onParcel,
    this.savedLabel,
    this.onOpenSaved,
    this.photoLabel,
    this.onOpenPhotos,
    this.arePhotosVisible = true,
  });

  // Aksi tombol Foto Geotag.
  final VoidCallback onGeotag;

  // Aksi tombol Buat Bidang.
  final VoidCallback onParcel;

  // Jumlah bidang tersimpan. Null jika belum ada.
  final String? savedLabel;

  // Aksi saat jumlah bidang ditekan.
  final VoidCallback? onOpenSaved;

  // Jumlah titik foto. Null jika belum ada.
  final String? photoLabel;

  // Aksi saat jumlah titik foto ditekan.
  final VoidCallback? onOpenPhotos;

  // Tanda penanda titik foto sedang tampil di peta.
  final bool arePhotosVisible;

  // Menyusun panel.
  @override
  Widget build(BuildContext context) {
    return MapPanel(
      // Judul memberi tahu bahwa titik foto hanya disembunyikan.
      title: photoLabel == null || arePhotosVisible
          ? 'Peta survei'
          : 'Titik foto disembunyikan',
      children: [
        if (photoLabel != null || savedLabel != null)
          Row(
            spacing: AppSpacing.s12,
            children: [
              if (photoLabel case final photoLabel?)
                Expanded(
                  child: AppChip(label: photoLabel, onTap: onOpenPhotos),
                ),
              if (savedLabel case final savedLabel?)
                Expanded(
                  child: AppChip(label: savedLabel, onTap: onOpenSaved),
                ),
            ],
          ),
        AppButton(
          label: 'Foto Geotag',
          icon: AppIcons.cameraLinear,
          onPressed: onGeotag,
        ),
        AppButton(
          label: 'Buat Bidang',
          icon: AppIcons.rulerAngularLinear,
          variant: AppButtonVariant.secondary,
          onPressed: onParcel,
        ),
      ],
    );
  }
}
