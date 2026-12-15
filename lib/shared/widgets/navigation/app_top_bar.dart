import 'package:flutter/material.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_dimens.dart';
import '../buttons/app_icon_button.dart';

// Baris judul halaman dengan tombol kembali dan satu tombol tambahan.
class AppTopBar extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const AppTopBar({super.key, required this.title, this.onBack, this.trailing});

  // Judul halaman.
  final String title;

  // Aksi tombol kembali. Jika null, tombolnya tidak tampil.
  final VoidCallback? onBack;

  // Tombol di sisi kanan, misalnya panduan.
  final AppIconButton? trailing;

  // Menyusun tampilan baris judul.
  @override
  Widget build(BuildContext context) {
    // Beri jarak dari status bar dan kamera depan.
    return SafeArea(
      // Sisi bawah diurus oleh halaman.
      bottom: false,
      child: Row(
        // Jarak tombol ke judul.
        spacing: AppSpacing.s4,
        children: [
          // Tempat tombol kembali.
          _slot(
            onBack == null
                ? null
                : AppIconButton(
                    icon: AppIcons.altArrowLeftLinear,
                    semanticLabel: 'Kembali',
                    onPressed: onBack,
                  ),
          ),
          // Judul mengisi sisa lebar.
          Expanded(
            child: Semantics(
              // Pembaca layar mengenalinya sebagai judul.
              header: true,
              // Judul panjang turun baris, tidak pernah dipotong.
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          // Tempat tombol tambahan.
          _slot(trailing),
        ],
      ),
    );
  }

  // Kedua sisi selalu sama lebar agar judul tepat di tengah layar.
  Widget _slot(Widget? child) => SizedBox.square(
    dimension: kMinInteractiveDimension,
    child: child == null ? null : Center(child: child),
  );
}
