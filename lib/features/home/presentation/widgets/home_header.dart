import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';

// Bagian atas Beranda: logo, nama aplikasi, dan tombol bantuan.
class HomeHeader extends StatelessWidget {
  // Aksi bantuan wajib dikirim oleh halaman.
  const HomeHeader({super.key, required this.onHelp});

  // Aksi tombol bantuan.
  final VoidCallback onHelp;

  // Sisi kotak logo.
  static const _logoSize = 44.0;

  // Sisi gambar logo. Lebih besar dari kotak karena tepi gambarnya kosong.
  static const _markSize = 53.0;

  // Menyusun tampilan header.
  @override
  Widget build(BuildContext context) {
    // Susun logo, nama, dan tombol dalam satu baris.
    return Row(
      spacing: AppSpacing.s12,
      children: [
        // Kotak hitam di belakang logo.
        Container(
          width: _logoSize,
          height: _logoSize,
          // Potong bagian gambar yang keluar dari kotak.
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.navActive,
            borderRadius: BorderRadius.circular(AppRadius.thumbnail),
          ),
          // Izinkan gambar lebih besar dari kotaknya.
          child: const OverflowBox(
            maxWidth: _markSize,
            maxHeight: _markSize,
            child: Image(
              image: AssetImage('assets/logo/geometric-mark.png'),
              width: _markSize,
              height: _markSize,
              // Ubah logo hitam menjadi putih.
              color: AppColors.paper,
              // Nama aplikasi di sebelahnya sudah dibacakan.
              excludeFromSemantics: true,
            ),
          ),
        ),
        // Nama aplikasi memakai sisa lebar.
        Expanded(
          child: Semantics(
            // Tandai sebagai judul halaman.
            header: true,
            child: Text(
              'GeoMetric',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(letterSpacing: -0.85),
            ),
          ),
        ),
        // Tombol bantuan.
        AppIconButton(
          icon: AppIcons.questionCircleLinear,
          semanticLabel: 'Bantuan',
          size: AppIconButtonSize.large,
          onPressed: onHelp,
        ),
      ],
    );
  }
}
