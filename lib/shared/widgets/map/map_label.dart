import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';

// Kapsul putih berisi tulisan pendek di atas peta.
class MapLabel extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const MapLabel({super.key, required this.child, this.color, this.onTap});

  // Isi kapsul, biasanya satu tulisan.
  final Widget child;

  // Warna tulisan. Jika null, mengikuti warna teks biasa.
  final Color? color;

  // Aksi saat ditekan. Jika null, kapsul hanya menampilkan isi.
  final VoidCallback? onTap;

  // Menyusun tampilan kapsul.
  @override
  Widget build(BuildContext context) {
    final label = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(AppRadius.cardSmall),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: AppSpacing.s8,
        ),
        // Pasang gaya tulisan untuk semua isi.
        child: DefaultTextStyle.merge(
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
          child: child,
        ),
      ),
    );
    // Kapsul biasa langsung ditampilkan.
    if (onTap == null) return label;
    return Semantics(
      button: true,
      child: GestureDetector(
        // Area kosong di sekitar kapsul ikut bisa ditekan.
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          // Lebarkan area sentuh menjadi 48.
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
          child: label,
        ),
      ),
    );
  }
}
