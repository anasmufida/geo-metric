import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/file_handoff/file_handoff.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../domain/models/export_batch.dart';
import '../../domain/models/report_failure.dart';
import '../../domain/models/report_snapshot.dart';
import 'export_state.dart';
import 'report_providers.dart';

// Ekspor milik satu sheet. Dibuang bersama sheetnya.
final exportControllerProvider =
    NotifierProvider.autoDispose<ExportController, ExportState>(
      ExportController.new,
    );

// Pengatur pembuatan, penyimpanan, dan berbagi berkas.
class ExportController extends Notifier<ExportState> {
  // Tombol berhenti ekspor yang sedang berjalan. Null jika tidak ada.
  ExportCancellation? _cancellation;

  // Menutup sheet ikut menghentikan pekerjaannya.
  @override
  ExportState build() {
    ref.onDispose(() => _cancellation?.request());
    return const ExportChoosing();
  }

  // Membuat berkas. Tekanan ganda diabaikan. Laporan dibaca dari database
  // jika belum dibekukan oleh pratinjau.
  Future<void> start(
    ExportChoice choice, {
    required String parcelId,
    required ReportSnapshot? report,
    required bool includesPhotos,
  }) async {
    if (state is ExportRunning) return;
    final repository = ref.read(reportRepositoryProvider);
    final cancellation = _cancellation = ExportCancellation();
    state = ExportRunning(choice, ExportStage.preparing);
    // Hasil ekspor lama tidak boleh menimpa keadaan ekspor yang baru.
    bool isActive() => ref.mounted && identical(_cancellation, cancellation);
    try {
      final frozen = report ?? await repository.prepare(parcelId);
      final batch = await repository.export(
        frozen,
        choice,
        includesPhotos: includesPhotos,
        cancellation: cancellation,
        onStage: (stage) {
          if (isActive() && !cancellation.isRequested) {
            state = ExportRunning(choice, stage);
          }
        },
      );
      if (isActive()) state = ExportReady(batch);
    } on ExportCancelled {
      if (isActive()) state = const ExportChoosing(wasCancelled: true);
    } on ReportFailure catch (failure) {
      if (isActive()) state = ExportFailed(choice, failure);
    }
  }

  // Menghentikan pembuatan berkas dan langsung kembali ke pilihan.
  void cancel() {
    if (state is! ExportRunning) return;
    _cancellation?.request();
    _cancellation = null;
    state = const ExportChoosing(wasCancelled: true);
  }

  // Kembali ke pilihan format setelah gagal.
  void chooseAgain() {
    if (state is ExportFailed) state = const ExportChoosing();
  }

  // Membuka lembar berbagi milik sistem.
  Future<void> share({Rect? origin}) => _handOff(
    (files, paths) async => switch (await files.share(paths, origin: origin)) {
      ShareOutcome.handedOver => HandoffNotice.handedOver,
      ShareOutcome.dismissed => HandoffNotice.dismissed,
      // Tidak ada kabar lebih baik daripada kabar yang salah.
      ShareOutcome.unknown => null,
    },
  );

  // Menyalin berkas ke tempat pilihan pengguna.
  Future<void> save() => _handOff((files, paths) async {
    final saved = await files.save(paths);
    return switch (saved) {
      0 => HandoffNotice.dismissed,
      _ when saved < paths.length => HandoffNotice.partlySaved,
      _ => HandoffNotice.saved,
    };
  });

  // Menjalankan satu tindakan pada satu waktu. Berkasnya tetap ada
  // walaupun tindakannya gagal.
  Future<void> _handOff(
    Future<HandoffNotice?> Function(FileHandoff files, List<String> paths)
    action,
  ) async {
    final ready = state;
    if (ready is! ExportReady || ready.isBusy) return;
    final files = ref.read(fileHandoffProvider);
    state = ExportReady(ready.batch, isBusy: true);
    HandoffNotice? notice;
    try {
      notice = await action(files, ready.batch.paths);
    } on HandoffFailure {
      notice = HandoffNotice.failed;
    }
    if (ref.mounted) state = ExportReady(ready.batch, notice: notice);
  }
}
