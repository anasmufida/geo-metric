import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import 'map_label.dart';

// Kapsul skala: garis dan jarak yang diwakilinya.
class MapScaleLabel extends StatelessWidget {
  // Kedua data wajib dikirim.
  const MapScaleLabel({super.key, required this.width, required this.label});

  // Panjang garis di layar.
  final double width;

  // Jarak yang diwakili garis, misalnya "50 m".
  final String label;

  // Menyusun kapsul.
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Skala peta $label',
      excludeSemantics: true,
      child: MapLabel(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s4,
          children: [
            const Text('0'),
            // Panjang garis ini mewakili jarak di sebelahnya.
            SizedBox(
              key: const ValueKey('map-scale-line'),
              width: width,
              height: 2,
              child: const ColoredBox(color: AppColors.ink),
            ),
            Text(label),
          ],
        ),
      ),
    );
  }
}
