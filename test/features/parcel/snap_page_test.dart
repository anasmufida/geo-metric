import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_failure.dart';
import 'package:geo_metric/features/geotag/presentation/widgets/photo_pin.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';
import 'package:geo_metric/features/parcel/presentation/pages/parcel_detail_page.dart';
import 'package:geo_metric/features/report/presentation/pages/report_page.dart';
import 'package:geo_metric/shared/widgets/cards/app_list_tile.dart';

import '../../core/database/test_database.dart';
import '../../shared/widgets/widget_tester_helper.dart';
import '../geotag/sample_photos.dart';
import '../home/fake_tiles.dart';
import 'digitize_shell.dart';
import 'grid_fixture.dart';

void main() {
  setUpAll(() async {
    await FakeTiles.prepare();
    await loadAppFont();
  });

  const use = 'Gunakan koordinat foto';
  // Foto 1 di C'(100, 80), foto 2 di tengah bidang.
  final spots = [grid(100, 80), grid(60, 40)];

  testWidgets('pilih, lihat, terapkan, simpan, lalu tampil di Detail', (
    tester,
  ) async {
    final page = DigitizeShell(tester);
    await page.open(spots);
    await page.draw();
    expect(find.byType(PhotoPin), findsNothing);
    await page.openSnap(3);
    expect(find.text('Tempel ke foto'), findsOneWidget);
    expect(find.textContaining('Ketuk penanda foto'), findsOneWidget);
    expect(page.isEnabled(use), isFalse);
    await tester.tap(page.pin(1));
    await tester.pumpAndSettle();
    expect(find.text('Titik foto 1'), findsOneWidget);
    expect(find.text('Titik 3 · Bergeser 20 m'), findsOneWidget);
    expect(find.text('8.800 m²'), findsOneWidget);
    // Belum diterapkan sebelum tombolnya ditekan.
    expect(page.draft.committed[2].position, gridParcel[2]);
    await page.shell.tapText(use);
    expect(find.text('Gambar Manual'), findsOneWidget);
    expect(page.draft.committed[2].source, sourceOf(1));
    expect(find.text('8.800 m²'), findsOneWidget);
    expect(find.text('382,5 m'), findsOneWidget);
    await page.shell.tapText('Selesai');
    expect(find.text('1 dari 4 titik dari foto'), findsOneWidget);
    await page.save();
    expect(find.byType(ParcelDetailPage), findsOneWidget);
    expect(find.text('Gambar Manual'), findsOneWidget);
    expect(find.text('Asal titik'), findsOneWidget);
    expect(find.text('Titik foto 1'), findsOneWidget);
    expect(find.text('Ditandai di peta'), findsNWidgets(3));
    // Baris asal foto juga punya gambar, supaya sejajar dengan baris lain.
    expect(
      tester
          .widget<AppListTile>(find.widgetWithText(AppListTile, 'Titik 3'))
          .icon,
      AppIcons.cameraBoldDuotone,
    );
    // Titik foto tidak digandakan dan tidak otomatis menjadi dokumentasi.
    expect(await count(page.shell.database, 'photo_points'), 2);
    expect(await count(page.shell.database, 'parcel_photos'), 0);
    expect(page.shell.location.calls, isEmpty);
  });

  testWidgets('dari Detail ke laporan dan pilihan ekspor', (tester) async {
    final page = DigitizeShell(tester);
    await page.open(spots);
    await page.draw();
    await page.openSnap(3);
    await tester.tap(page.pin(1));
    await tester.pumpAndSettle();
    await page.shell.tapText(use);
    await page.shell.tapText('Selesai');
    await page.save();
    // Titik foto asal dihapus sebelum laporannya dibuka.
    await page.shell.repository.delete(photoId(1));
    await tester.pumpAndSettle();
    await page.shell.tapText('Lihat laporan');
    expect(find.byType(ReportPage), findsOneWidget);
    expect(find.text('GPS rata-rata ± 3,4 m (1 titik)'), findsOneWidget);
    expect(find.text('8.800 m²'), findsOneWidget);
    await page.shell.goBack();
    expect(find.byType(ReportPage), findsNothing);
    await page.shell.tapText('Ekspor & Bagikan');
    expect(find.text('PDF dan KMZ'), findsOneWidget);
    await page.shell.tapText('Batal');
    expect(find.byType(ParcelDetailPage), findsOneWidget);
  });

  testWidgets('kembali membatalkan, urungkan mengembalikan', (tester) async {
    final page = DigitizeShell(tester);
    await page.open(spots);
    await page.draw();
    await page.openSnap(3);
    await tester.tap(page.pin(1));
    await tester.pumpAndSettle();
    await page.shell.goBack();
    expect(find.text('Edit posisi'), findsOneWidget);
    expect(page.draft.edit!.position, gridParcel[2]);
    expect(
      find.text(gridParcel[2].latitude.toStringAsFixed(6)),
      findsOneWidget,
    );
    await page.shell.goBack();
    expect(page.draft.committed[2].source, const ManualSource());
    await page.openSnap(3);
    await tester.tap(page.pin(1));
    await tester.pumpAndSettle();
    await page.shell.tapText(use);
    await page.shell.tapText('Urungkan');
    expect(find.text('9.600 m²'), findsOneWidget);
    expect(page.draft.committed[2].source, const ManualSource());
  });

  testWidgets('foto yang dipakai sudut lain diberi alasan', (tester) async {
    final page = DigitizeShell(tester);
    await page.open(spots);
    await page.draw();
    page.drafts
      ..openEditor(3)
      ..snapTo(candidateAt(1, spots[0]))
      ..applyEdit();
    await tester.pumpAndSettle();
    await page.openSnap(4);
    await tester.tap(page.pin(1));
    await tester.pumpAndSettle();
    expect(find.textContaining('sudah dipakai titik 3'), findsOneWidget);
    expect(page.draft.edit!.position, gridParcel[3]);
    expect(page.isEnabled(use), isFalse);
  });

  testWidgets('penanda bertumpuk ditanyakan', (tester) async {
    final page = DigitizeShell(tester);
    await page.open([spots[0], spots[0], spots[1]]);
    await page.draw();
    await page.openSnap(3);
    await tester.tap(page.pin(2));
    await tester.pumpAndSettle();
    expect(find.text('Pilih titik foto'), findsOneWidget);
    await page.shell.tapText('Titik foto 1 (nomor 1)');
    expect(page.draft.edit!.source, sourceOf(1));
  });

  testWidgets('bentuk bersilangan boleh dilihat, tidak bisa diselesaikan', (
    tester,
  ) async {
    final page = DigitizeShell(tester);
    await page.open([grid(60, -40)]);
    await page.draw();
    await page.openSnap(3);
    await tester.tap(page.pin(1));
    await tester.pumpAndSettle();
    expect(find.textContaining('bersilangan'), findsOneWidget);
    await page.shell.tapText(use);
    expect(page.isEnabled('Selesai'), isFalse);
    await page.shell.tapText('Urungkan');
    expect(page.isEnabled('Selesai'), isTrue);
  });

  testWidgets('foto dihapus saat dipilih, lalu setelah diterapkan', (
    tester,
  ) async {
    final page = DigitizeShell(tester);
    await page.open(spots);
    await page.draw();
    await page.openSnap(3);
    await tester.tap(page.pin(2));
    await tester.pumpAndSettle();
    await page.shell.repository.delete(photoId(2));
    await tester.pumpAndSettle();
    expect(find.textContaining('sudah dihapus. Pilih'), findsOneWidget);
    expect(page.isEnabled(use), isFalse);
    await tester.tap(page.pin(1));
    await tester.pumpAndSettle();
    await page.shell.tapText(use);
    await page.shell.tapText('Selesai');
    expect(find.text('Tinjau bidang'), findsOneWidget);
    await page.shell.repository.delete(photoId(1));
    await tester.pumpAndSettle();
    // Tinjauan tertutup, dan bidang tidak bisa disimpan sebelum diperbaiki.
    expect(find.text('Tinjau bidang'), findsNothing);
    expect(find.textContaining('Foto asal titik 3'), findsOneWidget);
    expect(page.isEnabled('Selesai'), isFalse);
    await page.shell.tapText('Urungkan');
    expect(page.isEnabled('Selesai'), isTrue);
  });

  testWidgets('tanpa foto dan gagal membaca dibedakan', (tester) async {
    final page = DigitizeShell(tester);
    await page.open(const []);
    await page.draw();
    await page.openSnap(1);
    expect(find.textContaining('Belum ada titik foto'), findsOneWidget);
    await page.shell.goBack();
    page.shell.failReading(PhotoFailure.storageBusy);
    await page.openSnap(1);
    expect(find.textContaining('Belum ada titik foto'), findsNothing);
    expect(find.textContaining('Titik foto belum bisa dibaca'), findsOneWidget);
    expect(page.isEnabled(use), isFalse);
  });

  testWidgets('foto tersembunyi dan tanpa berkas tetap bisa dipakai', (
    tester,
  ) async {
    final page = DigitizeShell(tester);
    await page.open(spots);
    page.shell.storage.files.clear();
    await page.shell.tapLabel('Peta');
    await page.shell.tapLabel('Sembunyikan titik foto');
    await page.draw();
    await page.openSnap(3);
    await tester.tap(page.pin(1));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('tidak ditemukan')), findsOneWidget);
    await page.shell.tapText(use);
    expect(page.draft.committed[2].source, sourceOf(1));
    // Pengaturan tampilan Peta tidak ikut berubah.
    await page.shell.goBack();
    await page.shell.tapText('Buang gambar');
    expect(find.bySemanticsLabel('Tampilkan titik foto'), findsOneWidget);
  });

  for (final (name, size, scale) in const [
    ('HP kecil', Size(320, 568), 1.0),
    ('huruf besar', Size(390, 844), 2.0),
    ('mendatar', Size(844, 390), 1.0),
  ]) {
    testWidgets('Tempel ke foto muat di $name', (tester) async {
      final page = DigitizeShell(tester);
      await page.open(spots, size: size, textScale: scale);
      await page.draw();
      await page.openSnap(3);
      page.drafts.snapTo(candidateAt(1, spots[0]));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(use), findsOneWidget);
    });
  }
}
