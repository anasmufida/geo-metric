import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../buttons/app_button.dart';
import '../feedback/status_banner.dart';
import '../sheets/app_bottom_sheet.dart';
import 'map_label.dart';

// Bagian bawah peta: pesan pemuatan dan kredit sumber peta.
class MapFooter extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const MapFooter({
    super.key,
    required this.attribution,
    required this.credit,
    required this.creditUrl,
    this.message,
    this.isMapEmpty = false,
    this.onRetry,
    this.notice,
    this.trailing,
  });

  // Kredit yang wajib terlihat.
  final String attribution;

  // Penjelasan sumber data saat kredit ditekan.
  final String credit;

  // Halaman ketentuan penyedia.
  final String creditUrl;

  // Pesan pemuatan. Null jika peta tampil lengkap.
  final String? message;

  // Tanda tidak ada tile yang tampil, jadi pesannya kesalahan.
  final bool isMapEmpty;

  // Aksi memuat ulang. Null selama peta masih dimuat.
  final VoidCallback? onRetry;

  // Pesan tambahan milik halaman, di atas pesan peta.
  final Widget? notice;

  // Isi di kanan kredit, misalnya skala.
  final Widget? trailing;

  // Menyusun tampilan.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (notice case final notice?)
          Padding(
            // Beri jarak hanya jika ada pesan peta di bawahnya.
            padding: EdgeInsets.only(
              bottom: message == null ? 0 : AppSpacing.s8,
            ),
            child: notice,
          ),
        if (message case final message?)
          StatusBanner(
            tone: switch (onRetry) {
              null => StatusTone.info,
              _ when isMapEmpty => StatusTone.error,
              _ => StatusTone.warning,
            },
            message: message,
            onTap: onRetry,
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: AppSpacing.s8,
          children: [
            // Kredit panjang turun baris.
            Flexible(
              child: MapLabel(
                onTap: () => _showCredit(context),
                child: Text(attribution),
              ),
            ),
            ?trailing,
          ],
        ),
      ],
    );
  }

  // Menjelaskan sumber data peta.
  void _showCredit(BuildContext context) {
    AppBottomSheet.show<void>(
      context: context,
      builder: (context) => AppBottomSheet(
        title: 'Sumber peta',
        description: credit,
        primaryAction: AppButton(
          label: 'Tutup',
          onPressed: () => AppBottomSheet.close(context),
        ),
        // Alamat bisa disalin karena aplikasi belum bisa membuka browser.
        child: SelectableText(
          creditUrl,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
