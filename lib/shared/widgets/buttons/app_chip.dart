import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../icons/app_icon.dart';
import 'press_scale.dart';

// Tombol kecil berbentuk kapsul, atau keterangan jika tidak bisa ditekan.
class AppChip extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const AppChip({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.isSelected = false,
    this.isDanger = false,
    this.semanticLabel,
  });

  // Tulisan chip.
  final String label;

  // Aksi saat ditekan. Jika null, chip menjadi keterangan berwarna abu.
  final VoidCallback? onTap;

  // Ikon di kiri tulisan, diambil dari AppIcons.
  final String? icon;

  // Jika true, chip tampil gelap sebagai pilihan yang aktif.
  final bool isSelected;

  // Jika true, tulisan berwarna merah untuk tindakan hapus.
  final bool isDanger;

  // Pengganti tulisan untuk pembaca layar, misalnya untuk tanda tambah.
  final String? semanticLabel;

  // Jarak isi ke tepi chip.
  static const _padding = EdgeInsets.symmetric(horizontal: AppSpacing.s16);

  // Menyusun tampilan chip.
  @override
  Widget build(BuildContext context) {
    // Ambil gaya tulisan chip dari tema.
    final textStyle = Theme.of(context).textTheme.labelMedium;
    // Tampilkan sebagai keterangan jika tidak ada aksi.
    if (onTap == null) {
      // Batasi tinggi terkecil agar sama dengan chip lain.
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.chip),
        child: DecoratedBox(
          // Latar abu berbentuk kapsul.
          decoration: const ShapeDecoration(
            color: AppColors.disabled,
            shape: StadiumBorder(),
          ),
          child: Padding(
            padding: _padding,
            // Tulisan gelap agar terbaca di atas abu, ikonnya tetap pudar.
            child: _content(textStyle, AppColors.ink, AppColors.muted),
          ),
        ),
      );
    }
    // Chip aktif memakai isi terang di atas latar gelap.
    final foreground = isSelected ? AppColors.paper : AppColors.ink;
    // Hanya tulisan yang menjadi merah, ikon tetap gelap.
    final labelColor = isDanger && !isSelected ? AppColors.error : foreground;
    // Beri efek mengecil saat ditekan.
    return PressScale(
      scale: 0.95,
      builder: (states) => TextButton(
        onPressed: onTap,
        statesController: states,
        style: TextButton.styleFrom(
          // Warna latar.
          backgroundColor: isSelected ? AppColors.ink : AppColors.paper,
          // Warna lapisan tipis saat ditekan.
          foregroundColor: foreground,
          // Tinggi terkecil. Lebar mengikuti isi.
          minimumSize: const Size(0, AppSizes.chip),
          padding: _padding,
          // Lebarkan area sentuh menjadi 48 tanpa mengubah kapsul.
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        child: Semantics(
          // Beri tahu pembaca layar jika chip sedang aktif.
          selected: isSelected ? true : null,
          child: _content(textStyle, labelColor, foreground),
        ),
      ),
    );
  }

  // Menyusun ikon dan tulisan di tengah chip.
  Widget _content(TextStyle? style, Color labelColor, Color iconColor) {
    // Lebar mengikuti isi, kecuali pemakai meminta lebih lebar.
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      // Jarak ikon ke tulisan.
      spacing: AppSpacing.s8,
      children: [
        // Ikon hanya tampil jika dikirim.
        if (icon case final icon?)
          AppIcon(icon: icon, size: AppSizes.iconSmall, color: iconColor),
        // Tulisan dipotong jika tidak muat.
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            semanticsLabel: semanticLabel,
            style: style?.copyWith(color: labelColor),
          ),
        ),
      ],
    );
  }
}
