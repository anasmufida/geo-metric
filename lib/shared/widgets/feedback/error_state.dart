import 'package:flutter/material.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../buttons/app_button.dart';
import '../icons/app_icon.dart';
import 'state_message.dart';

// Isi halaman saat datanya gagal ditampilkan.
class ErrorState extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const ErrorState({
    super.key,
    required this.title,
    required this.description,
    this.image,
    this.child,
    this.primaryAction,
    this.secondaryAction,
  });

  // Masalahnya dalam bahasa pengguna, bukan pesan teknis.
  final String title;

  // Cara mengatasinya.
  final String description;

  // Gambar di atas judul.
  final Widget? image;

  // Isi tambahan, misalnya StatusBanner tentang apa yang masih bisa dipakai.
  final Widget? child;

  // Tombol untuk mengatasi masalah, misalnya Coba lagi.
  final AppButton? primaryAction;

  // Tombol jalan lain.
  final AppButton? secondaryAction;

  // Menyusun tampilan.
  @override
  Widget build(BuildContext context) {
    return StateMessage(
      title: title,
      description: description,
      image: image,
      // Bentuk ikon ikut menandai kesalahan, bukan hanya warnanya.
      symbol: const AppIcon(
        icon: AppIcons.dangerCircleLinear,
        size: AppSizes.iconMedium,
        color: AppColors.error,
      ),
      primaryAction: primaryAction,
      secondaryAction: secondaryAction,
      // Kesalahan perlu segera diketahui.
      isAnnounced: true,
      child: child,
    );
  }
}
