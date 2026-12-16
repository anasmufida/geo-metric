import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_effects.dart';
import '../buttons/app_button.dart';
import 'state_message.dart';

// Isi halaman saat datanya masih ditunggu.
class LoadingState extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const LoadingState({
    super.key,
    required this.title,
    this.description,
    this.image,
    this.primaryAction,
  });

  // Apa yang sedang ditunggu.
  final String title;

  // Hal yang bisa dilakukan sambil menunggu.
  final String? description;

  // Gambar di atas judul.
  final Widget? image;

  // Tombol selama menunggu, misalnya batalkan pencarian.
  final AppButton? primaryAction;

  // Menyusun tampilan.
  @override
  Widget build(BuildContext context) {
    return StateMessage(
      title: title,
      description: description,
      image: image,
      symbol: SizedBox.square(
        dimension: AppSizes.iconMedium,
        child: CircularProgressIndicator(
          // Tebal garis lingkaran.
          strokeWidth: 2,
          // Lingkaran diam jika pengguna mengurangi gerakan.
          value: AppMotion.isReduced(context) ? 0.75 : null,
        ),
      ),
      primaryAction: primaryAction,
      // Beri tahu bahwa aplikasi sedang bekerja.
      isAnnounced: true,
    );
  }
}
