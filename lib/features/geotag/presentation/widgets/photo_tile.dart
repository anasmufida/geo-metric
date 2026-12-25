import 'package:flutter/material.dart';

import '../../../../core/platform/location/location_text.dart';
import '../../../../core/text/date_text.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../domain/models/photo_point.dart';
import '../geotag_text.dart';
import 'photo_image.dart';

// Baris satu titik foto, dipakai Riwayat dan sheet hapus.
class PhotoTile extends StatelessWidget {
  // Titik wajib dikirim.
  const PhotoTile({super.key, required this.photo, this.onTap});

  // Titik yang ditampilkan.
  final PhotoPoint photo;

  // Aksi saat ditekan. Null jika hanya menampilkan isi.
  final VoidCallback? onTap;

  // Sisi panjang foto 16:9 yang sisi pendeknya memenuhi kotak.
  static const _decodeSide = AppSizes.thumbnail * 16 / 9;

  // Menyusun baris.
  @override
  Widget build(BuildContext context) => AppListTile(
    leading: SavedPhotoImage(
      fileName: photo.fileName,
      decodeSide: _decodeSide,
      showsMessage: false,
    ),
    title: photo.name,
    subtitle: positionText(photo.position),
    meta:
        '${photoMethodText(photo.method)}  ·  ${accuracyText(photo.accuracy)}'
        '  ·  ${dateText(photo.capturedAt)}',
    onTap: onTap,
  );
}
