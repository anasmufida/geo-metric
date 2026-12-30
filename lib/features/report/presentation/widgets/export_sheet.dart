import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../../shared/widgets/inputs/app_check_row.dart';
import '../../../../shared/widgets/sheets/app_bottom_sheet.dart';
import '../../domain/models/export_batch.dart';
import '../../domain/models/report_snapshot.dart';
import '../../report_text.dart';
import '../providers/export_controller.dart';
import '../providers/export_state.dart';

// Satu-satunya pintu ekspor: pilih format, tunggu, lalu simpan atau bagikan.
class ExportSheet extends ConsumerStatefulWidget {
  // Dibuka lewat show.
  const ExportSheet._({required this.parcelId, required this.report});

  // Identitas bidang yang diekspor.
  final String parcelId;

  // Laporan yang sedang dilihat. Null jika dibuka dari Detail.
  final ReportSnapshot? report;

  // Membuka sheet. Hilangnya sheet saat berkas dibuat berarti batal.
  static Future<void> show(
    BuildContext context, {
    required String parcelId,
    ReportSnapshot? report,
  }) => AppBottomSheet.show<void>(
    context: context,
    builder: (_) => ExportSheet._(parcelId: parcelId, report: report),
  );

  // Membuat tempat menyimpan pilihan foto.
  @override
  ConsumerState<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<ExportSheet> {
  // Tanda foto dokumentasi ikut di berkas.
  var _includesPhotos = true;

  // Letak tombol Bagikan, dibutuhkan iPad.
  final _shareKey = GlobalKey();

  // Pengatur ekspor.
  ExportController get _controller =>
      ref.read(exportControllerProvider.notifier);

  // Memulai pembuatan berkas.
  void _start(ExportChoice choice) => _controller.start(
    choice,
    parcelId: widget.parcelId,
    report: widget.report,
    includesPhotos: _includesPhotos,
  );

  // Membagikan dari letak tombolnya.
  void _share() {
    final box = _shareKey.currentContext?.findRenderObject() as RenderBox?;
    _controller.share(
      origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    );
  }

  // Memilih isi sheet sesuai keadaan ekspor.
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(exportControllerProvider);
    return PopScope(
      // Sheet mengecil setelah format dipilih, jadi ketukan ganda bisa jatuh
      // di luarnya. Ekspor hanya batal lewat tombol Batalkan.
      canPop: state is! ExportRunning,
      child: _content(state),
    );
  }

  // Isi sheet untuk setiap keadaan.
  Widget _content(ExportState state) => switch (state) {
    ExportChoosing(:final wasCancelled) => _choices(wasCancelled),
    ExportRunning(:final choice, :final stage) => _progress(choice, stage),
    final ExportReady ready => _ready(ready),
    ExportFailed(:final choice, :final failure) => AppBottomSheet(
      title: 'Ekspor gagal',
      primaryAction: AppButton(
        label: 'Coba lagi',
        onPressed: () => _start(choice),
      ),
      secondaryAction: AppButton(
        label: 'Pilih format lain',
        variant: AppButtonVariant.text,
        onPressed: _controller.chooseAgain,
      ),
      child: StatusBanner(
        tone: StatusTone.error,
        message: reportFailureText(failure),
      ),
    ),
  };

