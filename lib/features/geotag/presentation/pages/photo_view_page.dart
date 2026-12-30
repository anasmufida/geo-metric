import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../widgets/photo_image.dart';

// Foto selebar layar yang bisa diperbesar dengan dua jari.
class PhotoViewPage extends StatelessWidget {
  // Semua data wajib dikirim.
  const PhotoViewPage({super.key, required this.fileName, required this.name});

  // Nama berkas foto.
  final String fileName;

  // Nama titik, dibacakan oleh pembaca layar.
  final String name;

  // Perbesaran paling besar.
  static const _maxScale = 5.0;

  // Menyusun foto dan tombol kembali.
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.navActive,
    body: Stack(
      // Penuhi layar. Tanpa ini, foto mengecil seukuran tombol.
      fit: StackFit.expand,
      children: [
        Semantics(
          image: true,
          label: 'Foto $name',
          child: InteractiveViewer(
            maxScale: _maxScale,
            child: SavedPhotoImage(
              fileName: fileName,
              fit: BoxFit.contain,
              // Cukup tajam saat diperbesar, tanpa melewati ukuran berkas.
              decodeSide: MediaQuery.sizeOf(context).longestSide * 1.5,
            ),
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.all(AppSpacing.s16),
          child: Align(
            alignment: Alignment.topLeft,
            child: AppIconButton(
              icon: AppIcons.altArrowLeftLinear,
              semanticLabel: 'Kembali',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ],
    ),
  );
}
