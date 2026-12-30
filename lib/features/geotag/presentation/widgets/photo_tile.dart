import 'package:flutter/material.dart';

import '../../../../core/platform/location/location_text.dart';
import '../../../../core/text/date_text.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../domain/models/photo_point.dart';
import '../geotag_text.dart';
import '../offset_text.dart';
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
  static const decodeSide = AppSizes.thumbnail * 16 / 9;

  // Menyusun baris.
  @override
  Widget build(BuildContext context) => AppListTile(
    leading: SavedPhotoImage(
      fileName: photo.fileName,
      decodeSide: decodeSide,
      showsMessage: false,
    ),
    title: photo.name,
    subtitle: positionText(photo.position),
    meta: [
      photoMethodText(photo.method),
      // Akurasi GPS milik HP, jadi tidak ditampilkan untuk estimasi.
      switch (photo.offset) {
        null => accuracyText(photo.accuracy),
        final offset => offsetReachText(offset),
      },
      dateText(photo.capturedAt),
    ].join('  ·  '),
    onTap: onTap,
  );
}
