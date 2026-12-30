import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/text/date_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../../../shared/widgets/icons/app_icon.dart';
import '../../../geotag/presentation/providers/photo_providers.dart';
import '../../../geotag/presentation/widgets/photo_image.dart';
import '../../../geotag/presentation/widgets/photo_tile.dart';
import '../../domain/models/documentation_scan.dart';
import '../parcel_text.dart';

// Baris satu foto yang bisa dicentang sebagai dokumentasi.
class DocumentationCandidateTile extends ConsumerWidget {
  // Semua data wajib dikirim.
  const DocumentationCandidateTile({
    super.key,
    required this.candidate,
    required this.isChosen,
    required this.onTap,
  });

  // Foto yang ditampilkan.
  final DocumentationCandidate candidate;

  // Tanda foto sedang dicentang.
  final bool isChosen;

  // Aksi mencentang. Null selama sedang menyimpan.
  final VoidCallback? onTap;

  // Menyusun baris dengan gambar kecil dan tanda centang.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = candidate.photo;
    // Foto tanpa berkas tidak bisa mendokumentasikan apa pun.
    final isMissing = switch (ref.watch(photoFileProvider(photo.fileName))) {
      AsyncData(value: null) => true,
      _ => false,
    };
    final isChecked = isChosen || candidate.isLinked;
    final canTap = onTap != null && !candidate.isLinked && !isMissing;
    return MergeSemantics(
      child: Semantics(
        checked: isChecked,
        enabled: canTap,
        child: AppListTile(
          leading: SavedPhotoImage(
            fileName: photo.fileName,
            decodeSide: PhotoTile.decodeSide,
            showsMessage: false,
          ),
          title: photo.name,
          subtitle: dateText(photo.capturedAt),
          meta: [
            locationText(candidate.location),
            if (candidate.isLinked) 'Sudah tertaut',
            if (isMissing) 'Berkas foto tidak ada',
          ].join('  ·  '),
          trailing: AppIcon(
            icon: isChecked
                ? AppIcons.checkCircleLinear
                : AppIcons.circleLinear,
            size: AppSizes.iconMedium,
            color: canTap ? AppColors.ink : AppColors.muted,
          ),
          onTap: canTap ? onTap : null,
        ),
      ),
    );
  }
}
