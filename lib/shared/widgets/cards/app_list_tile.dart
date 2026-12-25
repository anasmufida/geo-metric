import 'package:flutter/material.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import 'app_card.dart';
import '../icons/app_icon.dart';

// Satu baris kartu: gambar atau ikon, tulisan, lalu isi di kanan.
class AppListTile extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.meta,
    this.icon,
    this.leading,
    this.trailing,
    this.onTap,
  }) : assert(icon == null || leading == null, 'Pilih salah satu.');

  // Tulisan utama.
  final String title;

  // Keterangan di bawah judul.
  final String? subtitle;

  // Keterangan baris ketiga, misalnya sumber dan ketelitian.
  final String? meta;

  // Ikon di kotak kiri, diambil dari AppIcons.
  final String? icon;

  // Gambar di kotak kiri, dipotong mengikuti kotaknya.
  final Widget? leading;

  // Isi di kanan. Jika kosong, panah tampil saat baris bisa ditekan.
  final Widget? trailing;

  // Aksi saat ditekan. Jika null, baris hanya menampilkan isi.
  final VoidCallback? onTap;

  // Menyusun tampilan baris.
  @override
  Widget build(BuildContext context) {
    // Ambil gaya tulisan dari tema.
    final text = Theme.of(context).textTheme;
    // Gaya kedua baris keterangan.
    final detail = text.labelSmall?.copyWith(color: AppColors.muted);
    // Kotak kiri hanya ada jika diisi ikon atau gambar.
    final hasBox = icon != null || leading != null;
    // Pilih isi kanan.
    final end =
        trailing ??
        (onTap == null
            ? null
            : const AppIcon(
                icon: AppIcons.altArrowRightLinear,
                size: AppSizes.iconSmall,
                color: AppColors.ink,
              ));
    return AppCard(
      onTap: onTap,
      // Baris tanpa kotak kiri memakai sudut lebih kecil.
      radius: hasBox ? AppRadius.card : AppRadius.cardSmall,
      padding: hasBox
          ? const EdgeInsets.fromLTRB(
              AppSpacing.s8,
              AppSpacing.s8,
              AppSpacing.s16,
              AppSpacing.s8,
            )
          : const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s12,
            ),
      child: ConstrainedBox(
        // Ditambah jarak atas dan bawah, tingginya paling kecil 48.
        constraints: const BoxConstraints(minHeight: AppSpacing.s24),
        child: Row(
          // Jarak antar bagian.
          spacing: AppSpacing.s12,
          children: [
            // Kotak kiri.
            if (hasBox) _box(),
            // Tulisan panjang turun baris.
            Expanded(
              child: Semantics(
                // Baris tanpa aksi dibacakan sebagai satu kelompok tulisan.
                container: onTap == null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  // Jarak antar baris tulisan.
                  spacing: AppSpacing.s4,
                  children: [
                    Text(title, style: text.bodyLarge),
                    if (subtitle case final subtitle?)
                      Text(subtitle, style: detail),
                    if (meta case final meta?) Text(meta, style: detail),
                  ],
                ),
              ),
            ),
            // Isi kanan.
            ?end,
          ],
        ),
      ),
    );
  }

  // Menyusun kotak kiri.
  Widget _box() {
    return Container(
      width: AppSizes.thumbnail,
      height: AppSizes.thumbnail,
      // Potong gambar mengikuti sudut kotak.
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.thumbnail),
      ),
      // Gambar mengisi kotak, sedangkan ikon berada di tengah.
      child: icon == null
          ? leading
          : Center(
              child: AppIcon(
                icon: icon!,
                size: AppSizes.iconFeature,
                color: AppColors.accent,
              ),
            ),
    );
  }
}
