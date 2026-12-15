import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_effects.dart';
import '../icons/app_icon.dart';
import 'press_scale.dart';

// Pilihan ukuran tombol bulat.
enum AppIconButtonSize {
  // Tombol di atas peta.
  small(40, AppSizes.iconButton),
  // Tombol di header dan kamera.
  medium(AppSizes.touchTarget, AppSizes.iconButton),
  // Tombol di header Beranda.
  large(48, AppSizes.iconLarge);

  // Setiap pilihan membawa dua ukuran.
  const AppIconButtonSize(this.button, this.icon);

  // Garis tengah tombol.
  final double button;

  // Ukuran ikon di dalamnya.
  final double icon;
}

// Tombol bulat putih yang hanya berisi ikon.
class AppIconButton extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const AppIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.size = AppIconButtonSize.medium,
  });

  // Lokasi berkas ikon, diambil dari AppIcons.
  final String icon;

  // Teks untuk pembaca layar. Wajib karena tombol tidak punya tulisan.
  final String semanticLabel;

  // Aksi saat ditekan. Jika null, tombol tidak bisa ditekan.
  final VoidCallback? onPressed;

  // Ukuran tombol.
  final AppIconButtonSize size;

  // Menyusun tampilan tombol.
  @override
  Widget build(BuildContext context) {
    // Beri efek mengecil saat ditekan.
    return PressScale(
      // Tombol kecil perlu mengecil lebih banyak agar terlihat.
      scale: 0.9,
      builder: (states) => Stack(
        // Letakkan bayangan tepat di tengah tombol.
        alignment: Alignment.center,
        children: [
          // Bayangan seukuran lingkaran, bukan seukuran area sentuh.
          DecoratedBox(
            decoration: const ShapeDecoration(
              shape: CircleBorder(),
              shadows: AppShadows.floating,
            ),
            child: SizedBox.square(dimension: size.button),
          ),
          // Tombol yang bisa ditekan.
          IconButton(
            onPressed: onPressed,
            statesController: states,
            style: IconButton.styleFrom(
              // Warna lingkaran.
              backgroundColor: AppColors.paper,
              // Warna ikon.
              foregroundColor: AppColors.ink,
              // Warna lingkaran saat tidak bisa ditekan.
              disabledBackgroundColor: AppColors.disabled,
              // Warna ikon saat tidak bisa ditekan.
              disabledForegroundColor: AppColors.muted,
              // Buang ukuran terkecil bawaan.
              minimumSize: Size.zero,
              // Kunci ukuran lingkaran.
              fixedSize: Size.square(size.button),
              // Ukuran ikon.
              iconSize: size.icon,
              // Ikon sudah berada di tengah.
              padding: EdgeInsets.zero,
              // Lebarkan area sentuh menjadi 48 tanpa mengubah lingkaran.
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
            // Tempelkan teks ke tombol, bukan ke gambarnya.
            icon: Semantics(
              label: semanticLabel,
              child: AppIcon(icon: icon),
            ),
          ),
        ],
      ),
    );
  }
}
