import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_effects.dart';
import '../icons/app_icon.dart';
import 'press_scale.dart';

// Pilihan tampilan tombol.
enum AppButtonVariant {
  // Tindakan utama, satu saja di setiap layar.
  primary,
  // Tindakan pendamping.
  secondary,
  // Tindakan menghapus data.
  danger,
  // Tindakan ringan tanpa latar, misalnya Batal.
  text,
}

// Tombol selebar ruang yang tersedia.
class AppButton extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
  });

  // Tulisan tombol.
  final String label;

  // Aksi saat ditekan. Jika null, tombol tidak bisa ditekan.
  final VoidCallback? onPressed;

  // Tampilan tombol.
  final AppButtonVariant variant;

  // Ikon di kiri tulisan, diambil dari AppIcons.
  final String? icon;

  // Jika true, tombol menampilkan lingkaran loading dan tidak bisa ditekan.
  final bool isLoading;

  // Menyusun tampilan tombol.
  @override
  Widget build(BuildContext context) {
    // Ambil susunan warna dari tema.
    final colors = Theme.of(context).colorScheme;
    // Pilih warna latar, warna isi, dan ukuran ikon menurut variant.
    final (background, foreground, iconSize) = switch (variant) {
      AppButtonVariant.primary => (
        colors.primary,
        colors.onPrimary,
        AppSizes.iconMedium,
      ),
      AppButtonVariant.secondary => (
        colors.surfaceContainerHighest,
        colors.onSurface,
        AppSizes.iconSmall,
      ),
      AppButtonVariant.danger => (
        colors.error,
        colors.onError,
        AppSizes.iconMedium,
      ),
      AppButtonVariant.text => (
        Colors.transparent,
        colors.onSurface,
        AppSizes.iconSmall,
      ),
    };
    // Buang aksi saat loading agar tidak berjalan dua kali.
    final action = isLoading ? null : onPressed;
    // Ukuran, bentuk, dan huruf tetap diambil dari tema.
    final style = ButtonStyle(
      // Warna latar. Null berarti memakai warna nonaktif dari tema.
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => _isDisabled(states) ? null : background,
      ),
      // Warna tulisan dan ikon.
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => _isDisabled(states) ? null : foreground,
      ),
      // Lapisan tipis saat ditekan.
      overlayColor: WidgetStatePropertyAll(foreground.withValues(alpha: 0.1)),
      // Ukuran ikon.
      iconSize: WidgetStatePropertyAll(iconSize),
    );
    // Susun ikon dan tulisan di tengah tombol.
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      // Jarak ikon ke tulisan.
      spacing: AppSpacing.s8,
      children: [
        // Loading menempati tempat ikon.
        if (isLoading)
          SizedBox.square(
            dimension: iconSize,
            child: Semantics(
              // Teks untuk pembaca layar.
              label: 'Memuat',
              // Jangan bacakan lingkaran diam sebagai angka persen.
              excludeSemantics: true,
              child: CircularProgressIndicator(
                // Tebal garis lingkaran.
                strokeWidth: 2,
                // Lingkaran diam jika pengguna mengurangi gerakan.
                value: AppMotion.isReduced(context) ? 0.75 : null,
                // Warna sama dengan tulisan.
                color: foreground,
              ),
            ),
          )
        // Ikon hanya hiasan karena tulisannya sudah menjelaskan.
        else if (icon case final icon?)
          AppIcon(icon: icon),
        // Tulisan boleh turun baris saat huruf diperbesar.
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    // Beri efek mengecil saat ditekan.
    return PressScale(
      builder: (states) => SizedBox(
        // Isi seluruh lebar yang tersedia.
        width: double.infinity,
        child: switch (variant) {
          // Tombol tanpa latar.
          AppButtonVariant.text => TextButton(
            onPressed: action,
            statesController: states,
            style: style,
            child: content,
          ),
          // Tombol dengan latar.
          _ => DecoratedBox(
            // Bayangan mengikuti bentuk kapsul tombol.
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              // Tombol pendamping tidak memakai bayangan.
              shadows: variant == AppButtonVariant.secondary
                  ? null
                  : AppShadows.floating,
            ),
            child: FilledButton(
              onPressed: action,
              statesController: states,
              style: style,
              child: content,
            ),
          ),
        },
      ),
    );
  }

  // Tombol loading tetap memakai warna variant, bukan warna nonaktif.
  bool _isDisabled(Set<WidgetState> states) =>
      states.contains(WidgetState.disabled) && !isLoading;
}
