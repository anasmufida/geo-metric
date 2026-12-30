import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/icons/app_icon.dart';
import '../providers/photo_providers.dart';

// Gambar dari berkas foto, dibaca seukuran tempatnya saja.
class SavedPhotoImage extends ConsumerWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const SavedPhotoImage({
    super.key,
    required this.fileName,
    required this.decodeSide,
    this.fit = BoxFit.cover,
    this.showsMessage = true,
  });

  // Nama berkas dari database.
  final String fileName;

  // Sisi terpanjang gambar di memori, dalam satuan layar.
  final double decodeSide;

  // Cara gambar mengisi tempatnya.
  final BoxFit fit;

  // Jika false, hanya ikon yang tampil saat gambar tidak ada.
  final bool showsMessage;

  // Menyusun gambar sesuai keadaan berkasnya.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(photoFileProvider(fileName));
    return switch (file) {
      AsyncData(value: final path?) => _image(context, path),
      AsyncData() => _problem(context, 'Berkas foto tidak ditemukan'),
      AsyncError() => _problem(context, 'Berkas foto tidak bisa dibuka'),
      _ => const SizedBox.expand(),
    };
  }

  // Membaca berkas. Foto rusak diganti penjelasan.
  Widget _image(BuildContext context, String path) {
    final side = (decodeSide * MediaQuery.devicePixelRatioOf(context)).ceil();
    return Image(
      image: ResizeImage(
        FileImage(File(path)),
        width: side,
        height: side,
        // Perbandingan sisi tetap, dan foto kecil tidak diperbesar.
        policy: ResizeImagePolicy.fit,
      ),
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      // Keterangan foto dibacakan oleh halaman.
      excludeFromSemantics: true,
      errorBuilder: (context, _, _) =>
          _problem(context, 'Berkas foto rusak dan tidak bisa ditampilkan'),
    );
  }

  // Menyusun pengganti gambar.
  Widget _problem(BuildContext context, String message) => Semantics(
    label: showsMessage ? null : message,
    child: ColoredBox(
      color: AppColors.surfaceMuted,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s8,
          children: [
            const AppIcon(
              icon: AppIcons.dangerTriangleLinear,
              size: AppSizes.iconMedium,
              color: AppColors.warning,
            ),
            if (showsMessage)
              Text(message, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ),
  );
}
