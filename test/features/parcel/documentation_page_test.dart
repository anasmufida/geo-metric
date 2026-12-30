import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_failure.dart';
import 'package:geo_metric/features/geotag/presentation/pages/photo_detail_page.dart';
import 'package:geo_metric/features/geotag/presentation/widgets/photo_pin.dart';
import 'package:geo_metric/features/parcel/data/repositories/drift_parcel_repository.dart';
import 'package:geo_metric/features/parcel/presentation/pages/documentation_page.dart';
import 'package:geo_metric/features/parcel/presentation/pages/parcel_detail_page.dart';
import 'package:geo_metric/features/parcel/presentation/widgets/documentation_candidate_tile.dart';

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

  // Baris satu foto di halaman pilihan.
  Finder row(int number) => find.ancestor(
    of: find.text('Titik foto $number'),
    matching: find.byType(DocumentationCandidateTile),
  );

  Future<void> check(WidgetTester tester, List<int> numbers) async {
    for (final number in numbers) {
      await tester.ensureVisible(row(number));
      await tester.tap(row(number));
      await tester.pumpAndSettle();
    }
  }

  // Menggambar persegi panjang sampai tahap tinjauan.
  Future<DigitizeShell> openReview(WidgetTester tester) async {
    final page = DigitizeShell(tester);
    await page.open(gridPhotos);
    await page.draw();
    await page.shell.tapText('Selesai');
    return page;
  }

  // Membuka Detail bidang yang sudah tersimpan lewat Riwayat.
  Future<DigitizeShell> openDetail(
    WidgetTester tester, {
    Set<int> photos = const {},
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    final page = DigitizeShell(tester);
    await page.open(gridPhotos, size: size, textScale: textScale);
    await DriftParcelRepository(
      page.shell.database,
    ).save(documentedParcel(photos: photos));
    await page.shell.tapLabel('Riwayat');
    await page.shell.tapText('Bidang');
    await page.shell.tapText('Kebun Sleman');
    expect(find.byType(ParcelDetailPage), findsOneWidget);
    return page;
  }

  group('bidang baru', () {
    testWidgets('empat calon, tidak ada yang terpilih sendiri', (tester) async {
      final page = await openReview(tester);
      expect(find.text('4 foto bisa dipilih'), findsOneWidget);
      await page.shell.tapText('Foto dokumentasi');
      expect(find.byType(DocumentationPage), findsOneWidget);
      expect(find.text('Tanpa foto dokumentasi'), findsOneWidget);
      expect(find.text('Titik foto 2'), findsNothing);
      expect(find.textContaining('Di dalam bidang'), findsNWidgets(2));
      expect(find.textContaining('Tepat di batas'), findsNWidgets(2));
      // Tanpa memilih, bidang tersimpan tanpa relasi.
      await page.shell.goBack();
      await page.save();
      expect(find.byType(ParcelDetailPage), findsOneWidget);
      expect(await count(page.shell.database, 'parcel_photos'), 0);
      expect(find.text('Belum ada foto yang ditautkan.'), findsOneWidget);
    });

    testWidgets('yang dicentang tersimpan bersama bidangnya', (tester) async {
      final page = await openReview(tester);
      await page.shell.tapText('Foto dokumentasi');
      await check(tester, [1, 4, 5, 5]);
      await page.shell.tapText('Pakai 2 foto');
      expect(find.text('2 dari 4 foto dipilih'), findsOneWidget);
      // Relasi belum dibuat sebelum bidang disimpan.
      expect(await count(page.shell.database, 'parcel_photos'), 0);
      await page.save();
      expect(await count(page.shell.database, 'parcel_photos'), 2);
      expect(find.text('2 foto'), findsOneWidget);
      expect(find.text('Titik foto 1'), findsOneWidget);
      expect(find.text('Titik foto 4'), findsOneWidget);
      // Jumlah titik bidang tidak bercampur dengan jumlah foto.
      expect(find.text('Tanpa akurasi GPS'), findsOneWidget);
      expect(find.text('Asal titik'), findsNothing);
    });

    testWidgets('pilihan bertahan jika bentuknya sama, hilang jika berubah', (
      tester,
    ) async {
      final page = await openReview(tester);
      await page.shell.tapText('Foto dokumentasi');
      await page.shell.tapText('Pilih semua');
      await page.shell.tapText('Pakai 4 foto');
      await page.shell.tapText('Lanjut menggambar');
      page.drafts
        ..openEditor(3)
        ..cancelEdit();
      await tester.pumpAndSettle();
      await page.shell.tapText('Selesai');
      expect(find.text('4 dari 4 foto dipilih'), findsOneWidget);
      await page.shell.tapText('Lanjut menggambar');
      page.drafts
        ..openEditor(3)
        ..moveTo(grid(100, 80))
        ..applyEdit();
      await tester.pumpAndSettle();
      await page.shell.tapText('Selesai');
      // Foto 3 di sisi lama kini berada di luar.
      expect(find.text('3 foto bisa dipilih'), findsOneWidget);
    });

    testWidgets('foto yang dihapus keluar dari pilihan', (tester) async {
      final page = await openReview(tester);
      await page.shell.tapText('Foto dokumentasi');
      await page.shell.tapText('Pilih semua');
      await page.shell.repository.delete(photoId(5));
      await tester.pumpAndSettle();
      expect(find.textContaining('sudah dihapus, jadi'), findsOneWidget);
      await page.shell.tapText('Pakai 3 foto');
      // Dihapus lagi saat nama sedang diisi.
      await page.shell.tapText('Simpan bidang');
      await tester.enterText(find.byType(TextField), 'Kebun');
      await page.shell.repository.delete(photoId(1));
      await tester.pumpAndSettle();
      await page.shell.tapText('Simpan bidang');
      expect(
        find.textContaining('foto dokumentasi yang sudah'),
        findsOneWidget,
      );
      expect(await count(page.shell.database, 'parcels'), 0);
      await page.shell.goBack();
      expect(find.text('2 dari 2 foto dipilih'), findsOneWidget);
      await page.save();
      expect(await count(page.shell.database, 'parcel_photos'), 2);
    });

    testWidgets('foto tanpa berkas tidak bisa dicentang', (tester) async {
      final page = await openReview(tester);
      page.shell.storage.files.removeWhere(
        (key, _) => key.$1 == '${photoId(1)}.jpg',
      );
      await page.shell.tapText('Foto dokumentasi');
      expect(find.textContaining('Berkas foto tidak ada'), findsOneWidget);
      await check(tester, [1]);
      expect(find.text('Tanpa foto dokumentasi'), findsOneWidget);
      await page.shell.tapText('Pilih semua');
      expect(find.text('Pakai 3 foto'), findsOneWidget);
    });

    testWidgets('tidak ada foto, semua di luar, dan gagal dibedakan', (
      tester,
    ) async {
      final page = DigitizeShell(tester);
      await page.open([gridPhotos[1]]);
      await page.draw();
      await page.shell.tapText('Selesai');
      expect(find.text('Tidak ada foto di bidang ini'), findsOneWidget);
      await page.shell.tapText('Foto dokumentasi');
      expect(
        find.textContaining('1 titik foto berada di luar'),
        findsOneWidget,
      );
      await page.shell.repository.delete(photoId(1));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada titik foto'), findsOneWidget);
      await page.shell.goBack();
      await page.shell.tapText('Lanjut menggambar');
      page.shell.failReading(PhotoFailure.storageBusy);
      await page.shell.tapText('Selesai');
      expect(find.text('Foto belum bisa diperiksa'), findsOneWidget);
      await page.shell.tapText('Foto dokumentasi');
      expect(find.text('Coba lagi'), findsOneWidget);
    });

    testWidgets('Dari Titik Foto: foto asal ikut ditawarkan', (tester) async {
      final page = DigitizeShell(tester);
      await page.open([...gridParcel, grid(60, 40), grid(150, 40)]);
      await page.shell.tapText('Buat Bidang');
      await page.shell.tapText('Dari Titik Foto');
      for (final number in [1, 2, 3, 4]) {
        await tester.tap(page.pin(number));
        await tester.pumpAndSettle();
      }
      await page.shell.tapText('Selesai');
      expect(find.text('5 foto bisa dipilih'), findsOneWidget);
      await page.shell.tapText('Foto dokumentasi');
      await check(tester, [5]);
      await page.shell.tapText('Pakai 1 foto');
      await page.save();
      expect(await count(page.shell.database, 'parcel_photos'), 1);
      expect(find.text('4 titik foto'), findsOneWidget);
    });
  });

  group('bidang tersimpan', () {
    testWidgets('menambah foto, yang tertaut tidak bisa dicentang lagi', (
      tester,
    ) async {
      final page = await openDetail(tester, photos: {1});
      expect(find.text('1 foto'), findsOneWidget);
      await page.shell.tapText('Tambah Foto');
      expect(find.textContaining('Sudah tertaut'), findsOneWidget);
      expect(page.isEnabled('Tautkan foto'), isFalse);
      await check(tester, [1]);
      expect(page.isEnabled('Tautkan foto'), isFalse);
      await check(tester, [5]);
      final button = find.text('Tautkan 1 foto');
      await tester.tap(button);
      await tester.tap(button, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(DocumentationPage), findsNothing);
      expect(find.byType(ParcelDetailPage), findsOneWidget);
      expect(find.text('2 foto'), findsOneWidget);
      expect(await count(page.shell.database, 'parcel_photos'), 2);
    });

    testWidgets('gagal menautkan tidak membuang centang', (tester) async {
      final page = await openDetail(tester);
      await page.shell.tapText('Tambah Foto');
      await check(tester, [5]);
      await failOn(page.shell.database, 'INSERT ON main.parcel_photos');
      await page.shell.tapText('Tautkan 1 foto');
      expect(find.byType(DocumentationPage), findsOneWidget);
      expect(find.text('Data bidang tidak lengkap.'), findsOneWidget);
      await stopFailing(page.shell.database);
      await page.shell.tapText('Tautkan 1 foto');
      expect(find.text('1 foto'), findsOneWidget);
    });

    testWidgets('melepas meminta kepastian dan tidak menghapus foto', (
      tester,
    ) async {
      final page = await openDetail(tester, photos: {1, 5});
      final remove = find.bySemanticsLabel('Lepas Titik foto 5 dari Bidang');
      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(find.textContaining('tetap tersimpan'), findsWidgets);
      expect(find.textContaining('Hapus Foto'), findsNothing);
      await page.shell.tapText('Batal');
      expect(find.text('2 foto'), findsOneWidget);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      await page.shell.tapText('Lepas dari Bidang');
      expect(find.text('1 foto'), findsOneWidget);
      expect(find.text('Titik foto 5'), findsNothing);
      expect(await count(page.shell.database, 'photo_points'), 5);
      expect(page.shell.storage.files, hasLength(5));
    });

    testWidgets('penandanya tampil di peta dan membuka fotonya', (
      tester,
    ) async {
      await openDetail(tester, photos: {1, 4});
      expect(find.byType(PhotoPin), findsNWidgets(2));
      await tester.tap(find.bySemanticsLabel('Titik foto 1, foto dokumentasi'));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoDetailPage), findsOneWidget);
    });

    testWidgets('gagal melepas: foto tetap tampil', (tester) async {
      final page = await openDetail(tester, photos: {1});
      await failOn(page.shell.database, 'DELETE ON main.parcel_photos');
      final remove = find.bySemanticsLabel('Lepas Titik foto 1 dari Bidang');
      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      await page.shell.tapText('Lepas dari Bidang');
      expect(find.text('Data bidang tidak lengkap.'), findsOneWidget);
      expect(find.text('Titik foto 1'), findsOneWidget);
    });

    testWidgets('membuka foto, menghapusnya, lalu kembali ke bidang', (
      tester,
    ) async {
      final page = await openDetail(tester, photos: {1, 5});
      await page.shell.tapText('Titik foto 5');
      expect(find.byType(PhotoDetailPage), findsOneWidget);
      await page.shell.repository.delete(photoId(5));
      await tester.pumpAndSettle();
      await page.shell.goBack();
      expect(find.text('1 foto'), findsOneWidget);
      expect(find.text('9.600 m²'), findsOneWidget);
      expect(find.text('400 m'), findsOneWidget);
    });

    testWidgets('berkas hilang dan nama baru ditampilkan', (tester) async {
      final page = await openDetail(tester, photos: {1});
      await page.shell.repository.rename(photoId(1), 'Patok utara');
      await tester.pumpAndSettle();
      expect(find.text('Patok utara'), findsOneWidget);
      expect(find.text('Berkas foto tidak ada'), findsNothing);
      await page.shell.goBack();
      page.shell.storage.files.clear();
      await page.shell.tapText('Kebun Sleman');
      expect(find.text('Berkas foto tidak ada'), findsOneWidget);
    });

    testWidgets('peta yang sudah digeser tidak dikembalikan', (tester) async {
      final page = await openDetail(tester);
      MapCamera camera() => tester
          .widget<FlutterMap>(find.byType(FlutterMap))
          .mapController!
          .camera;
      final fitted = camera();
      await tester.drag(find.byType(FlutterMap), const Offset(60, 20));
      await tester.pumpAndSettle();
      final moved = camera();
      expect(moved.center, isNot(fitted.center));
      await DriftParcelRepository(
        page.shell.database,
      ).addDocumentation('a', {photoId(1), photoId(5)});
      await tester.pumpAndSettle();
      expect(find.text('2 foto'), findsOneWidget);
      expect(camera().center, moved.center);
      expect(camera().zoom, moved.zoom);
    });

    testWidgets('daftar panjang dibuka bertahap', (tester) async {
      final page = DigitizeShell(tester);
      await page.open([for (var i = 0; i < 8; i++) grid(60, 10.0 + i)]);
      await DriftParcelRepository(
        page.shell.database,
      ).save(documentedParcel(photos: {for (var i = 1; i <= 8; i++) i}));
      await page.shell.tapLabel('Riwayat');
      await page.shell.tapText('Bidang');
      await page.shell.tapText('Kebun Sleman');
      expect(find.text('8 foto'), findsOneWidget);
      expect(find.text('Titik foto 1'), findsNothing);
      await page.shell.tapText('Tampilkan 3 foto lagi');
      expect(find.text('Titik foto 1'), findsOneWidget);
    });
  });

  for (final (name, size, scale) in const [
    ('HP kecil', Size(320, 568), 1.0),
    ('huruf besar', Size(390, 844), 2.0),
    ('mendatar', Size(844, 390), 1.0),
  ]) {
    testWidgets('Detail dan pilihan foto muat di $name', (tester) async {
      final page = await openDetail(
        tester,
        photos: {1},
        size: size,
        textScale: scale,
      );
      expect(tester.takeException(), isNull);
      await page.shell.tapText('Tambah Foto');
      expect(tester.takeException(), isNull);
      expect(find.byType(DocumentationPage), findsOneWidget);
    });
  }
}
