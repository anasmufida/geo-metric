import 'package:flutter/material.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/core/theme/app_dimens.dart';
import 'package:geo_metric/core/theme/app_effects.dart';

import '../showcase_page.dart';

// Semua token desain.
class FoundationPage extends StatelessWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const FoundationPage({super.key});

  // Warna menurut kelompoknya.
  static const _colors = {
    'Netral': {
      'ink': AppColors.ink,
      'navActive': AppColors.navActive,
      'muted': AppColors.muted,
      'paper': AppColors.paper,
      'surfaceMuted': AppColors.surfaceMuted,
      'divider': AppColors.divider,
      'disabled': AppColors.disabled,
      'scrim': AppColors.scrim,
    },
    'Status': {
      'accent': AppColors.accent,
      'success': AppColors.success,
      'warning': AppColors.warning,
      'error': AppColors.error,
    },
    'Peta': {
      'gps': AppColors.gps,
      'parcelLine': AppColors.parcelLine,
      'parcelFill': AppColors.parcelFill,
      'draftLine': AppColors.draftLine,
      'draftFill': AppColors.draftFill,
    },
  };

  // Jarak dari yang paling rapat.
  static const _spacings = [
    AppSpacing.s4,
    AppSpacing.s8,
    AppSpacing.s12,
    AppSpacing.s16,
    AppSpacing.s20,
    AppSpacing.s24,
    AppSpacing.s32,
    AppSpacing.s40,
  ];

  // Kelengkungan sudut.
  static const _radii = {
    'thumbnail': AppRadius.thumbnail,
    'cardSmall': AppRadius.cardSmall,
    'card': AppRadius.card,
    'sheet': AppRadius.sheet,
    'map': AppRadius.map,
    'pill': AppRadius.pill,
  };

  // Ukuran komponen.
  static const _sizes = {
    'touchTarget': AppSizes.touchTarget,
    'field': AppSizes.field,
    'button': AppSizes.button,
    'chip': AppSizes.chip,
    'navBar': AppSizes.navBar,
    'navTab': AppSizes.navTab,
    'thumbnail': AppSizes.thumbnail,
    'iconSmall': AppSizes.iconSmall,
    'iconMedium': AppSizes.iconMedium,
    'iconButton': AppSizes.iconButton,
    'iconLarge': AppSizes.iconLarge,
    'iconFeature': AppSizes.iconFeature,
  };

  // Bayangan.
  static const _shadows = {
    'floating': AppShadows.floating,
    'activeTab': AppShadows.activeTab,
  };

  // Peralihan warna.
  static const _gradients = {
    'card': AppGradients.card,
    'screen': AppGradients.screen,
    'sheet': AppGradients.sheet,
    'navFade': AppGradients.navFade,
  };

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Semua gaya huruf beserta namanya.
    final styles = {
      'displayLarge': text.displayLarge,
      'headlineLarge': text.headlineLarge,
      'headlineMedium': text.headlineMedium,
      'titleLarge': text.titleLarge,
      'titleMedium': text.titleMedium,
      'titleSmall': text.titleSmall,
      'bodyLarge': text.bodyLarge,
      'bodyMedium': text.bodyMedium,
      'bodySmall': text.bodySmall,
      'labelLarge': text.labelLarge,
      'labelMedium': text.labelMedium,
      'labelSmall': text.labelSmall,
    };
    return ShowcasePage(
      title: 'Fondasi',
      children: [
        for (final MapEntry(key: name, value: colors) in _colors.entries)
          ShowcaseSection(
            title: 'Warna: $name',
            children: [
              for (final MapEntry(key: name, value: color) in colors.entries)
                _sample(name, _hex(color), BoxDecoration(color: color)),
            ],
          ),
        ShowcaseSection(
          title: 'Huruf Poppins',
          children: [
            for (final MapEntry(key: name, value: style) in styles.entries)
              Text(
                '$name ${style!.fontSize!.round()}/'
                '${(style.fontSize! * style.height!).round()}',
                style: style,
              ),
          ],
        ),
        ShowcaseSection(
          title: 'Jarak',
          children: [
            for (final value in _spacings)
              Row(
                spacing: AppSpacing.s12,
                children: [
                  // Panjang balok sama dengan nilainya.
                  Container(
                    width: value,
                    height: AppSpacing.s16,
                    color: AppColors.accent,
                  ),
                  Expanded(child: Text('s${value.round()}')),
                ],
              ),
          ],
        ),
        ShowcaseSection(
          title: 'Sudut',
          children: [
            for (final MapEntry(key: name, value: radius) in _radii.entries)
              _sample(
                name,
                '${radius.round()}',
                BoxDecoration(
                  color: AppColors.disabled,
                  borderRadius: BorderRadius.circular(radius),
                ),
              ),
          ],
        ),
        ShowcaseSection(
          title: 'Ukuran komponen',
          children: [
            for (final MapEntry(key: name, value: size) in _sizes.entries)
              Row(
                spacing: AppSpacing.s12,
                children: [
                  Container(width: size, height: size, color: AppColors.muted),
                  Expanded(child: Text('$name  ${size.round()}')),
                ],
              ),
          ],
        ),
        ShowcaseSection(
          title: 'Bayangan',
          children: [
            for (final MapEntry(key: name, value: shadow) in _shadows.entries)
              _sample(
                name,
                'blur ${shadow.single.blurRadius.round()}',
                BoxDecoration(
                  color: AppColors.paper,
                  borderRadius: BorderRadius.circular(AppRadius.thumbnail),
                  boxShadow: shadow,
                ),
              ),
          ],
        ),
        ShowcaseSection(
          title: 'Gradasi',
          children: [
            for (final MapEntry(key: name, value: gradient)
                in _gradients.entries)
              _sample(name, null, BoxDecoration(gradient: gradient)),
          ],
        ),
      ],
    );
  }

  // Menyusun satu contoh: kotak, nama, dan nilainya.
  Widget _sample(String name, String? value, BoxDecoration decoration) {
    return Row(
      spacing: AppSpacing.s12,
      children: [
        // Garis tepi membuat warna putih tetap terlihat.
        Container(
          width: 96,
          height: AppSizes.button,
          foregroundDecoration: BoxDecoration(
            border: Border.all(color: AppColors.divider),
            borderRadius: decoration.borderRadius,
          ),
          decoration: decoration,
        ),
        Expanded(child: Text(value == null ? name : '$name\n$value')),
      ],
    );
  }

  // Menulis warna sebagai kode dengan kepekatan di depan.
  static String _hex(Color color) =>
      '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';
}
