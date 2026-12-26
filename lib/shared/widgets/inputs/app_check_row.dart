import 'package:flutter/material.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../icons/app_icon.dart';

// Baris pilihan yang bisa dicentang.
class AppCheckRow extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const AppCheckRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  // Tulisan di kanan tanda centang.
  final String label;

  // Status centang. Disimpan oleh halaman pemakai.
  final bool value;

  // Dipanggil dengan status baru. Jika null, baris tidak bisa ditekan.
  final ValueChanged<bool>? onChanged;

  // Menyusun tampilan baris.
  @override
  Widget build(BuildContext context) {
    // Baris yang tidak bisa ditekan berwarna pudar.
    final color = onChanged == null ? AppColors.muted : AppColors.ink;
    // Satukan ikon, tulisan, dan aksi menjadi satu centang bagi pembaca layar.
    return MergeSemantics(
      child: Semantics(
        checked: value,
        enabled: onChanged != null,
        // Tempat menggambar lapisan tipis saat ditekan.
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            // Hanya baris yang punya aksi, jadi aksi tidak berjalan dua kali.
            onTap: onChanged == null ? null : () => onChanged!(!value),
            // Sudut lapisan tipis.
            borderRadius: BorderRadius.circular(AppRadius.thumbnail),
            child: ConstrainedBox(
              // Tinggi terkecil agar mudah ditekan.
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
              ),
              child: Row(
                // Jarak ikon ke tulisan.
                spacing: AppSpacing.s12,
                children: [
                  // Kedua ikon disiapkan agar pergantiannya tidak berkedip.
                  IndexedStack(
                    index: value ? 1 : 0,
                    children: [
                      for (final icon in const [
                        AppIcons.circleLinear,
                        AppIcons.checkCircleLinear,
                      ])
                        AppIcon(
                          icon: icon,
                          size: AppSizes.iconMedium,
                          color: color,
                        ),
                    ],
                  ),
                  // Tulisan panjang turun baris.
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
