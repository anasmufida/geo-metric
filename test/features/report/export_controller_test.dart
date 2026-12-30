import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/platform/file_handoff/file_handoff.dart';
import 'package:geo_metric/core/providers/infrastructure_providers.dart';
import 'package:geo_metric/features/report/domain/models/export_batch.dart';
import 'package:geo_metric/features/report/domain/models/report_failure.dart';
import 'package:geo_metric/features/report/domain/models/report_snapshot.dart';
import 'package:geo_metric/features/report/presentation/providers/export_controller.dart';
import 'package:geo_metric/features/report/presentation/providers/export_state.dart';
import 'package:geo_metric/features/report/presentation/providers/report_providers.dart';

import 'report_fixture.dart';

void main() {
  late FakeReportRepository reports;
  late FakeFileHandoff files;
  late ProviderContainer container;
  late ProviderSubscription<ExportState> listening;

  setUp(() {
    reports = FakeReportRepository(rectangleReport());
    files = FakeFileHandoff();
    container = ProviderContainer.test(
      overrides: [
        reportRepositoryProvider.overrideWithValue(reports),
        fileHandoffProvider.overrideWithValue(files),
      ],
    );
    listening = container.listen(exportControllerProvider, (_, _) {});
  });

  ExportState state() => container.read(exportControllerProvider);
  ExportController controller() =>
      container.read(exportControllerProvider.notifier);
  Future<void> start([ReportSnapshot? report]) => controller().start(
    ExportChoice.both,
    parcelId: 'a',
    report: report,
    includesPhotos: true,
  );

  test('pratinjau mengekspor laporan yang sama persis', () async {
    final report = rectangleReport();
    await start(report);
    expect(reports.prepared, 0);
    expect(reports.exports.single.report, same(report));
    expect((state() as ExportReady).batch.paths, hasLength(2));
    // Selesai membuat berkas tidak pernah langsung membagikannya.
    expect(files.shared, isEmpty);
  });

  test('dari Detail, laporannya disusun lebih dulu', () async {
    await start();
    expect(reports.prepared, 1);
    expect(state(), isA<ExportReady>());
  });

  test('tekanan ganda hanya membuat satu ekspor', () async {
    reports.exportGate = Completer();
    final first = start();
    await start();
    reports.exportGate!.complete();
    await first;
    expect(reports.exports, hasLength(1));
  });

  test('gagal, lalu dicoba lagi', () async {
    reports.exportFailure = ReportFailure.storageFull;
    await start();
    final failed = state() as ExportFailed;
    expect(
      (failed.choice, failed.failure),
      (ExportChoice.both, ReportFailure.storageFull),
    );
    reports.exportFailure = null;
    await start();
    expect(state(), isA<ExportReady>());
  });

  test('batal langsung kembali ke pilihan', () async {
    reports.exportGate = Completer();
    final running = start(rectangleReport());
    await pumpEventQueue();
    expect((state() as ExportRunning).stage, ExportStage.generating);
    controller().cancel();
    expect((state() as ExportChoosing).wasCancelled, isTrue);
    await running;
    expect(reports.cancellations.single.isRequested, isTrue);
    expect((state() as ExportChoosing).wasCancelled, isTrue);
  });

  test('ekspor yang dibatalkan tidak menimpa ekspor berikutnya', () async {
    reports.prepareGate = Completer();
    final cancelled = start();
    controller().cancel();
    final report = rectangleReport();
    await start(report);
    expect(state(), isA<ExportReady>());
    final ready = state();
    reports.prepareGate!.complete();
    await cancelled;
    expect(state(), same(ready));
  });

  test('menutup sheet menghentikan ekspor', () async {
    reports.exportGate = Completer();
    final running = start(rectangleReport());
    await pumpEventQueue();
    listening.close();
    await container.pump();
    await running;
    expect(reports.cancellations.single.isRequested, isTrue);
  });

  group('berkas jadi', () {
    setUp(start);
    HandoffNotice? notice() => (state() as ExportReady).notice;

    test('jawaban lembar berbagi tidak dilebih-lebihkan', () async {
      for (final (outcome, expected) in [
        (ShareOutcome.handedOver, HandoffNotice.handedOver),
        (ShareOutcome.dismissed, HandoffNotice.dismissed),
        (ShareOutcome.unknown, null),
      ]) {
        files.outcome = outcome;
        await controller().share();
        expect(notice(), expected);
      }
      expect(files.shared, hasLength(3));
    });

    test('hasil penyimpanan menurut jumlah berkasnya', () async {
      for (final (saved, expected) in [
        (0, HandoffNotice.dismissed),
        (1, HandoffNotice.partlySaved),
        (2, HandoffNotice.saved),
      ]) {
        files.saved = saved;
        await controller().save();
        expect(notice(), expected);
      }
    });

    test('gagal dibagikan: berkasnya tetap siap', () async {
      files.isBroken = true;
      await controller().share();
      expect(notice(), HandoffNotice.failed);
      files.isBroken = false;
      await controller().share();
      expect(notice(), HandoffNotice.handedOver);
    });

    test('hanya satu tampilan sistem yang terbuka', () async {
      files.gate = Completer();
      final sharing = controller().share();
      expect((state() as ExportReady).isBusy, isTrue);
      await controller().share();
      await controller().save();
      files.gate!.complete();
      await sharing;
      expect(files.shared, hasLength(1));
      expect(files.stored, isEmpty);
      expect((state() as ExportReady).isBusy, isFalse);
    });
  });
}
