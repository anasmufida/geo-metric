import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../platform/location/location_fix.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';

// Titik biru posisi pengguna dan lingkaran akurasinya.
class UserLocationLayer extends StatelessWidget {
  // Posisi wajib dikirim.
  const UserLocationLayer({
    super.key,
    required this.fix,
    this.label,
    this.labelColor = AppColors.ink,
  });

  // Posisi yang digambar.
  final LocationFix fix;

  // Tulisan di atas titik. Null jika halaman menulisnya di tempat lain.
  final String? label;

  // Warna tulisan.
  final Color labelColor;

  // Garis tengah lingkaran putih di belakang titik.
  static const _haloSize = 34.0;

  // Garis tengah titik biru.
  static const _coreSize = 12.0;

  // Ruang untuk tulisan, cukup sampai huruf dua kali lebih besar.
  static const _labelArea = Size(280, 96);

  // Menyusun lingkaran, titik, lalu tulisan.
  @override
  Widget build(BuildContext context) {
    final point = LatLng(fix.latitude, fix.longitude);
    return Stack(
      children: [
        // Tanpa akurasi dari HP, lingkaran tidak digambar.
        if (fix.accuracy case final accuracy?)
          CircleLayer(
            circles: [
              CircleMarker(
                point: point,
                radius: accuracy,
                // Jari-jari dalam meter, jadi ikut membesar saat diperbesar.
                useRadiusInMeter: true,
                color: AppColors.gps.withValues(alpha: 0.13),
                borderStrokeWidth: 1,
                borderColor: AppColors.gps.withValues(alpha: 0.25),
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            Marker(
              point: point,
              width: _haloSize,
              height: _haloSize,
              child: _dot(),
            ),
            if (label case final label?)
              Marker(
                point: point,
                width: _labelArea.width,
                height: _labelArea.height,
                // Letakkan di atas koordinat.
                alignment: Alignment.topCenter,
                child: _label(context, label),
              ),
          ],
        ),
      ],
    );
  }

  // Menyusun titik biru di atas lingkaran putih.
  Widget _dot() {
    return Semantics(
      label: 'Posisi saya',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.paper.withValues(alpha: 0.6),
          border: Border.all(color: AppColors.paper),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.gps,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(dimension: _coreSize),
          ),
        ),
      ),
    );
  }

  // Menyusun kapsul tulisan tepat di atas titik.
  Widget _label(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: _haloSize / 2 + AppSpacing.s4),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(AppRadius.thumbnail),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s8,
              vertical: AppSpacing.s4,
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: labelColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
