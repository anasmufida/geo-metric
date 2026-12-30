import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/features/history/presentation/pages/history_page.dart';
import 'package:geo_metric/features/map/presentation/pages/map_page.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_failure.dart';
import 'package:geo_metric/features/parcel/presentation/pages/parcel_detail_page.dart';
import 'package:geo_metric/features/parcel/presentation/pages/parcel_digitize_page.dart';
import 'package:geo_metric/shared/widgets/sheets/name_sheet.dart';
import 'package:geo_metric/features/parcel/presentation/widgets/saved_parcel_layer.dart';
import 'package:geo_metric/features/parcel/presentation/widgets/vertex_pin.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/map/map_footer.dart';
import 'package:geo_metric/shared/widgets/map/map_label.dart';
import 'package:latlong2/latlong.dart';

import '../../app/saved_parcel_shell.dart';
import '../../core/database/test_database.dart';
import '../../shared/widgets/widget_tester_helper.dart';
import '../home/fake_tiles.dart';
import 'saved_parcels.dart';

void main() {
  setUpAll(() async {
    await FakeTiles.prepare();
    await loadAppFont();
  });

  final sheet = find.byType(NameSheet);
  Finder inSheet(Finder finder) => find.descendant(of: sheet, matching: finder);
  final submit = inSheet(find.widgetWithText(AppButton, 'Simpan bidang'));

  // Membuka sheet nama untuk bidang contoh.
  Future<SavedParcelShell> openNaming(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    bool reduceMotion = false,
  }) async {
    final shell = SavedParcelShell(tester);
    await shell.open(
      size: size,
      textScale: textScale,
      reduceMotion: reduceMotion,
    );
    await shell.drawAndReview(rectangle);
    await shell.tapText('Simpan bidang');
    expect(sheet, findsOneWidget);
    return shell;
  }

  // Membuka Detail dari bidang yang sudah tersimpan.
  Future<SavedParcelShell> openDetail(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    EdgeInsets safe = EdgeInsets.zero,
  }) async {
    final shell = SavedParcelShell(tester);
    await shell.repository.save(newParcel());
    shell.repository.calls.clear();
    await shell.open(size: size, textScale: textScale, safe: safe);
    await shell.openParcelHistory();
    await shell.tapText('Kebun Sleman');
    expect(find.byType(ParcelDetailPage), findsOneWidget);
    return shell;
  }

  group('menyimpan', () {
    testWidgets('nama diisi, bidang tersimpan, lalu Detail terbuka', (
      tester,
    ) async {
      final shell = await openNaming(tester);
      expect(
        find.text('Luas 9.600 m² (0,96 ha), keliling 400 m.'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), '  Kebun Sleman ');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.byType(ParcelDigitizePage), findsNothing);
      expect(find.byType(ParcelDetailPage), findsOneWidget);
      expect(find.text('Kebun Sleman'), findsOneWidget);
      expect(find.text('Bidang tersimpan di HP ini.'), findsOneWidget);
      expect(await count(shell.database, 'parcels'), 1);
      expect(await count(shell.database, 'parcel_vertices'), 4);
      // Halaman berikutnya adalah tab asal, bukan gambar yang sudah selesai.
      await shell.goBack();
      expect(find.byType(ParcelDigitizePage), findsNothing);
      expect(find.text('GeoMetric'), findsOneWidget);
    });

    testWidgets('keyboard tidak mengoreksi nama', (tester) async {
      await openNaming(tester);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autocorrect, isFalse);
    });

    testWidgets('nama kosong tidak menghubungi penyimpanan', (tester) async {
      final shell = await openNaming(tester);
      for (final name in ['', '   ']) {
        await tester.enterText(find.byType(TextField), name);
        await tester.tap(submit);
        await tester.pumpAndSettle();
        expect(find.text('Isi nama bidang dulu.'), findsOneWidget);
      }
      expect(shell.repository.calls, isEmpty);
      // Pesan hilang saat nama diketik.
      await tester.enterText(find.byType(TextField), 'K');
      await tester.pumpAndSettle();
      expect(find.text('Isi nama bidang dulu.'), findsNothing);
    });

    testWidgets('tekanan berulang hanya menyimpan sekali', (tester) async {
      final shell = await openNaming(tester);
      final gate = shell.repository.gate = Completer();
      await tester.enterText(find.byType(TextField), 'Kebun');
      await tester.tap(submit);
      await tester.tap(submit);
      await tester.pump();
      expect(tester.widget<AppButton>(submit).isLoading, isTrue);
      await tester.tap(submit, warnIfMissed: false);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      // Selama menyimpan, sheet tidak bisa ditutup dengan cara apa pun.
      await tester.tap(find.text('Batal'), warnIfMissed: false);
      await tester.binding.handlePopRoute();
      await tester.tapAt(const Offset(195, 100));
      await tester.drag(find.text('Nama bidang'), const Offset(0, 400));
      await tester.pump(const Duration(seconds: 1));
      expect(sheet, findsOneWidget);
      // Belum ada pernyataan berhasil sebelum database selesai.
      expect(find.textContaining('tersimpan di HP'), findsNothing);
      expect(shell.repository.calls, hasLength(1));
      gate.complete();
      await tester.pumpAndSettle();
      expect(await count(shell.database, 'parcels'), 1);
      expect(find.byType(ParcelDetailPage), findsOneWidget);
    });

    testWidgets('kegagalan menjaga nama dan draf, lalu bisa diulang', (
      tester,
    ) async {
      final shell = await openNaming(tester);
      shell.repository.failure = ParcelFailure.storageFull;
      await tester.enterText(find.byType(TextField), 'Kebun');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.textContaining('Penyimpanan HP penuh'), findsOneWidget);
      expect(find.text('Kebun'), findsOneWidget);
      expect(await count(shell.database, 'parcels'), 0);

      // Batal kembali ke tinjauan dengan semua titik.
      await tester.tap(inSheet(find.text('Batal')));
      await tester.pumpAndSettle();
      expect(find.text('Tinjau bidang'), findsOneWidget);
      expect(find.byType(VertexPin), findsNWidgets(4));

      shell.repository.failure = null;
      await shell.tapText('Simpan bidang');
      await tester.enterText(find.byType(TextField), 'Kebun');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      // Percobaan ulang memakai identitas yang sama.
      expect(shell.repository.calls, hasLength(2));
      expect(shell.repository.calls.toSet(), hasLength(1));
      expect(await count(shell.database, 'parcels'), 1);
    });

    testWidgets('gagal di tengah sudut tidak meninggalkan bidang', (
      tester,
    ) async {
      final shell = await openNaming(tester);
      await failOn(
        shell.database,
        'INSERT ON main.parcel_vertices',
        when: 'NEW.sequence = 2',
      );
      await tester.enterText(find.byType(TextField), 'Kebun');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      expect(await count(shell.database, 'parcels'), 0);
      await stopFailing(shell.database);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.byType(ParcelDetailPage), findsOneWidget);
    });

    testWidgets('tombol kembali HP menutup sheet, bukan draf', (tester) async {
      final shell = await openNaming(tester);
      await shell.goBack();
      expect(sheet, findsNothing);
      expect(find.text('Tinjau bidang'), findsOneWidget);
    });

    testWidgets('halaman yang hilang tidak membatalkan penyimpanan', (
      tester,
    ) async {
      final shell = await openNaming(tester);
      final gate = shell.repository.gate = Completer();
      await tester.enterText(find.byType(TextField), 'Kebun');
      await tester.tap(submit);
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      gate.complete();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(await count(shell.database, 'parcels'), 1);
    });

    testWidgets('keyboard tidak menutupi kolom dan tombol', (tester) async {
      await openNaming(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final item in [find.byType(TextField), submit]) {
        expect(tester.getRect(item).bottom, lessThan(844 - 336));
      }
    });

    for (final (size, scale) in const [
      (Size(320, 568), 2.0),
      (Size(844, 390), 1.0),
    ]) {
      testWidgets('sheet nama muat di $size teks $scale kali', (tester) async {
        await openNaming(tester, size: size, textScale: scale);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('gerakan dikurangi tetap bisa menyimpan', (tester) async {
      final shell = await openNaming(tester, reduceMotion: true);
      await tester.enterText(find.byType(TextField), 'Kebun');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(await count(shell.database, 'parcels'), 1);
    });
  });

  group('Detail', () {
    testWidgets('menampilkan data tersimpan dan seluruh bidang', (
      tester,
    ) async {
      await openDetail(tester, safe: const EdgeInsets.only(top: 47));
      for (final text in [
        'Kebun Sleman',
        '9.600 m²',
        '400 m',
        '0,96 ha',
        'Gambar Manual',
        'TM-3 49.1',
        'Tanpa akurasi GPS',
        '28 Des 2026, 14.30',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.textContaining('Batas resmi perlu'), findsOneWidget);
      expect(find.textContaining('tersimpan di HP'), findsNothing);
      // Laporan dan ekspor masing-masing punya satu pintu masuk.
      for (final text in ['Lihat laporan', 'Ekspor & Bagikan']) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.textContaining('versi rumus'), findsNothing);
      // Dokumentasi masih kosong dan tidak dihitung sebagai titik.
      expect(find.text('Belum ada foto yang ditautkan.'), findsOneWidget);
      expect(find.text('Asal titik'), findsNothing);
      // Semua nomor terlihat dan tidak tertutup tombol atau kredit.
      expect(find.byType(VertexPin), findsNWidgets(4));
      final covers = [
        tester.getRect(find.widgetWithText(MapLabel, 'Peta')),
        tester.getRect(find.widgetWithText(MapLabel, 'Riwayat')),
        tester.getRect(find.byType(MapFooter)),
      ];
      for (final pin in find.byType(VertexPin).evaluate()) {
        final center = tester.getCenter(find.byWidget(pin.widget));
        final circle = Rect.fromCircle(center: center, radius: 12);
        for (final cover in covers) {
          expect(cover.overlaps(circle), isFalse);
        }
      }
      expect(covers.first.top, greaterThanOrEqualTo(47));
    });

    testWidgets('sudut tersimpan tidak bisa digeser atau dibuka', (
      tester,
    ) async {
      final shell = await openDetail(tester);
      await tester.tap(find.byType(VertexPin).first);
      await tester.pumpAndSettle();
      expect(find.text('Edit posisi'), findsNothing);
      expect(shell.repository.calls, isEmpty);
    });

    testWidgets('tombol Peta menampilkan bidang di tab Peta', (tester) async {
      final shell = await openDetail(tester);
      await tester.tap(find.widgetWithText(MapLabel, 'Peta'));
      await tester.pumpAndSettle();
      expect(find.byType(MapPage), findsOneWidget);
      expect(find.byType(ParcelDetailPage), findsNothing);
      for (final vertex in rectangle) {
        expect(
          shell.camera.visibleBounds.contains(
            LatLng(vertex.latitude, vertex.longitude),
          ),
          isTrue,
        );
      }
      // Nama di peta membuka Detail lagi.
      expect(find.text('1 bidang'), findsOneWidget);
      await tester.tap(find.text('Kebun Sleman  ·  0,96 ha'));
      await tester.pumpAndSettle();
      expect(find.byType(ParcelDetailPage), findsOneWidget);
      await tester.tap(find.widgetWithText(MapLabel, 'Riwayat'));
      await tester.pumpAndSettle();
      expect(find.byType(HistoryPage), findsOneWidget);
      expect(find.byType(ParcelDetailPage), findsNothing);
    });

    testWidgets('ukuran dari rumus lama diberi keterangan', (tester) async {
      final shell = SavedParcelShell(tester);
      await shell.repository.save(newParcel());
      await shell.database.customStatement(
        "UPDATE parcels SET calc_version = 'lama'",
      );
      await shell.open();
      await shell.openParcelHistory();
      await shell.tapText('Kebun Sleman');
      expect(find.text('9.600 m²'), findsOneWidget);
      expect(find.textContaining('versi rumus lain'), findsOneWidget);
    });

    testWidgets('bidang yang hilang saat dibuka memberi jalan kembali', (
      tester,
    ) async {
      final shell = await openDetail(tester);
      await shell.repository.delete('a');
      await tester.pumpAndSettle();
      expect(find.text('Bidang tidak ditemukan'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada bidang'), findsOneWidget);
    });

    testWidgets('data yang rusak tidak digambar', (tester) async {
      final shell = SavedParcelShell(tester);
      await shell.repository.save(newParcel());
      await shell.database.customStatement(
        'DELETE FROM parcel_vertices WHERE sequence = 1',
      );
      await shell.open();
      await shell.openParcelHistory();
      await shell.tapText('Kebun Sleman');
      expect(find.text('Bidang belum bisa dibuka'), findsOneWidget);
      expect(find.text('Data bidang tidak lengkap.'), findsOneWidget);
      expect(find.byType(SavedParcelLayer), findsNothing);
    });

    for (final (size, scale) in const [
      (Size(320, 568), 1.0),
      (Size(320, 568), 2.0),
      (Size(844, 390), 1.0),
      (Size(820, 1180), 1.0),
    ]) {
      testWidgets('muat di $size teks $scale kali', (tester) async {
        await openDetail(tester, size: size, textScale: scale);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text('Hapus'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hapus'));
        await tester.pumpAndSettle();
        expect(find.text('Hapus bidang?'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('mengubah nama', () {
    testWidgets('nama baru muncul di Detail dan Riwayat', (tester) async {
      final shell = await openDetail(tester);
      await shell.tapText('Ubah nama');
      expect(inSheet(find.text('Kebun Sleman')), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Kebun Utara');
      await tester.tap(find.text('Simpan nama'));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(find.text('Kebun Utara'), findsOneWidget);
      expect(find.text('9.600 m²'), findsOneWidget);
      await shell.goBack();
      expect(find.text('Kebun Utara'), findsOneWidget);
      expect(find.text('Kebun Sleman'), findsNothing);
    });

    testWidgets('batal dan gagal menjaga nama lama', (tester) async {
      final shell = await openDetail(tester);
      await shell.tapText('Ubah nama');
      await tester.enterText(find.byType(TextField), 'Lain');
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Kebun Sleman'), findsOneWidget);
      expect(shell.repository.calls, isEmpty);

      shell.repository.failure = ParcelFailure.storageBusy;
      await shell.tapText('Ubah nama');
      await tester.enterText(find.byType(TextField), 'Lain');
      await tester.tap(find.text('Simpan nama'));
      await tester.pumpAndSettle();
      expect(find.textContaining('sedang dipakai'), findsOneWidget);
      expect(find.text('Lain'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Kebun Sleman'), findsOneWidget);
    });
  });

  group('menghapus', () {
    testWidgets('batal tidak menghapus apa pun', (tester) async {
      final shell = await openDetail(tester);
      await shell.tapText('Hapus');
      expect(find.textContaining('Kebun Sleman akan hilang'), findsOneWidget);
      expect(find.textContaining('tidak bisa dikembalikan'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(shell.repository.calls, isEmpty);
      expect(find.byType(ParcelDetailPage), findsOneWidget);
    });

    testWidgets('bidang hilang dari Detail, Riwayat, dan Peta', (tester) async {
      final shell = await openDetail(tester);
      await shell.tapText('Hapus');
      await tester.tap(find.text('Hapus bidang'));
      await tester.pumpAndSettle();
      expect(find.byType(ParcelDetailPage), findsNothing);
      expect(find.text('Belum ada bidang'), findsOneWidget);
      await shell.openTab('Peta');
      expect(find.byType(SavedParcelLayer), findsNothing);
      expect(find.text('1 bidang'), findsNothing);
      expect(await count(shell.database, 'parcel_vertices'), 0);
    });

    testWidgets('selama menghapus halaman menunggu', (tester) async {
      final shell = await openDetail(tester);
      final gate = shell.repository.gate = Completer();
      await shell.tapText('Hapus');
      await tester.tap(find.text('Hapus bidang'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'), warnIfMissed: false);
      await tester.tap(find.text('Ubah nama'), warnIfMissed: false);
      await shell.goBack();
      expect(find.byType(ParcelDetailPage), findsOneWidget);
      expect(shell.repository.calls, ['delete']);
      gate.complete();
      // Pesan "tidak ditemukan" tidak sempat muncul.
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        expect(find.text('Bidang tidak ditemukan'), findsNothing);
      }
      await tester.pumpAndSettle();
      expect(find.byType(ParcelDetailPage), findsNothing);
    });

    testWidgets('kegagalan menjaga bidang dan bisa diulang', (tester) async {
      final shell = await openDetail(tester);
      shell.repository.failure = ParcelFailure.storageUnavailable;
      await shell.tapText('Hapus');
      await tester.tap(find.text('Hapus bidang'));
      await tester.pumpAndSettle();
      expect(find.textContaining('tidak bisa dibuka'), findsOneWidget);
      expect(await count(shell.database, 'parcels'), 1);
      shell.repository.failure = null;
      await shell.tapText('Hapus');
      await tester.tap(find.text('Hapus bidang'));
      await tester.pumpAndSettle();
      expect(await count(shell.database, 'parcels'), 0);
    });
  });
}
