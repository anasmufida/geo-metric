import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../domain/models/parcel_corner.dart';
import '../../domain/models/vertex_source.dart';

// Daftar titik foto asal setiap sudut bidang tersimpan.
class ParcelSources extends StatelessWidget {
  // Semua data wajib dikirim.
  const ParcelSources({
    super.key,
    required this.corners,
    required this.names,
    required this.onOpenPhoto,
  });

  // Sudut menurut urutan batas.
  final List<ParcelCorner> corners;

  // Nama titik foto yang masih ada, menurut identitasnya.
  final Map<String, String> names;

  // Aksi membuka titik foto. Null selama bidang sedang dihapus.
  final ValueChanged<String>? onOpenPhoto;

  // Menyusun satu baris untuk satu sudut.
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s8,
    children: [
      Semantics(
        header: true,
        child: Text(
          'Asal titik',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      for (final (index, ParcelCorner(:source)) in corners.indexed)
        _row(index + 1, source),
    ],
  );

  // Menyusun baris menurut keadaan asalnya.
  Widget _row(int number, VertexSource source) => switch (source) {
    PhotoSource(photoId: final photoId?) => AppListTile(
      icon: AppIcons.cameraBoldDuotone,
      title: 'Titik $number',
      // Nama belum terbaca tidak berarti titik fotonya sudah dihapus.
      subtitle: names[photoId] ?? 'Titik foto',
      meta: source.isEstimate ? 'Estimasi posisi objek' : null,
      onTap: onOpenPhoto == null ? null : () => onOpenPhoto!(photoId),
    ),
    PhotoSource() => AppListTile(
      icon: AppIcons.cameraBoldDuotone,
      title: 'Titik $number',
      subtitle: 'Titik foto sudah dihapus. Letak titik ini tetap.',
      // Caranya disalin ke sudut, jadi masih diketahui.
      meta: source.isEstimate ? 'Estimasi posisi objek' : null,
    ),
    ManualSource() => AppListTile(
      icon: AppIcons.rulerAngularBoldDuotone,
      title: 'Titik $number',
      subtitle: 'Ditandai di peta',
    ),
  };
}
