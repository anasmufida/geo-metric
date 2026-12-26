import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../buttons/app_button.dart';
import '../cards/app_card.dart';

// Susunan bersama untuk keadaan kosong, gagal, dan memuat.
class StateMessage extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const StateMessage({
    super.key,
    required this.title,
    this.description,
    this.symbol,
    this.image,
    this.child,
    this.primaryAction,
    this.secondaryAction,
    this.isAnnounced = false,
  });

  // Judul keadaan.
  final String title;

  // Penjelasan atau langkah yang bisa dilakukan.
  final String? description;

  // Tanda kecil di kiri judul, misalnya ikon.
  final Widget? symbol;

  // Gambar di atas judul.
  final Widget? image;

  // Isi tambahan di bawah kartu, misalnya StatusBanner.
  final Widget? child;

  // Tombol utama di bawah.
  final AppButton? primaryAction;

  // Tombol pilihan lain.
  final AppButton? secondaryAction;

  // Jika true, pembaca layar langsung membacakan pesan saat muncul.
  final bool isAnnounced;

  // Tinggi gambar.
  static const _imageHeight = 168.0;

  // Menyusun tampilan. Tingginya mengisi ruang dari halaman.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pesan panjang digulir, tombol tetap di bawah.
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              // Jarak kartu ke isi tambahan.
              spacing: AppSpacing.s12,
              children: [_card(Theme.of(context).textTheme), ?child],
            ),
          ),
        ),
        // Tombol utama.
        if (primaryAction != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s16),
            child: primaryAction,
          ),
        // Tombol pilihan lain.
        if (secondaryAction != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s4),
            child: secondaryAction,
          ),
      ],
    );
  }

  // Menyusun kartu berisi gambar dan pesan.
  Widget _card(TextTheme text) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        // Jarak antar isi kartu.
        spacing: AppSpacing.s8,
        children: [
          // Gambar hanya hiasan.
          if (image != null)
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.cardSmall),
                child: SizedBox(height: _imageHeight, child: image),
              ),
            ),
          // Judul dan penjelasan dibacakan sebagai satu pesan.
          MergeSemantics(
            child: Semantics(
              liveRegion: isAnnounced,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s8,
                children: [
                  Row(
                    spacing: AppSpacing.s8,
                    children: [
                      // Tanda kecil tidak perlu dibacakan.
                      if (symbol != null) ExcludeSemantics(child: symbol!),
                      Expanded(child: Text(title, style: text.titleLarge)),
                    ],
                  ),
                  if (description case final description?)
                    Text(
                      description,
                      style: text.bodySmall?.copyWith(color: AppColors.muted),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
