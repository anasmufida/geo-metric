import 'package:flutter/material.dart';

import '../../../../core/platform/location/location_text.dart';
import '../../../../core/text/date_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../geotag_text.dart';
import '../providers/geotag_location_provider.dart';

// Panel gelap di atas pratinjau: mutu GPS, koordinat, dan waktu ukur.
class CaptureReadout extends StatelessWidget {
  // Keadaan GPS wajib dikirim.
  const CaptureReadout({super.key, required this.location});

  // Keadaan GPS sekarang.
  final GeotagLocationState location;

  // Tulisan paling besar 1,3 kali, supaya panel tidak menutup pratinjau.
  static const _maxTextScale = 1.3;

  // Menyusun panel.
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final detail = text.bodySmall?.copyWith(color: AppColors.paper);
    final fix = location.fix;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxTextScale,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.watermark,
          borderRadius: BorderRadius.circular(AppRadius.cardSmall),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s4,
            children: [
              Text(
                _status(),
                style: text.labelMedium?.copyWith(
                  // Kuning untuk posisi yang belum boleh dipakai.
                  color: location.isReady
                      ? AppColors.watermarkStatus
                      : AppColors.draftLine,
                ),
              ),
              if (fix != null) ...[
                Text(
                  positionText(fix.position),
                  style: text.titleMedium?.copyWith(color: AppColors.paper),
                ),
                if (gridText(fix.position) case final grid?)
                  Text(grid, style: detail),
                Text(zonedDateText(fix.measuredAt), style: detail),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Memilih tulisan mutu GPS.
  String _status() {
    final fix = location.fix;
    if (fix == null) {
      return location.failure == null
          ? 'Mencari posisi GPS'
          : 'Belum ada posisi GPS';
    }
    final name = location.isApproximate
        ? 'Lokasi perkiraan'
        : location.isFresh
        ? 'GPS aktif'
        : 'Posisi lama';
    return '$name   ${accuracyText(fix.accuracy)}';
  }
}
