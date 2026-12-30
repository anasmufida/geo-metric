import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/platform/location/location_text.dart';
import '../../../../core/providers/current_location_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../../shared/widgets/map/map_panel.dart';

// Panel berisi koordinat, akurasi, dan waktu ukur posisi pengguna.
class PositionPanel extends StatelessWidget {
  // Semua data wajib dikirim oleh halaman.
  const PositionPanel({
    super.key,
    required this.located,
    required this.onClose,
    required this.onGeotag,
  });

  // Posisi yang ditampilkan.
  final LocatedFix located;

  // Aksi menutup panel.
  final VoidCallback onClose;

  // Aksi tombol Ambil Foto Geotag.
  final VoidCallback onGeotag;

  // Menyusun panel.
  @override
  Widget build(BuildContext context) {
    final fix = located.fix;
    return MapPanel(
      title: 'Posisi saya',
      onClose: onClose,
      children: [
        _status(),
        AppCard(
          child: Column(
            spacing: AppSpacing.s12,
            children: [
              _row(context, 'WGS84', coordinateText(fix)),
              const Divider(height: 1, color: AppColors.divider),
              _row(context, 'Waktu ukur', timeText(fix.timestamp)),
            ],
          ),
        ),
        AppButton(
          label: 'Ambil Foto Geotag',
          icon: AppIcons.cameraLinear,
          onPressed: onGeotag,
        ),
      ],
    );
  }

  // Menyusun pesan mutu posisi. Hanya posisi baru dan presisi yang hijau.
  Widget _status() => StatusBanner(
    tone: located.isReliable ? StatusTone.success : StatusTone.warning,
    message: located.describe('Posisi ditemukan'),
  );

  // Menyusun satu baris nama dan nilai.
  Widget _row(BuildContext context, String name, String value) {
    final text = Theme.of(context).textTheme;
    return Row(
      spacing: AppSpacing.s12,
      children: [
        Text(name, style: text.bodySmall?.copyWith(color: AppColors.muted)),
        // Nilai panjang turun baris, bukan terpotong.
        Expanded(
          child: Text(value, textAlign: TextAlign.end, style: text.bodyLarge),
        ),
      ],
    );
  }
}
