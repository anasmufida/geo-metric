import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_effects.dart';
import '../buttons/press_scale.dart';

// Alas kartu. Isinya ditentukan oleh pemakai.
class AppCard extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.s16),
    this.radius = AppRadius.card,
  });

  // Isi kartu.
  final Widget child;

  // Aksi saat ditekan. Jika null, kartu hanya menampilkan isi.
  final VoidCallback? onTap;

  // Jarak isi ke tepi kartu.
  final EdgeInsetsGeometry padding;

  // Kelengkungan sudut, diambil dari AppRadius.
  final double radius;

  // Menyusun tampilan kartu.
  @override
  Widget build(BuildContext context) {
    // Beri jarak antara isi dan tepi.
    final content = Padding(padding: padding, child: child);
    // Kartu biasa langsung ditampilkan.
    if (onTap == null) return _surface(content);
    // Kartu yang bisa ditekan diberi efek mengecil.
    return PressScale(
      // Kartu lebar cukup mengecil sedikit.
      scale: 0.98,
      builder: (states) => Semantics(
        // Pembaca layar membacakan isi kartu sebagai satu tombol.
        container: true,
        button: true,
        child: _surface(
          // Tempat menggambar lapisan tipis saat ditekan.
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              statesController: states,
              // Lapisan mengikuti sudut kartu.
              borderRadius: BorderRadius.circular(radius),
              child: content,
            ),
          ),
        ),
      ),
    );
  }

  // Menggambar latar kartu di belakang isi.
  Widget _surface(Widget child) {
    // Gambar latar tanpa menggeser isi.
    return DecoratedBox(
      decoration: BoxDecoration(
        // Peralihan warna kartu.
        gradient: AppGradients.card,
        // Garis terang di tepi atas.
        border: const Border(top: BorderSide(color: AppColors.paper, width: 2)),
        // Kelengkungan sudut.
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}
