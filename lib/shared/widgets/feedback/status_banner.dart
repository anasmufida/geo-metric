import 'package:flutter/material.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../cards/app_card.dart';
import '../icons/app_icon.dart';

// Jenis pesan. Setiap jenis membawa ikon, warna, dan sebutannya.
enum StatusTone {
  // Keterangan biasa.
  info(
    AppIcons.infoCircleLinear,
    AppColors.accent,
    // Oranye terlalu terang untuk tulisan kecil, jadi tulisannya gelap.
    AppColors.ink,
    'Informasi',
  ),
  // Sesuatu berhasil atau siap.
  success(
    AppIcons.checkCircleLinear,
    AppColors.success,
    AppColors.success,
    'Berhasil',
  ),
  // Masih bisa dilanjutkan, tetapi perlu perhatian.
  warning(
    AppIcons.dangerTriangleLinear,
    AppColors.warning,
    AppColors.warning,
    'Peringatan',
  ),
  // Tidak bisa dilanjutkan sebelum diperbaiki.
  error(
    AppIcons.dangerCircleLinear,
    AppColors.error,
    AppColors.error,
    'Kesalahan',
  );

  // Setiap jenis mengisi keempat data ini.
  const StatusTone(this.icon, this.iconColor, this.textColor, this.label);

  // Ikon pembeda, supaya status tidak hanya dibedakan warna.
  final String icon;

  // Warna ikon.
  final Color iconColor;

  // Warna tulisan.
  final Color textColor;

  // Sebutan jenis untuk pembaca layar.
  final String label;
}

// Pesan status satu kalimat di dalam halaman.
class StatusBanner extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const StatusBanner({
    super.key,
    required this.tone,
    required this.message,
    this.onTap,
  });

  // Jenis pesan.
  final StatusTone tone;

  // Isi pesan.
  final String message;

  // Aksi saat ditekan. Jika diisi, panah tampil di kanan.
  final VoidCallback? onTap;

  // Menyusun tampilan pesan.
  @override
  Widget build(BuildContext context) {
    // Satukan pengumuman, pesan, dan aksi menjadi satu bacaan.
    return MergeSemantics(
      child: Semantics(
        // Peringatan dan kesalahan langsung dibacakan saat muncul atau berubah.
        liveRegion: tone == StatusTone.warning || tone == StatusTone.error,
        child: AppCard(
          onTap: onTap,
          radius: AppRadius.cardSmall,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          child: ConstrainedBox(
            // Pesan yang bisa ditekan dibuat lebih tinggi.
            constraints: BoxConstraints(
              minHeight: onTap == null ? 0 : kMinInteractiveDimension,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
              child: Row(
                // Jarak ikon ke tulisan.
                spacing: AppSpacing.s8,
                children: [
                  // Ikon sesuai jenis pesan.
                  AppIcon(
                    icon: tone.icon,
                    size: AppSizes.iconSmall,
                    color: tone.iconColor,
                  ),
                  // Pesan panjang turun baris.
                  Expanded(
                    child: Text(
                      message,
                      // Sebutkan jenisnya dulu, karena warna tidak terbaca.
                      semanticsLabel: '${tone.label}: $message',
                      style: Theme.of(
                        context,
                      ).textTheme.labelMedium?.copyWith(color: tone.textColor),
                    ),
                  ),
                  // Tanda pesan bisa dibuka.
                  if (onTap != null)
                    AppIcon(
                      icon: AppIcons.altArrowRightLinear,
                      size: AppSizes.iconSmall,
                      color: tone.textColor,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
