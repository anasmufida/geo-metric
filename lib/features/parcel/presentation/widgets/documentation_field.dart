import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../domain/models/documentation_scan.dart';
import '../../domain/models/parcel_method.dart';
import '../pages/documentation_page.dart';
import '../providers/documentation_provider.dart';

// Baris di tinjauan untuk memilih foto dokumentasi draf.
class DocumentationField extends ConsumerWidget {
  // Cara membuat bidang wajib dikirim.
  const DocumentationField({super.key, required this.method});

  // Cara bidang dibuat, menentukan draf yang diperiksa.
  final ParcelMethod method;

  // Menyusun baris dengan jumlah foto terpilih.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scan = ref.watch(draftScanProvider(method));
    final chosen = ref.watch(chosenDocumentationProvider(method)).length;
    final isReady = scan.hasError || scan.hasValue;
    return AppListTile(
      icon: AppIcons.cameraBoldDuotone,
      title: 'Foto dokumentasi',
      subtitle: _status(scan, chosen),
      onTap: isReady ? () => _choose(context, ref) : null,
    );
  }

  // Tulisan keadaan foto. Kegagalan tidak ditulis sebagai kosong.
  static String _status(AsyncValue<DocumentationScan> scan, int chosen) {
    if (scan.hasError) return 'Foto belum bisa diperiksa';
    final total = scan.value?.candidates.length;
    return switch (total) {
      null => 'Memeriksa foto di bidang ini',
      0 => 'Tidak ada foto di bidang ini',
      _ when chosen == 0 => '$total foto bisa dipilih',
      _ => '$chosen dari $total foto dipilih',
    };
  }

  // Membuka daftar foto. Pilihannya baru disimpan bersama bidangnya.
  void _choose(BuildContext context, WidgetRef ref) {
    // Tekanan ganda tidak membuka dua halaman.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final choice = ref.read(documentationChoiceProvider(method).notifier);
    DocumentationPage.open(
      context,
      watchScan: (ref) => ref.watch(draftScanProvider(method)),
      initial: ref.read(chosenDocumentationProvider(method)),
      allowsEmpty: true,
      submitLabel: (count) =>
          count == 0 ? 'Tanpa foto dokumentasi' : 'Pakai $count foto',
      onSubmit: (photoIds) async => choice.choose(photoIds),
    );
  }
}
