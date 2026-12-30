import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../geotag/presentation/widgets/photo_pin.dart';
import '../photo_choice.dart';

// Penanda titik foto yang bisa dipilih menjadi sudut bidang.
class PhotoChoiceLayer extends StatelessWidget {
  // Kedua data wajib dikirim.
  const PhotoChoiceLayer({
    super.key,
    required this.choices,
    required this.onTap,
  });

  // Penanda yang digambar, dari yang paling bawah.
  final List<PhotoChoice> choices;

  // Aksi saat ditekan, dengan identitas fotonya. Null saat meninjau.
  final ValueChanged<String>? onTap;

  // Menyusun semua penanda.
  @override
  Widget build(BuildContext context) => MarkerLayer(
    markers: [
      for (final choice in choices)
        Marker(
          key: ValueKey(choice.photoId),
          point: choice.point,
          width: PhotoPin.touchSize,
          height: PhotoPin.touchSize,
          child: PhotoPin(
            label: '${choice.name}, ${choice.status}',
            // Angka adalah urutan sudut, bukan nomor titik foto.
            badge: '${choice.order ?? '+'}',
            color: choice.isDeleted
                ? AppColors.error
                : choice.order != null
                ? AppColors.gps
                : choice.isEstimate
                ? AppColors.accent
                : AppColors.success,
            isEstimate: choice.isEstimate,
            isSelected: choice.order != null,
            onTap: onTap == null ? null : () => onTap!(choice.photoId),
          ),
        ),
    ],
  );
}
