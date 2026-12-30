import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_failure.dart';
import 'package:geo_metric/features/geotag/presentation/pages/photo_capture_page.dart';
import 'package:geo_metric/features/geotag/presentation/pages/photo_detail_page.dart';
import 'package:geo_metric/features/geotag/presentation/providers/photo_providers.dart';
import 'package:geo_metric/features/map/presentation/pages/map_page.dart';
import 'package:geo_metric/features/parcel/data/repositories/drift_parcel_repository.dart';
import 'package:geo_metric/features/parcel/domain/models/polygon_draft.dart';
import 'package:geo_metric/features/parcel/presentation/pages/parcel_detail_page.dart';
import 'package:geo_metric/features/parcel/presentation/pages/photo_polygon_page.dart';
import 'package:geo_metric/features/parcel/presentation/providers/photo_draft_provider.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';

import '../../core/database/test_database.dart';
import '../../shared/widgets/widget_tester_helper.dart';
import '../geotag/photo_shell.dart';
import '../geotag/sample_photos.dart';
import '../home/fake_tiles.dart';
import 'photo_corners.dart';

void main() {
  setUpAll(() async {
    await FakeTiles.prepare();
    await loadAppFont();
  });

  // Aplikasi dengan titik foto tersimpan di letak yang diminta.
  Future<PhotoShell> openWith(
    WidgetTester tester,
    List<GeographicCoordinate> positions, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    final shell = PhotoShell(tester);
    for (final (index, position) in positions.indexed) {
      await shell.repository.save(
        newPhoto(
          index + 1,
          fix: deviceFix(
            latitude: position.latitude,
            longitude: position.longitude,
          ),
        ),
        sampleImage,
      );
    }
    await shell.open(size: size, textScale: textScale);
    return shell;
  }

  // Membuka pemilihan titik dari Beranda.
  Future<PhotoShell> openPage(
    WidgetTester tester, {
    List<GeographicCoordinate>? positions,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    final shell = await openWith(
      tester,
      positions ?? photoCorners,
      size: size,
      textScale: textScale,
    );
    await shell.tapText('Buat Bidang');
    await shell.tapText('Dari Titik Foto');
    return shell;
  }

  PolygonDraft draftOf(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(PhotoPolygonPage)),
  ).read(photoDraftProvider);

  // Nomor foto menurut urutan sudut.
  List<int> orderOf(WidgetTester tester) => [
    for (final vertex in draftOf(tester).vertices)
      int.parse(vertex.photoId!, radix: 16),
  ];

  // Penanda satu foto, apa pun keadaannya.
  Finder pin(int number) =>
      find.bySemanticsLabel(RegExp('^Titik foto $number \\(nomor $number\\)'));

  Future<void> tapPins(WidgetTester tester, List<int> numbers) async {
    for (final number in numbers) {
      await tester.tap(pin(number));
      await tester.pumpAndSettle();
    }
  }

  // Tanda tombol utama bisa ditekan.
  bool isEnabled(WidgetTester tester, String label) =>
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, label))
          .onPressed !=
      null;

  group('masuk', () {
    testWidgets('dari Beranda tanpa menyalakan kamera atau GPS', (
      tester,
    ) async {
      final shell = await openPage(tester);
      expect(find.byType(PhotoPolygonPage), findsOneWidget);
      expect(
        find.text('Pilih 3 titik lagi mengikuti batas lahan.'),
        findsOneWidget,
      );
      expect(isEnabled(tester, 'Selesai'), isFalse);
      expect(shell.camera.opens, 0);
      expect(shell.location.calls, isEmpty);
    });

    testWidgets('dari Peta, termasuk saat penanda disembunyikan', (
      tester,
    ) async {
      final shell = await openWith(tester, photoCorners);
      await shell.tapLabel('Peta');
      await shell.tapLabel('Sembunyikan titik foto');
      await shell.tapText('Buat Bidang');
      await shell.tapText('Dari Titik Foto');
      for (var number = 1; number <= 4; number++) {
        expect(pin(number), findsOneWidget);
      }
    });

    testWidgets('dari Detail titik foto, titiknya langsung terpilih', (
      tester,
    ) async {
      final shell = await openWith(tester, photoCorners);
      await shell.tapLabel('Riwayat');
      await shell.tapText('Titik foto 2');
      await shell.tapText('Buat Bidang dari Titik Ini');
      expect(orderOf(tester), [2]);
      // Batal kembali ke Detail titik foto.
      await shell.goBack();
      await shell.tapText('Buang pilihan');
      expect(find.byType(PhotoDetailPage), findsOneWidget);
      // Selesai membuka Detail bidang, lalu kembali ke tab.
      await shell.tapText('Buat Bidang dari Titik Ini');
      await tapPins(tester, [3, 4]);
      await shell.tapText('Selesai');
      await shell.tapText('Simpan bidang');
      await tester.enterText(find.byType(TextField), 'Kebun');
      await shell.tapText('Simpan bidang');
      expect(find.byType(ParcelDetailPage), findsOneWidget);
      await shell.goBack();
      expect(find.byType(PhotoDetailPage), findsNothing);
      expect(find.byType(PhotoPolygonPage), findsNothing);
    });

    for (final (count, title) in const [
      (0, 'Belum ada titik foto'),
      (1, 'Baru ada 1 titik foto'),
      (2, 'Baru ada 2 titik foto'),
    ]) {
      testWidgets('$count foto mengantar ke kamera', (tester) async {
        final shell = await openPage(
          tester,
          positions: photoCorners.sublist(0, count),
        );
        expect(find.text(title), findsOneWidget);
        expect(find.byType(FlutterMap).hitTestable(), findsNothing);
        await shell.tapText('Ambil Foto Geotag');
        expect(find.byType(PhotoPolygonPage), findsNothing);
        await shell.tapText('Posisi Saya (GPS)');
        expect(find.byType(PhotoCapturePage), findsOneWidget);
      });
    }

    testWidgets('Beranda menampilkan foto sampai menjadi sudut bidang', (
      tester,
    ) async {
      final shell = await openWith(tester, photoCorners);
      Finder pin(int number) =>
          find.bySemanticsLabel('Titik foto $number, penanda nomor $number');
      expect(pin(1), findsOneWidget);
      await DriftParcelRepository(shell.database).save(photoParcel());
      await tester.pumpAndSettle();
      expect(pin(1), findsNothing);
    });

    testWidgets('kegagalan membaca bukan daftar kosong', (tester) async {
      final shell = await openWith(tester, photoCorners);
      shell.failReading(PhotoFailure.storageCorrupt);
      await shell.tapText('Buat Bidang');
      await shell.tapText('Dari Titik Foto');
      expect(find.text('Titik foto belum bisa dibaca'), findsOneWidget);
      expect(find.text('Belum ada titik foto'), findsNothing);
      expect(find.text('Coba lagi'), findsOneWidget);
    });

    testWidgets('foto tanpa berkas tetap bisa dipilih', (tester) async {
      final shell = await openWith(tester, photoCorners);
      shell.storage.files.clear();
      await shell.tapText('Buat Bidang');
      await shell.tapText('Dari Titik Foto');
      await tapPins(tester, [1, 2, 3]);
      expect(isEnabled(tester, 'Selesai'), isTrue);
    });
  });

  group('memilih', () {
    testWidgets('ukuran, urutan, dan tombol mengikuti pilihan', (tester) async {
      await openPage(tester);
      await tapPins(tester, [1, 2]);
      expect(
        find.text('Pilih 1 titik lagi mengikuti batas lahan.'),
        findsOneWidget,
      );
      expect(find.text('—'), findsNWidgets(2));
      expect(isEnabled(tester, 'Selesai'), isFalse);
      await tapPins(tester, [3, 4]);
      expect(find.text('Batas terbentuk'), findsOneWidget);
      expect(find.text('9.600 m²'), findsOneWidget);
      expect(find.text('400 m'), findsOneWidget);
      expect(find.textContaining('0,96 ha'), findsOneWidget);
      expect(isEnabled(tester, 'Selesai'), isTrue);
      expect(
        find.bySemanticsLabel('Titik foto 3 (nomor 3), Titik 3'),
        findsOneWidget,
      );
    });

    testWidgets('ketuk lagi melepas, urungkan mengembalikan urutan', (
      tester,
    ) async {
      final shell = await openPage(tester);
      await tapPins(tester, [1, 2, 3, 4, 2]);
      expect(orderOf(tester), [1, 3, 4]);
      await shell.tapText('Urungkan');
      expect(orderOf(tester), [1, 2, 3, 4]);
    });

    testWidgets('urutan bersilangan tidak bisa diselesaikan', (tester) async {
      final shell = await openPage(tester);
      await tapPins(tester, [1, 3, 2, 4]);
      expect(
        find.text(
          'Garis batas bersilangan. Pilih titik berurutan mengelilingi bidang.',
        ),
        findsOneWidget,
      );
      expect(find.text('—'), findsNWidgets(2));
      expect(isEnabled(tester, 'Selesai'), isFalse);
      await shell.tapText('Urungkan');
      expect(isEnabled(tester, 'Selesai'), isTrue);
    });

    testWidgets('mengetuk peta kosong tidak menambah titik', (tester) async {
      await openPage(tester);
      await tester.tapAt(tester.getCenter(find.byType(FlutterMap).last));
      await tester.pumpAndSettle();
      expect(draftOf(tester).vertices, isEmpty);
    });

    testWidgets('penanda bertumpuk ditanyakan lebih dulu', (tester) async {
      final shell = await openPage(
        tester,
        positions: [...photoCorners, cornerA],
      );
      // Foto 5 menutupi foto 1.
      await tester.tap(pin(5));
      await tester.pumpAndSettle();
      expect(find.text('Pilih titik foto'), findsOneWidget);
      await shell.tapText('Batal');
      expect(draftOf(tester).vertices, isEmpty);
      await tester.tap(pin(5));
      await tester.pumpAndSettle();
      await shell.tapText('Titik foto 1 (nomor 1)');
      expect(orderOf(tester), [1]);
      // Dari sheet yang sama, titik terpilih bisa dilepas.
      await tester.tap(pin(1));
      await tester.pumpAndSettle();
      await shell.tapText('Titik foto 1 (nomor 1)');
      expect(orderOf(tester), isEmpty);
    });

    testWidgets('memilih tidak menggeser peta', (tester) async {
      await openPage(tester);
      MapCamera camera() => tester
          .widget<FlutterMap>(find.byType(FlutterMap).last)
          .mapController!
          .camera;
      final before = (camera().center, camera().zoom);
      await tapPins(tester, [1, 2, 3]);
      expect((camera().center, camera().zoom), before);
    });

    testWidgets('membuang pilihan perlu persetujuan', (tester) async {
      final shell = await openPage(tester);
      await tapPins(tester, [1]);
      await shell.goBack();
      expect(find.text('Buang pilihan titik?'), findsOneWidget);
      await shell.tapText('Lanjut memilih');
      expect(orderOf(tester), [1]);
      await shell.goBack();
      await shell.tapText('Buang pilihan');
      expect(find.byType(PhotoPolygonPage), findsNothing);
      expect(await count(shell.database, 'photo_points'), 4);
      expect(await count(shell.database, 'parcels'), 0);
    });
  });

  group('foto berubah selama memilih', () {
    testWidgets('foto baru dan nama baru tidak mengubah pilihan', (
      tester,
    ) async {
      final shell = await openPage(
        tester,
        positions: photoCorners.sublist(0, 3),
      );
      await tapPins(tester, [1, 2, 3]);
      await shell.repository.rename(photoId(1), 'Patok utara');
      await shell.repository.save(
        newPhoto(
          4,
          fix: deviceFix(
            latitude: cornerD.latitude,
            longitude: cornerD.longitude,
          ),
        ),
        sampleImage,
      );
      await tester.pumpAndSettle();
      expect(orderOf(tester), [1, 2, 3]);
      expect(
        find.bySemanticsLabel('Patok utara (nomor 1), Titik 1'),
        findsOneWidget,
      );
      expect(pin(4), findsOneWidget);
    });

    testWidgets('foto yang dihapus harus dilepas sebelum menyimpan', (
      tester,
    ) async {
      final shell = await openPage(tester);
      await tapPins(tester, [1, 2, 3, 4]);
      await shell.tapText('Selesai');
      expect(find.text('Tinjau bidang'), findsOneWidget);
      await shell.repository.delete(photoId(2));
      await tester.pumpAndSettle();
      // Tinjauan tertutup sendiri.
      expect(find.text('Tinjau bidang'), findsNothing);
      expect(
        find.text(
          'Foto untuk titik 2 sudah dihapus. '
          'Ketuk pin merah untuk melepasnya.',
        ),
        findsOneWidget,
      );
      expect(isEnabled(tester, 'Selesai'), isFalse);
      await tester.tap(
        find.bySemanticsLabel(
          'Titik foto yang dihapus, Titik 2, fotonya sudah dihapus',
        ),
      );
      await tester.pumpAndSettle();
      expect(orderOf(tester), [1, 3, 4]);
      expect(isEnabled(tester, 'Selesai'), isTrue);
    });

    testWidgets('gagal membaca foto tidak membuang pilihan', (tester) async {
      final shell = await openPage(tester);
      await tapPins(tester, [2, 1]);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(PhotoPolygonPage)),
      );
      shell.repository.readFailure = PhotoFailure.storageBusy;
      container.invalidate(photoPointsProvider);
      await tester.pumpAndSettle();
      expect(find.text('Titik foto belum bisa dibaca'), findsOneWidget);
      shell.repository.readFailure = null;
      container.invalidate(photoPointsProvider);
      await tester.pumpAndSettle();
      expect(orderOf(tester), [2, 1]);
      await tapPins(tester, [4]);
      expect(orderOf(tester), [2, 1, 4]);
    });

    testWidgets('foto dihapus saat sheet nama terbuka', (tester) async {
      final shell = await openPage(tester);
      await tapPins(tester, [1, 2, 3, 4]);
      await shell.tapText('Selesai');
      await shell.tapText('Simpan bidang');
      await tester.enterText(find.byType(TextField), 'Kebun');
      await shell.repository.delete(photoId(2));
      await tester.pumpAndSettle();
      await shell.tapText('Simpan bidang');
      expect(find.textContaining('sudah dihapus. Tutup'), findsOneWidget);
      expect(await count(shell.database, 'parcels'), 0);
    });
  });

  // Memilih, meninjau, dan menyimpan bidang.
  Future<PhotoShell> saveParcel(WidgetTester tester) async {
    final shell = await openPage(tester);
    await tapPins(tester, [1, 2, 3, 4]);
    await shell.tapText('Selesai');
    await shell.tapText('Simpan bidang');
    await tester.enterText(find.byType(TextField), 'Kebun Foto');
    await shell.tapText('Simpan bidang');
    return shell;
  }

  group('meninjau dan menyimpan', () {
    testWidgets('kembali dari tinjauan menjaga pilihan', (tester) async {
      final shell = await openPage(tester);
      await tapPins(tester, [1, 2, 3]);
      await shell.tapText('Selesai');
      expect(find.text('Dari Titik Foto'), findsOneWidget);
      expect(find.text('3 titik foto'), findsOneWidget);
      // Foto yang tidak dipilih tidak tampil di tinjauan.
      expect(pin(4), findsNothing);
      await shell.goBack();
      expect(orderOf(tester), [1, 2, 3]);
      expect(pin(4), findsOneWidget);
    });

    testWidgets('bidang tersimpan dan asalnya bisa dibuka', (tester) async {
      final shell = await saveParcel(tester);
      expect(find.byType(ParcelDetailPage), findsOneWidget);
      expect(find.text('Bidang tersimpan di HP ini.'), findsOneWidget);
      expect(find.text('9.600 m²'), findsOneWidget);
      expect(await count(shell.database, 'parcel_vertices'), 4);
      await shell.tapText('Titik foto 3');
      expect(find.byType(PhotoDetailPage), findsOneWidget);
      // Dari foto bisa langsung ke Peta, semua halaman tertutup.
      await shell.tapText('Lihat pada peta');
      expect(find.byType(MapPage), findsOneWidget);
      expect(find.byType(ParcelDetailPage), findsNothing);
    });

    testWidgets('dua tekanan cepat hanya menyimpan sekali', (tester) async {
      final shell = await openPage(tester);
      await tapPins(tester, [1, 2, 3]);
      await shell.tapText('Selesai');
      await shell.tapText('Simpan bidang');
      await tester.enterText(find.byType(TextField), 'Kebun');
      await tester.pumpAndSettle();
      final button = find.text('Simpan bidang').last;
      await tester.tap(button);
      await tester.tap(button, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(await count(shell.database, 'parcels'), 1);
    });

    testWidgets('Detail membedakan foto dihapus dan berkas hilang', (
      tester,
    ) async {
      final shell = await saveParcel(tester);
      shell.storage.files.clear();
      await shell.repository.delete(photoId(2));
      await tester.pumpAndSettle();
      expect(
        find.text('Titik foto sudah dihapus. Letak titik ini tetap.'),
        findsOneWidget,
      );
      // Berkas hilang tidak membuat asalnya dianggap dihapus.
      expect(find.text('Titik foto 1'), findsOneWidget);
      expect(find.text('9.600 m²'), findsOneWidget);
      expect(find.text('400 m'), findsOneWidget);
    });

    testWidgets('Riwayat menampilkan cara pembuatannya', (tester) async {
      final shell = await saveParcel(tester);
      await shell.goBack();
      await shell.tapLabel('Riwayat');
      await shell.tapText('Bidang');
      expect(find.text('Kebun Foto'), findsOneWidget);
      expect(find.textContaining('Dari Titik Foto'), findsOneWidget);
    });
  });

  for (final (name, size, scale) in const [
    ('HP kecil', Size(320, 568), 1.0),
    ('huruf besar', Size(390, 844), 2.0),
    ('mendatar', Size(844, 390), 1.0),
  ]) {
    testWidgets('semua tahap muat di $name', (tester) async {
      final shell = await openPage(tester, size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(PhotoPolygonPage)),
      );
      photoCandidates.forEach(
        container.read(photoDraftProvider.notifier).select,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await shell.tapText('Selesai');
      expect(tester.takeException(), isNull);
      expect(find.text('Tinjau bidang'), findsOneWidget);
    });
  }
}
