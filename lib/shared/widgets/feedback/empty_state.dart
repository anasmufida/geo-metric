import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../buttons/app_button.dart';
import '../icons/app_icon.dart';
import 'state_message.dart';

// Isi halaman saat datanya memang belum ada.
class EmptyState extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const EmptyState({
    super.key,
    required this.title,
    required this.description,
    this.icon,
    this.image,
    this.primaryAction,
    this.secondaryAction,
  });

  // Apa yang belum ada.
  final String title;

  // Cara mulai mengisinya.
  final String description;

  // Ikon di kiri judul, diambil dari AppIcons.
  final String? icon;

  // Gambar di atas judul.
  final Widget? image;

  // Tombol untuk mulai mengisi data.
  final AppButton? primaryAction;

  // Tombol pilihan lain.
  final AppButton? secondaryAction;

  // Menyusun tampilan.
  @override
  Widget build(BuildContext context) {
    return StateMessage(
      title: title,
      description: description,
      image: image,
      // Warna aksen, karena keadaan kosong bukan kesalahan.
      symbol: icon == null
          ? null
          : AppIcon(
              icon: icon!,
              size: AppSizes.iconMedium,
              color: AppColors.accent,
            ),
      primaryAction: primaryAction,
      secondaryAction: secondaryAction,
    );
  }
}
