import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/text/date_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_chip.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../../shared/widgets/sheets/confirm_sheet.dart';
import '../../../geotag/presentation/providers/photo_providers.dart';
import '../../../geotag/presentation/widgets/photo_image.dart';
import '../../../geotag/presentation/widgets/photo_tile.dart';
import '../../domain/models/documentation_photo.dart';
import '../../domain/models/parcel_failure.dart';
import '../pages/documentation_page.dart';
import '../parcel_text.dart';
import '../providers/documentation_provider.dart';
import '../providers/parcel_providers.dart';

// Daftar foto dokumentasi satu bidang tersimpan, beserta tambah dan lepas.
class ParcelDocumentation extends ConsumerStatefulWidget {
  // Semua data wajib dikirim.
  const ParcelDocumentation({
    super.key,
    required this.parcelId,
    required this.onOpenPhoto,
  });

  // Identitas bidang.
  final String parcelId;

  // Aksi membuka titik foto. Null selama bidang sedang dihapus.
  final ValueChanged<String>? onOpenPhoto;

  // Membuat tempat menyimpan jumlah baris dan kegagalan.
  @override
  ConsumerState<ParcelDocumentation> createState() =>
      _ParcelDocumentationState();
}

class _ParcelDocumentationState extends ConsumerState<ParcelDocumentation> {
  // Banyaknya baris yang ditambah setiap kali diminta.
  static const _step = 5;

  // Banyaknya baris yang tampil. Dibatasi supaya gambar tidak dibaca semua.
  var _limit = _step;

  // Foto yang sedang dilepas. Null jika tidak ada.
  String? _removing;

  // Kegagalan melepas foto. Null jika tidak ada.
  ParcelFailure? _failure;

  // Membuka pilihan foto, lalu menautkannya.
  void _add() {
    // Tekanan ganda tidak membuka dua halaman.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final id = widget.parcelId;
    final repository = ref.read(parcelRepositoryProvider);
    setState(() => _failure = null);
    DocumentationPage.open(
      context,
      watchScan: (ref) => ref.watch(parcelScanProvider(id)),
      allowsEmpty: false,
      submitLabel: (count) =>
          count == 0 ? 'Tautkan foto' : 'Tautkan $count foto',
      onSubmit: (photoIds) => repository.addDocumentation(id, photoIds),
    );
  }

  // Melepas satu foto setelah disetujui. Titik fotonya tidak dihapus.
  Future<void> _remove(DocumentationPhoto photo) async {
    if (_removing != null) return;
    final repository = ref.read(parcelRepositoryProvider);
    final isAccepted = await ConfirmSheet.show(
      context: context,
      title: 'Lepas foto dari bidang?',
      description:
          '${photo.name} tidak lagi menjadi dokumentasi bidang ini. '
          'Titik foto dan berkasnya tetap tersimpan.',
      confirmLabel: 'Lepas dari Bidang',
    );
    if (!isAccepted || !mounted) return;
    setState(() {
      _removing = photo.photoId;
      _failure = null;
    });
    ParcelFailure? failed;
    try {
      await repository.removeDocumentation(widget.parcelId, photo.photoId);
    } on ParcelFailure catch (failure) {
      // Relasinya masih ada, jadi fotonya tetap tampil.
      failed = failure;
    }
    if (!mounted) return;
    setState(() {
      _removing = null;
      _failure = failed;
    });
  }

  // Menyusun judul, daftar, dan tombol tambah.
  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(documentationProvider(widget.parcelId));
    final photos = saved.hasError ? null : saved.value;
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        Row(
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text('Foto dokumentasi', style: text.titleMedium),
              ),
            ),
            if (photos != null && photos.isNotEmpty)
              Text('${photos.length} foto', style: muted),
          ],
        ),
        if (_failure case final failure?)
          StatusBanner(
            tone: StatusTone.error,
            message: parcelFailureText(failure),
          ),
        if (saved.hasError)
          const StatusBanner(
            tone: StatusTone.error,
            message: 'Foto dokumentasi belum bisa dibaca.',
          )
        else if (photos == null)
          Text('Membuka foto dokumentasi', style: muted)
        else if (photos.isEmpty)
          Text('Belum ada foto yang ditautkan.', style: muted)
        else
          for (final photo in photos.take(_limit)) _row(photo),
        if (photos != null && photos.length > _limit)
          AppChip(
            label: 'Tampilkan ${photos.length - _limit} foto lagi',
            onTap: () => setState(() => _limit += _step),
          ),
        if (photos != null)
          AppChip(
            label: 'Tambah Foto',
            icon: AppIcons.addLinear,
            onTap: widget.onOpenPhoto == null ? null : _add,
          ),
      ],
    );
  }

  // Menyusun satu foto. Menekannya membuka Detail titik foto.
  Widget _row(DocumentationPhoto photo) {
    final open = widget.onOpenPhoto;
    final isMissing = switch (ref.watch(photoFileProvider(photo.fileName))) {
      AsyncData(value: null) => true,
      _ => false,
    };
    return AppListTile(
      key: ValueKey(photo.photoId),
      leading: SavedPhotoImage(
        fileName: photo.fileName,
        decodeSide: PhotoTile.decodeSide,
        showsMessage: false,
      ),
      title: photo.name,
      subtitle: dateText(photo.capturedAt),
      meta: isMissing ? 'Berkas foto tidak ada' : null,
      trailing: AppIconButton(
        icon: AppIcons.minusLinear,
        semanticLabel: 'Lepas ${photo.name} dari Bidang',
        size: AppIconButtonSize.small,
        onPressed: open == null || _removing != null
            ? null
            : () => _remove(photo),
      ),
      onTap: open == null ? null : () => open(photo.photoId),
    );
  }
}
