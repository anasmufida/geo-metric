import 'package:flutter/material.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/core/theme/app_dimens.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';

import '../showcase_page.dart';

// Semua ikon yang terdaftar.
class IconsPage extends StatelessWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const IconsPage({super.key});

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) {
    // Pisahkan ikon dua tingkat kepekatan dari ikon garis.
    final duotone = AppIcons.all.where((icon) => icon.contains('duotone'));
    final linear = AppIcons.all.where((icon) => !icon.contains('duotone'));
    return ShowcasePage(
      title: 'Ikon',
      children: [
        _group('Linear', linear, AppSizes.iconLarge, AppColors.ink),
        _group('Bold duotone', duotone, AppSizes.iconFeature, AppColors.accent),
        const ShowcaseSection(
          title: 'Lisensi',
          note: 'Solar Icon Set oleh 480 Design, CC BY 4.0',
          children: [],
        ),
      ],
    );
  }

  // Menyusun satu kelompok ikon.
  Widget _group(
    String title,
    Iterable<String> icons,
    double size,
    Color color,
  ) {
    return ShowcaseSection(
      title: '$title (${icons.length})',
      children: [
        for (final icon in icons)
          Row(
            spacing: AppSpacing.s16,
            children: [
              AppIcon(icon: icon, size: size, color: color),
              // Nama berkas tanpa folder dan akhiran.
              Expanded(
                child: Text(icon.split('/').last.replaceAll('.svg', '')),
              ),
            ],
          ),
      ],
    );
  }
}
