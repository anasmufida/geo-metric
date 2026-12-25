import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/icons/app_icon.dart';

// Kotak berikon kamera, berbeda dari titik biru dan sudut bulat bidang.
class PhotoPin extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const PhotoPin({
    super.key,
    required this.label,
    required this.badge,
    this.color = AppColors.success,
    this.isSelected,
    this.onTap,
  });

  // Tulisan untuk pembaca layar.
  final String label;

  // Tulisan di pojok kotak.
  final String badge;

  // Warna garis, ikon, dan latar tulisan pojok.
  final Color color;

  // Tanda sudah dipilih. Null jika penanda ini bukan pilihan.
  final bool? isSelected;

  // Aksi saat ditekan. Null jika hanya ditampilkan.
  final VoidCallback? onTap;

  // Area sentuh, lebih besar dari kotaknya.
  static const touchSize = 48.0;

  // Sisi kotak putih.
  static const boxSize = 34.0;

  // Menyusun kotak dan tulisan pojoknya.
  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    selected: isSelected,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: boxSize,
            height: boxSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.paper,
              border: Border.all(color: color, width: 2),
              borderRadius: BorderRadius.circular(AppRadius.thumbnail),
            ),
            child: AppIcon(
              icon: AppIcons.cameraLinear,
              size: AppSizes.iconSmall,
              color: color,
            ),
          ),
          Positioned(top: 0, right: 0, child: _badge(context)),
        ],
      ),
    ),
  );

  // Tulisan pojok. Melebar untuk angka panjang.
  Widget _badge(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: AppSizes.iconSmall),
    height: AppSizes.iconSmall,
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Text(
      badge,
      // Tulisan mengikuti ukuran penanda, bukan ukuran huruf HP.
      textScaler: TextScaler.noScaling,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: AppColors.paper,
        fontSize: 10,
        height: 1,
      ),
    ),
  );
}
