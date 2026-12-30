import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/text/date_text.dart';
import '../../../../core/text/measure_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_effects.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../../../shared/widgets/cards/facts_card.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../geotag/presentation/pages/photo_view_page.dart';
import '../../../geotag/presentation/widgets/photo_image.dart';
import '../../../geotag/presentation/widgets/photo_tile.dart';
import '../../../parcel/presentation/providers/parcel_providers.dart';
import '../../../parcel/presentation/widgets/draft_layout.dart';
import '../../../parcel/presentation/widgets/metrics_card.dart';
import '../../domain/models/report_failure.dart';
import '../../domain/models/report_photo.dart';
import '../../domain/models/report_snapshot.dart';
import '../../report_text.dart';
import '../providers/report_providers.dart';
import '../widgets/export_sheet.dart';
import '../widgets/location_qr_card.dart';
import '../widgets/report_sketch.dart';
import '../widgets/report_vertex_tile.dart';
import 'technical_notes_page.dart';

// Pratinjau laporan satu bidang. Isinya sama dengan berkas yang diekspor.
class ReportPage extends ConsumerStatefulWidget {
  // Identitas bidang wajib dikirim.
  const ReportPage({super.key, required this.parcelId});

  // Bidang yang dilaporkan.
  final String parcelId;

  // Membuat tempat menyimpan langkah yang tampil.
  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  // Tanda bagian koordinat dan foto sedang tampil.
  var _showsDetails = false;

  // Tekanan ganda tidak membuka dua halaman atau dua sheet.
  bool get _isCurrent => ModalRoute.of(context)?.isCurrent ?? true;

  // Membuka halaman di atas laporan.
  void _open(Widget page) {
    if (!_isCurrent) return;
    final duration = AppMotion.dissolveOf(context);
    Navigator.of(context).push<void>(
      PageRouteBuilder(
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        transitionsBuilder: (_, animation, _, page) =>
            FadeTransition(opacity: animation, child: page),
        pageBuilder: (_, _, _) => page,
      ),
    );
  }

  // Mengekspor laporan yang sedang dilihat, bukan membacanya ulang.
  void _export(ReportSnapshot report) {
    if (!_isCurrent) return;
    ExportSheet.show(context, parcelId: widget.parcelId, report: report);
  }

  // Memilih isi halaman sesuai keadaan laporan.
  @override
  Widget build(BuildContext context) {
    final loaded = ref.watch(reportProvider(widget.parcelId));
    final report = loaded.hasError || loaded.isLoading ? null : loaded.value;
    return PopScope(
      // Dari bagian kedua, kembali ke bagian pertama dulu.
      canPop: !_showsDetails,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _showsDetails = false);
      },
      child: DraftLayout(
        title: _showsDetails ? 'Koordinat dan foto' : 'Laporan bidang',
        onBack: () => Navigator.of(context).maybePop(),
        action: report == null
            ? null
            : _showsDetails
            ? AppButton(
                label: 'Ekspor & Bagikan',
                onPressed: () => _export(report),
              )
            : AppButton(
                label: 'Koordinat dan foto',
                onPressed: () => setState(() => _showsDetails = true),
              ),
        child: report == null
            ? _message(loaded)
            // Kunci berbeda, supaya setiap bagian mulai dari atas.
            : _showsDetails
            ? KeyedSubtree(
                key: const ValueKey('rincian'),
                child: _details(report),
              )
            : KeyedSubtree(
                key: const ValueKey('ringkasan'),
                child: _summary(report),
              ),
      ),
    );
  }

  // Pesan saat laporan sedang atau tidak bisa disusun.
  Widget _message(AsyncValue<ReportSnapshot> loaded) {
    if (loaded.isLoading) {
      return const LoadingState(title: 'Menyusun laporan');
    }
    final failure = switch (loaded.error) {
      final ReportFailure failure => failure,
      _ => ReportFailure.unreadable,
    };
    // Mencoba lagi hanya berguna saat penyimpanannya yang bermasalah.
    final canRetry = failure == ReportFailure.unreadable;
    return ErrorState(
      title: 'Laporan belum bisa dibuka',
      description: reportFailureText(failure),
      primaryAction: AppButton(
        label: canRetry ? 'Coba lagi' : 'Kembali',
        onPressed: canRetry ? _retry : () => Navigator.of(context).pop(),
      ),
    );
  }

  // Membuka ulang database, lalu menyusun laporan dari awal.
  void _retry() {
    reopenParcels(ref);
    ref.invalidate(reportProvider(widget.parcelId));
  }

  // Bagian pertama: ukuran, sketsa, dan letak.
  Widget _summary(ReportSnapshot report) {
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          Semantics(
            header: true,
            child: Text(report.name, style: text.headlineMedium),
          ),
          Text(
            disclaimerText,
            style: text.labelMedium?.copyWith(color: AppColors.error),
          ),
          MetricsCard.measured(
            area: report.measurement.area,
            perimeter: report.measurement.perimeter,
            vertexCount: report.vertices.length,
          ),
          FactsCard(
            rows: [
              (hectareText(report.measurement.area), reportMethodText(report)),
              (gridText(report), 'WGS84'),
              (photoCountText(report), meanAccuracyText(report)),
              ('Disimpan', dateText(report.createdAt)),
              ('Laporan dibuat', dateText(report.generatedAt)),
            ],
          ),
          for (final warning in report.warnings)
            StatusBanner(
              tone: StatusTone.warning,
              message: warningText(warning),
            ),
          ReportSketch(report: report),
          LocationQrCard(report: report),
          StatusBanner(
            tone: StatusTone.info,
            message: 'Catatan teknis dan batas laporan',
            onTap: () => _open(const TechnicalNotesPage()),
          ),
        ],
      ),
    );
  }

  // Bagian kedua: semua sudut dan foto. Barisnya dibuat saat hampir terlihat.
  Widget _details(ReportSnapshot report) {
    final text = Theme.of(context).textTheme;
    final vertices = report.vertices;
    Widget title(String value) =>
        Semantics(header: true, child: Text(value, style: text.titleMedium));
    const gap = SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s12));
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: title('${vertices.length} titik batas')),
        gap,
        SliverList.separated(
          itemCount: vertices.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s8),
          itemBuilder: (_, index) => ReportVertexTile(
            vertex: vertices[index],
            nextNumber: vertices[(index + 1) % vertices.length].number,
          ),
        ),
        gap,
        SliverToBoxAdapter(child: title(photoCountText(report))),
        gap,
        SliverList.separated(
          itemCount: report.photos.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s8),
          itemBuilder: (_, index) => _photo(report.photos[index]),
        ),
        gap,
        SliverToBoxAdapter(
          child: Text(
            'Estimasi survei HP, bukan pengukuran tanah resmi.',
            style: text.bodySmall?.copyWith(color: AppColors.muted),
          ),
        ),
      ],
    );
  }

  // Satu foto dokumentasi. Foto yang hilang tetap disebut.
  Widget _photo(ReportPhoto photo) => AppListTile(
    leading: SavedPhotoImage(
      fileName: photo.fileName,
      decodeSide: PhotoTile.decodeSide,
      showsMessage: false,
    ),
    title: photo.name,
    subtitle: '${dateText(photo.capturedAt)}  ·  ${photoAccuracyText(photo)}',
    meta: photoProblemText(photo.state),
    // Berkas yang hilang atau rusak tidak bisa dibuka.
    onTap: photo.isAvailable
        ? () => _open(PhotoViewPage(fileName: photo.fileName, name: photo.name))
        : null,
  );
}
