import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

// Tombol bulat untuk mengambil foto.
class ShutterButton extends StatelessWidget {
  // Semua data wajib dikirim.
  const ShutterButton({
    super.key,
    required this.isBusy,
    required this.onPressed,
  });

  // Tanda foto sebelumnya masih dikerjakan.
  final bool isBusy;

  // Aksi saat ditekan. Null jika belum boleh memotret.
  final VoidCallback? onPressed;

  // Garis tengah tombol dan lingkaran di dalamnya.
  static const size = 70.0;
  static const _coreSize = 56.0;

  // Menyusun tombol.
  @override
  Widget build(BuildContext context) {
    final color = onPressed == null ? AppColors.handle : AppColors.ink;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: isBusy ? 'Foto sedang disimpan' : 'Ambil foto',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.paper,
            border: Border.all(color: color, width: 2),
            shape: BoxShape.circle,
          ),
          child: Container(
            width: _coreSize,
            height: _coreSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            // Putaran menandakan foto belum selesai.
            child: isBusy
                ? const SizedBox.square(
                    dimension: _coreSize / 2,
                    child: CircularProgressIndicator(
                      color: AppColors.paper,
                      strokeWidth: 2.5,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
