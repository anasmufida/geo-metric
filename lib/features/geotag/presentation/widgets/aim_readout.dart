import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/location/location_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../domain/models/offset_assessment.dart';
import '../offset_text.dart';
import '../providers/aim_provider.dart';
import '../providers/geotag_location_provider.dart';

// Panel gelap di atas pratinjau: arah, sudut, jarak, dan mutu sensor.
class AimReadout extends ConsumerWidget {
  // Tidak butuh data, semuanya dibaca dari sesi kamera.
  const AimReadout({super.key});

  // Tulisan paling besar 1,3 kali, supaya panel tidak menutup pratinjau.
  static const _maxTextScale = 1.3;

  // Menyusun panel. Hanya bagian ini yang ikut berubah setiap bacaan.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final aim = ref.watch(aimProvider).reading;
    final fix = ref.watch(geotagLocationProvider).fix;
    final assessment = ref.watch(offsetAssessmentProvider);
    final heading = aim?.magneticHeading;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxTextScale,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.watermark,
          borderRadius: BorderRadius.circular(AppRadius.cardSmall),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s4,
            children: [
              Text(
                aim == null
                    ? 'Membaca sensor'
                    : [
                        if (heading != null)
                          headingText((heading + (aim.declination ?? 0)) % 360),
                        // Menunduk ditulis negatif, seperti sudut pandang.
                        angleText(-aim.depression),
                        if (assessment.distance case final distance?)
                          distanceText(distance),
                      ].join('  ·  '),
                style: text.titleMedium?.copyWith(
                  // Kuning untuk bidikan yang belum boleh dipakai.
                  color: assessment.status.index <= OffsetStatus.warning.index
                      ? AppColors.paper
                      : AppColors.draftLine,
                ),
              ),
              Text(
                [
                  fix == null
                      ? 'Mencari posisi GPS'
                      : 'GPS perangkat ${accuracyText(fix.accuracy)}',
                  if (aim != null) compassQualityText(aim.quality),
                ].join('  ·  '),
                style: text.bodySmall?.copyWith(color: AppColors.paper),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
