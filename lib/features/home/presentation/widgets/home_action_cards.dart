import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/icons/app_icon.dart';

// Dua kartu tindakan utama di Beranda.
class HomeActionCards extends StatelessWidget {
  // Kedua aksi wajib dikirim oleh halaman.
  const HomeActionCards({
    super.key,
    required this.onGeotag,
    required this.onParcel,
  });

  // Aksi kartu Foto Geotag.
  final VoidCallback onGeotag;

  // Aksi kartu Buat Bidang.
  final VoidCallback onParcel;

  // Tinggi kartu pada ukuran teks biasa.
  static const height = 144.0;

  // Menyusun kedua kartu.
  @override
  Widget build(BuildContext context) {
    // Samakan tinggi kedua kartu dengan kartu yang isinya paling panjang.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          Expanded(
            child: _ActionCard(
              icon: AppIcons.cameraBoldDuotone,
              title: 'Foto Geotag',
              subtitle: 'Posisi saya atau objek',
              onTap: onGeotag,
            ),
          ),
          Expanded(
            child: _ActionCard(
              icon: AppIcons.rulerAngularBoldDuotone,
              title: 'Buat Bidang',
              subtitle: 'Ukur luas tanah',
              onTap: onParcel,
            ),
          ),
        ],
      ),
    );
  }
}

// Satu kartu berisi ikon, judul, dan keterangan.
class _ActionCard extends StatelessWidget {
  // Semua data wajib dikirim.
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  // Lokasi berkas ikon.
  final String icon;

  // Nama tindakan.
  final String title;

  // Keterangan singkat.
  final String subtitle;

  // Aksi saat ditekan.
  final VoidCallback onTap;

  // Sisi kotak di belakang ikon.
  static const _tileSize = 56.0;

  // Menyusun satu kartu.
  @override
  Widget build(BuildContext context) {
    // Ambil gaya teks dari tema.
    final text = Theme.of(context).textTheme;
    // Pakai alas kartu bersama.
    return AppCard(
      onTap: onTap,
      radius: AppRadius.sheet,
      child: ConstrainedBox(
        // Kartu boleh lebih tinggi saat teks diperbesar.
        constraints: const BoxConstraints(
          minHeight: HomeActionCards.height - AppSpacing.s16 * 2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          // Ikon di atas, teks di bawah.
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Kotak abu di belakang ikon.
            Container(
              width: _tileSize,
              height: _tileSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.cardSmall),
              ),
              child: AppIcon(
                icon: icon,
                size: AppSizes.iconFeature,
                color: AppColors.accent,
              ),
            ),
            // Judul dan keterangan.
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s4,
                children: [
                  Text(title, style: text.titleMedium),
                  Text(
                    subtitle,
                    style: text.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
