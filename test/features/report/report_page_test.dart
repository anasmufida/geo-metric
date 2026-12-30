import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/providers/database_provider.dart';
import 'package:geo_metric/core/providers/infrastructure_providers.dart';
import 'package:geo_metric/core/theme/app_theme.dart';
import 'package:geo_metric/features/geotag/presentation/pages/photo_view_page.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';
import 'package:geo_metric/features/report/domain/models/export_batch.dart';
import 'package:geo_metric/features/report/domain/models/report_failure.dart';
import 'package:geo_metric/features/report/domain/models/report_photo.dart';
import 'package:geo_metric/features/report/presentation/pages/report_page.dart';
import 'package:geo_metric/features/report/presentation/providers/report_providers.dart';
import 'package:geo_metric/features/report/presentation/widgets/export_sheet.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';

import '../../core/database/test_database.dart';
import '../../core/geospatial/shapes.dart';
import '../../core/platform/photo_storage/memory_photo_storage.dart';
import '../../shared/widgets/widget_tester_helper.dart';
import 'report_fixture.dart';

void main() {
  setUpAll(loadAppFont);

  late FakeReportRepository reports;
  late FakeFileHandoff files;
  setUp(() {
    reports = FakeReportRepository(
      reportOf(
        rectangle,
        sources: {0: const PhotoSource('x', accuracy: 3)},
        photos: [
          reportPhoto(1),
          reportPhoto(2, state: ReportPhotoState.missing),
        ],
      ),
    );
    files = FakeFileHandoff();
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    bool reduceMotion = false,
    // Tanpa laporan, hanya sheet ekspor yang dibuka seperti dari Detail.
    bool fromDetail = false,
  }) async {
    tester.setScreen(size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(openMemoryDatabase()),
          photoStorageProvider.overrideWithValue(MemoryPhotoStorage()),
          reportRepositoryProvider.overrideWithValue(reports),
          fileHandoffProvider.overrideWithValue(files),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, page) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reduceMotion,
            ),
            child: page!,
          ),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => fromDetail
                  ? ExportSheet.show(context, parcelId: 'a')
                  : Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const ReportPage(parcelId: 'a'),
                      ),
                    ),
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka'));
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  // Menekan tanpa menunggu diam, karena ada loading yang terus berputar.
  Future<void> press(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  group('pratinjau', () {
    testWidgets('memuat, lalu menampilkan ringkasan', (tester) async {
      reports.prepareGate = Completer();
      await open(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Menyusun laporan'), findsOneWidget);
      expect(find.text('Koordinat dan foto'), findsNothing);
      reports.prepareGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Kebun Sleman'), findsOneWidget);
      expect(find.text('9.600 m²'), findsOneWidget);
      expect(find.text('0,96 ha'), findsOneWidget);
      expect(find.text('400 m'), findsOneWidget);
      expect(find.text('TM-3 49.1 · EPSG:23835'), findsOneWidget);
      expect(find.text('GPS rata-rata ± 3 m (1 titik)'), findsOneWidget);
      expect(
        find.text('Estimasi HP · Bukan bukti legal batas tanah.'),
        findsOneWidget,
      );
      // Membuka laporan tidak pernah membuat berkas.
      expect(reports.exports, isEmpty);
    });

    testWidgets('sketsa dan kode QR punya keterangan', (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp('^Sketsa bidang dengan 4 titik')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('^Kode QR untuk membuka letak')),
        findsOneWidget,
      );
      expect(find.text('Titik pusat bidang'), findsOneWidget);
    });

    testWidgets('koordinat, sisi, akurasi, dan foto', (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      await tap(tester, 'Koordinat dan foto');
      expect(find.text('4 titik batas'), findsOneWidget);
      expect(
        find.textContaining('Ke titik 2: 120 m  ·  Foto  ·  ± 3 m'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.textContaining('Ke titik 1: 80 m  ·  Manual'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.scrollUntilVisible(
        find.text('Berkas foto tidak ada'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      // Kembali dari bagian kedua tidak menutup laporan.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Laporan bidang'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Buka'), findsOneWidget);
    });

    testWidgets('foto dibuka penuh, yang hilang tidak', (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      await tap(tester, 'Koordinat dan foto');
      final lost = find.text(reportPhoto(2).name);
      await tester.scrollUntilVisible(
        lost,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tap(tester, reportPhoto(2).name);
      expect(find.byType(PhotoViewPage), findsNothing);
      await tap(tester, reportPhoto(1).name);
      expect(find.byType(PhotoViewPage), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Kembali'));
      await tester.pumpAndSettle();
      // Bagian rincian tetap terbuka.
      expect(find.text('Ekspor & Bagikan'), findsOneWidget);
    });

    testWidgets('catatan teknis bisa dibuka dan ditutup', (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      await tap(tester, 'Catatan teknis dan batas laporan');
      expect(find.text('Ketelitian GPS perangkat'), findsOneWidget);
      await tap(tester, 'Kembali ke laporan');
      expect(find.text('Laporan bidang'), findsOneWidget);
    });

    for (final (failure, title, action) in [
      (ReportFailure.notFound, 'Bidang ini sudah tidak ada.', 'Kembali'),
      (
        ReportFailure.unsupportedVersion,
        'Bidang ini diukur dengan versi rumus lain, '
            'jadi laporannya belum bisa dibuat.',
        'Kembali',
      ),
      (
        ReportFailure.invalidGeometry,
        'Batas bidang ini tidak bisa diukur.',
        'Kembali',
      ),
    ]) {
      testWidgets('tidak bisa disusun: ${failure.name}', (tester) async {
        reports.prepareFailure = failure;
        await open(tester);
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
        expect(find.text('Ekspor & Bagikan'), findsNothing);
        await tap(tester, action);
        expect(find.text('Buka'), findsOneWidget);
      });
    }

    testWidgets('penyimpanan gagal bisa dicoba lagi', (tester) async {
      reports.prepareFailure = ReportFailure.unreadable;
      await open(tester);
      await tester.pumpAndSettle();
      reports.prepareFailure = null;
      await tap(tester, 'Coba lagi');
      expect(find.text('Kebun Sleman'), findsOneWidget);
    });

    testWidgets('bidang seribu titik hanya membuat baris yang terlihat', (
      tester,
    ) async {
      reports.report = reportOf(manyCorners(1000));
      await open(tester);
      await tester.pumpAndSettle();
      await tap(tester, 'Koordinat dan foto');
      expect(find.textContaining('Ke titik').evaluate().length, lessThan(30));
    });
  });

  group('ekspor', () {
    testWidgets('dari pratinjau memakai laporan yang dilihat', (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      await tap(tester, 'Koordinat dan foto');
      await tap(tester, 'Ekspor & Bagikan');
      expect(find.textContaining('koordinat lokasi, batas'), findsOneWidget);
      await tap(tester, 'Sertakan foto dokumentasi');
      await tap(tester, 'PDF saja');
      final call = reports.exports.single;
      expect(call.choice, ExportChoice.pdf);
      expect(call.includesPhotos, isFalse);
      expect(call.report, same(reports.report));
      expect(reports.prepared, 1);
      expect(find.text('Siap dibagikan'), findsOneWidget);
      expect(find.text('Kebun Sleman 2026-12-30.pdf'), findsOneWidget);
    });

    testWidgets('kemajuan, tekanan ganda, dan batal', (tester) async {
      reports.exportGate = Completer();
      await open(tester, fromDetail: true);
      await tester.pumpAndSettle();
      final both = find.text('PDF dan KMZ');
      await tester.tap(both);
      await tester.tap(both);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Membuat PDF dan KMZ'), findsOneWidget);
      expect(find.text('Menyusun berkas'), findsOneWidget);
      expect(reports.exports, hasLength(1));
      await press(tester, 'Batalkan');
      await tester.pumpAndSettle();
      expect(find.textContaining('Ekspor dibatalkan'), findsOneWidget);
      expect(reports.cancellations.single.isRequested, isTrue);
    });

    testWidgets('gagal, coba lagi, lalu simpan dan bagikan', (tester) async {
      reports
        ..exportFailure = ReportFailure.storageFull
        ..skippedPhotos = 1;
      await open(tester, fromDetail: true);
      await tester.pumpAndSettle();
      await tap(tester, 'PDF dan KMZ');
      expect(find.text('Ekspor gagal'), findsOneWidget);
      expect(find.textContaining('Penyimpanan HP penuh'), findsOneWidget);
      reports.exportFailure = null;
      await tap(tester, 'Coba lagi');
      expect(find.textContaining('1 foto tidak bisa dibaca'), findsOneWidget);
      expect(files.shared, isEmpty);
      await tap(tester, 'Bagikan');
      expect(files.shared.single, hasLength(2));
      expect(files.origin!.isEmpty, isFalse);
      // Tidak pernah menyatakan berkasnya terkirim atau diterima.
      expect(find.textContaining('terkirim'), findsNothing);
      files.saved = 1;
      await tap(tester, 'Simpan ke perangkat');
      expect(find.text('Baru sebagian berkas yang tersimpan.'), findsOneWidget);
      await tap(tester, 'Tutup');
      expect(find.text('Siap dibagikan'), findsNothing);
    });

    testWidgets('sentuhan di luar dan tombol kembali tidak membatalkan', (
      tester,
    ) async {
      reports.exportGate = Completer();
      await open(tester, fromDetail: true);
      await tester.pumpAndSettle();
      await press(tester, 'KMZ saja');
      await tester.tapAt(const Offset(195, 40));
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Membuat KMZ'), findsOneWidget);
      expect(reports.cancellations.single.isRequested, isFalse);
      reports.exportGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Siap dibagikan'), findsOneWidget);
      // Setelah selesai, sheet bisa ditutup seperti biasa.
      await tester.tapAt(const Offset(195, 40));
      await tester.pumpAndSettle();
      expect(find.text('Siap dibagikan'), findsNothing);
    });
  });

  group('tata letak', () {
    for (final (name, size, scale) in [
      ('kecil', const Size(320, 568), 1.0),
      ('kecil dengan huruf besar', const Size(320, 568), 2.0),
      ('mendatar', const Size(844, 390), 1.3),
    ]) {
      testWidgets('layar $name tidak memotong isi', (tester) async {
        reports.report = rectangleReport(
          name: 'Kebun ${'sangat panjang ' * 6}',
          photos: [reportPhoto(1)],
        );
        await open(tester, size: size, textScale: scale, reduceMotion: true);
        await tester.pumpAndSettle();
        await tap(tester, 'Koordinat dan foto');
        await tap(tester, 'Ekspor & Bagikan');
        expect(tester.takeException(), isNull);
        await tap(tester, 'PDF dan KMZ');
        final cut = [
          for (final text in tester.renderObjectList<RenderParagraph>(
            find.byType(RichText),
          ))
            if (text.didExceedMaxLines) text.text.toPlainText(),
        ];
        expect(cut, isEmpty);
        expect(find.widgetWithText(AppButton, 'Bagikan'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