  // Pilihan format, foto, dan pemberitahuan isi berkas.
  Widget _choices(bool wasCancelled) => AppBottomSheet(
    title: 'Ekspor & Bagikan',
    description:
        'Berkas berisi koordinat lokasi, batas, dan ukuran bidang'
        '${_includesPhotos && _mayHavePhotos ? ', beserta fotonya' : ''}. '
        'Belum dibagikan sampai Anda memilih tujuannya.',
    secondaryAction: AppButton(
      label: 'Batal',
      variant: AppButtonVariant.text,
      onPressed: () => AppBottomSheet.close<void>(context),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        if (wasCancelled)
          const StatusBanner(
            tone: StatusTone.info,
            message: 'Ekspor dibatalkan. Tidak ada berkas yang disimpan.',
          ),
        for (final choice in ExportChoice.values)
          AppListTile(
            icon: switch (choice) {
              ExportChoice.both => AppIcons.documentsBoldDuotone,
              ExportChoice.pdf => AppIcons.documentTextBoldDuotone,
              ExportChoice.kmz => AppIcons.rulerAngularBoldDuotone,
            },
            title: _choiceTitle(choice),
            subtitle: switch (choice) {
              ExportChoice.both => 'Laporan dan batas untuk Google Earth',
              ExportChoice.pdf => 'Laporan dengan foto dan koordinat',
              ExportChoice.kmz => 'Batas dan dokumentasi lapangan',
            },
            onTap: () => _start(choice),
          ),
        if (_mayHavePhotos)
          AppCheckRow(
            label: 'Sertakan foto dokumentasi',
            value: _includesPhotos,
            onChanged: (value) => setState(() => _includesPhotos = value),
          ),
      ],
    ),
  );

  // Dari Detail, jumlah fotonya baru diketahui saat laporan disusun.
  bool get _mayHavePhotos => widget.report?.photos.isNotEmpty ?? true;

  // Nama setiap pilihan.
  static String _choiceTitle(ExportChoice choice) => switch (choice) {
    ExportChoice.both => 'PDF dan KMZ',
    ExportChoice.pdf => 'PDF saja',
    ExportChoice.kmz => 'KMZ saja',
  };

  // Langkah yang sedang berjalan beserta tombol berhenti.
  Widget _progress(ExportChoice choice, ExportStage stage) => AppBottomSheet(
    title: 'Membuat ${_choiceTitle(choice).replaceAll(' saja', '')}',
    primaryAction: AppButton(
      label: switch (stage) {
        ExportStage.preparing => 'Menyiapkan data',
        ExportStage.generating => 'Menyusun berkas',
        ExportStage.writing => 'Menulis berkas',
      },
      isLoading: true,
      onPressed: null,
    ),
    secondaryAction: AppButton(
      label: 'Batalkan',
      variant: AppButtonVariant.text,
      onPressed: _controller.cancel,
    ),
    child: const StatusBanner(
      tone: StatusTone.info,
      message: 'Biarkan aplikasi terbuka sampai selesai.',
    ),
  );

  // Berkas jadi. Tidak ada yang dikirim sebelum tombolnya ditekan.
  Widget _ready(ExportReady ready) {
    final batch = ready.batch;
    final (tone, message) = _noticeOf(ready);
    return AppBottomSheet(
      title: 'Siap dibagikan',
      primaryAction: AppButton(
        key: _shareKey,
        label: 'Bagikan',
        onPressed: ready.isBusy ? null : _share,
      ),
      secondaryAction: AppButton(
        label: 'Tutup',
        variant: AppButtonVariant.text,
        onPressed: () => AppBottomSheet.close<void>(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          StatusBanner(tone: tone, message: message),
          if (batch.skippedPhotos > 0)
            StatusBanner(
              tone: StatusTone.warning,
              message:
                  '${batch.skippedPhotos} foto tidak bisa dibaca. '
                  'Berkas menandainya tanpa gambar.',
            ),
          for (final path in batch.paths)
            AppListTile(
              icon: path.endsWith('.pdf')
                  ? AppIcons.documentTextBoldDuotone
                  : AppIcons.rulerAngularBoldDuotone,
              title: path.split('/').last,
            ),
          AppButton(
            label: 'Simpan ke perangkat',
            variant: AppButtonVariant.secondary,
            onPressed: ready.isBusy ? null : _controller.save,
          ),
        ],
      ),
    );
  }

  // Kabar terakhir. Berbagi tidak pernah disebut terkirim atau diterima.
  static (StatusTone, String) _noticeOf(ExportReady ready) =>
      switch (ready.notice) {
        null => (
          StatusTone.info,
          'Berkas berisi koordinat lokasi. Bagikan ke orang yang tepat.',
        ),
        HandoffNotice.saved => (
          StatusTone.success,
          'Berkas tersimpan di tempat yang Anda pilih.',
        ),
        HandoffNotice.partlySaved => (
          StatusTone.warning,
          'Baru sebagian berkas yang tersimpan.',
        ),
        HandoffNotice.handedOver => (
          StatusTone.info,
          'Berkas diserahkan ke aplikasi pilihan Anda. '
              'Periksa hasilnya di sana.',
        ),
        HandoffNotice.dismissed => (
          StatusTone.info,
          'Belum disimpan atau dibagikan. Berkasnya masih siap.',
        ),
        HandoffNotice.failed => (
          StatusTone.error,
          'Berkas belum bisa diserahkan. Coba lagi.',
        ),
      };
}
