import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_failure.dart';
import 'package:geo_metric/features/geotag/presentation/pages/photo_detail_page.dart';
import 'package:geo_metric/features/geotag/presentation/pages/photo_view_page.dart';
import 'package:geo_metric/features/geotag/presentation/widgets/photo_pin_layer.dart';
import 'package:geo_metric/features/geotag/presentation/widgets/photo_tile.dart';
import 'package:geo_metric/features/map/presentation/pages/map_page.dart';

import '../../core/database/test_database.dart';
import '../../shared/widgets/widget_tester_helper.dart';
import '../home/fake_tiles.dart';
import 'photo_shell.dart';
import 'sample_photos.dart';

void main() {
  setUpAll(() async {
    await FakeTiles.prepare();
    await loadAppFont();
  });

  // Aplikasi dengan foto tersimpan yang letaknya berdekatan.
  Future<PhotoShell> openWith(
    WidgetTester tester,
    int photos, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    final shell = PhotoShell(tester);
    for (var i = 1; i <= photos; i++) {
      await shell.repository.save(
        newPhoto(i, fix: deviceFix(latitude: -7.7 - i / 2000)),
        sampleImage,
      );
    }
    await shell.open(size: size, textScale: textScale);
    return shell;
  }

  group('Riwayat', () {
    testWidgets('daftar terbaru lebih dulu dan mengikuti perubahan', (
      tester,
    ) async {
      final shell = await openWith(tester, 2);
      await shell.tapLabel('Riwayat');
      final names = [
        for (final tile in tester.widgetList<PhotoTile>(find.byType(PhotoTile)))
          tile.photo.name,
      ];
      expect(names, ['Titik foto 2', 'Titik foto 1']);
      expect(find.textContaining('GPS langsung  ·  ± 3,4 m'), findsNWidgets(2));
      await shell.repository.rename(photoId(1), 'Patok barat');
      await tester.pumpAndSettle();
      expect(find.text('Patok barat'), findsOneWidget);
    });

    testWidgets('daftar kosong mengantar ke kamera', (tester) async {
      final shell = await openWith(tester, 0);
      await shell.tapLabel('Riwayat');
      expect(find.text('Belum ada titik foto'), findsOneWidget);
      await shell.tapText('Ambil Foto Geotag');
      expect(find.text('Posisi Saya (GPS)'), findsOneWidget);
    });

    testWidgets('kegagalan membaca tidak tampil sebagai daftar kosong', (
      tester,
    ) async {
      final shell = PhotoShell(tester);
      shell.repository.readFailure = PhotoFailure.storageCorrupt;
      await shell.open();
      await shell.tapLabel('Riwayat');
      expect(find.text('Riwayat belum bisa dibuka'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(find.text('Belum ada titik foto'), findsNothing);
    });

    testWidgets('berkas hilang ditandai di baris dan Detail', (tester) async {
      final shell = await openWith(tester, 1);
      shell.storage.files.clear();
      await shell.tapLabel('Riwayat');
      expect(
        find.bySemanticsLabel(RegExp('Berkas foto tidak ditemukan')),
        findsOneWidget,
      );
      await shell.tapText('Titik foto 1');
      expect(find.text('Berkas foto tidak ditemukan'), findsOneWidget);
      // Koordinatnya tetap terbaca.
      expect(find.text('-7.700500'), findsOneWidget);
    });
  });

  group('Detail', () {
    testWidgets('isi berasal dari database', (tester) async {
      final shell = await openWith(tester, 1);
      await shell.tapLabel('Riwayat');
      await shell.tapText('Titik foto 1');
      expect(find.byType(PhotoDetailPage), findsOneWidget);
      for (final text in [
        '-7.700500',
        '110.351089',
        '± 3,4 m',
        'GPS langsung',
        'Posisi HP saat memotret, bukan posisi objek.',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      await shell.tapLabel('Foto Titik foto 1');
      expect(find.byType(PhotoViewPage), findsOneWidget);
      // Foto memenuhi layar.
      expect(
        tester.getSize(find.byType(InteractiveViewer)),
        const Size(390, 844),
      );
      await shell.goBack();
      expect(find.byType(PhotoDetailPage), findsOneWidget);
    });

    testWidgets('nama bisa diganti, nama kosong ditolak', (tester) async {
      final shell = await openWith(tester, 1);
      await shell.tapLabel('Riwayat');
      await shell.tapText('Titik foto 1');
      await shell.tapText('Ubah nama');
      await tester.enterText(find.byType(EditableText), '  ');
      await shell.tapText('Simpan nama');
      expect(find.text('Isi nama titik foto dulu.'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Patok barat');
      await shell.tapText('Simpan nama');
      expect(find.text('Patok barat'), findsOneWidget);
    });

    testWidgets('hapus menunggu persetujuan', (tester) async {
      final shell = await openWith(tester, 2);
      await shell.tapLabel('Riwayat');
      await shell.tapText('Titik foto 1');
      await shell.tapText('Hapus');
      await shell.tapText('Batal');
      expect(await count(shell.database, 'photo_points'), 2);
      await shell.tapText('Hapus');
      await shell.tapText('Hapus titik foto');
      expect(find.byType(PhotoDetailPage), findsNothing);
      expect(find.byType(PhotoTile), findsOneWidget);
      expect(await count(shell.database, 'photo_points'), 1);
      expect(shell.storage.files, hasLength(1));
    });

    testWidgets('gagal menghapus tetap di Detail', (tester) async {
      final shell = await openWith(tester, 1);
      shell.repository.deleteFailure = PhotoFailure.storageBusy;
      await shell.tapLabel('Riwayat');
      await shell.tapText('Titik foto 1');
      await shell.tapText('Hapus');
      await shell.tapText('Hapus titik foto');
      expect(find.byType(PhotoDetailPage), findsOneWidget);
      expect(find.textContaining('sedang dipakai'), findsOneWidget);
    });
  });

  group('Peta', () {
    testWidgets('penanda berasal dari database dan membuka Detail', (
      tester,
    ) async {
      final shell = await openWith(tester, 2);
      await shell.tapLabel('Peta');
      final layer = tester.widget<PhotoPinLayer>(find.byType(PhotoPinLayer));
      expect(layer.photos, hasLength(2));
      expect(find.text('2 titik foto'), findsOneWidget);
      // Tidak ada gambar yang dibaca untuk penanda.
      expect(
        find.descendant(
          of: find.byType(PhotoPinLayer),
          matching: find.byType(Image),
        ),
        findsNothing,
      );
    });

    testWidgets('Detail mengantar ke letaknya, penanda bisa ditekan', (
      tester,
    ) async {
      final shell = await openWith(tester, 2);
      await shell.tapLabel('Riwayat');
      await shell.tapText('Titik foto 1');
      await shell.tapText('Lihat pada peta');
      expect(find.byType(MapPage), findsOneWidget);
      final center = tester
          .widget<FlutterMap>(find.byType(FlutterMap))
          .mapController!
          .camera
          .center;
      expect(center.latitude, closeTo(-7.7005, 1e-4));
      await shell.tapLabel('Titik foto 1, penanda nomor 1');
      expect(find.byType(PhotoDetailPage), findsOneWidget);
    });

    testWidgets('menyembunyikan penanda tidak menghapus data', (tester) async {
      final shell = await openWith(tester, 2);
      await shell.tapLabel('Peta');
      await shell.tapLabel('Sembunyikan titik foto');
      expect(find.byType(PhotoPinLayer), findsNothing);
      expect(find.text('Titik foto disembunyikan'), findsOneWidget);
      // Jumlahnya tetap sama.
      expect(find.text('2 titik foto'), findsOneWidget);
      expect(await count(shell.database, 'photo_points'), 2);
      await shell.tapLabel('Tampilkan titik foto');
      expect(find.byType(PhotoPinLayer), findsOneWidget);
    });

    testWidgets('foto baru tidak menggeser kamera peta', (tester) async {
      final shell = await openWith(tester, 1);
      await shell.tapLabel('Peta');
      final controller = tester
          .widget<FlutterMap>(find.byType(FlutterMap))
          .mapController!;
      final before = controller.camera.center;
      await shell.repository.save(newPhoto(9), sampleImage);
      await tester.pumpAndSettle();
      expect(find.text('2 titik foto'), findsOneWidget);
      expect(controller.camera.center, before);
    });
  });

  for (final (name, size, scale) in [
    ('HP kecil', const Size(320, 568), 1.0),
    ('huruf dua kali', const Size(390, 844), 2.0),
    ('mendatar', const Size(844, 390), 1.0),
  ]) {
    testWidgets('Riwayat dan Detail muat di $name', (tester) async {
      final shell = await openWith(tester, 3, size: size, textScale: scale);
      await shell.tapLabel('Riwayat');
      await shell.tapText('Titik foto 3');
      expect(tester.takeException(), isNull);
      expect(
        find.text('Buat Bidang dari Titik Ini').hitTestable(),
        findsOneWidget,
      );
    });
  }
}
