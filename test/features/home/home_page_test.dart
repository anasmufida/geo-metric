import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/app/app_shell.dart';
import 'package:geo_metric/core/map/basemap.dart';
import 'package:geo_metric/core/map/map_config.dart';
import 'package:geo_metric/core/map/tile_failure.dart';
import 'package:geo_metric/core/map/widgets/geo_map.dart';
import 'package:geo_metric/core/providers/database_provider.dart';
import 'package:geo_metric/core/theme/app_theme.dart';
import 'package:geo_metric/features/home/presentation/pages/guide_page.dart';
import 'package:geo_metric/features/home/presentation/widgets/home_action_cards.dart';
import 'package:geo_metric/shared/widgets/feedback/status_banner.dart';
import 'package:geo_metric/shared/widgets/navigation/floating_nav_bar.dart';
import 'package:geo_metric/shared/widgets/sheets/option_sheet.dart';
import 'package:latlong2/latlong.dart';

import '../../core/database/test_database.dart';
import '../../shared/widgets/widget_tester_helper.dart';
import 'fake_tiles.dart';

const osmCredit = '© OpenStreetMap contributors';
const osmLabel = 'Jalan (OpenStreetMap)';
const esriLabel = 'Satelit (Esri)';

// Daftar dengan Esri, untuk menjaga alurnya selama belum ditawarkan.
const withEsri = [BasemapType.esriWorldImagery, BasemapType.openStreetMap];

// Tile kosong untuk memanggil callback secara langsung.
class _FakeTileImage extends Fake implements TileImage {
  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) => 'tile';
}

void main() {
  setUpAll(() async {
    await FakeTiles.prepare();
    await loadAppFont();
  });

  // Semua pengambil tile yang dibuat selama satu tes.
  late List<FakeTiles> created;
  // Hasil tile, bisa diubah di tengah tes.
  late TileResult Function(String url) result;
  setUp(() {
    created = [];
    result = (_) => TileResult.loaded;
  });

  FakeTiles createTiles() {
    final tiles = FakeTiles((url) => result(url));
    created.add(tiles);
    return tiles;
  }

  Future<void> openHome(
    WidgetTester tester, {
    List<BasemapType> basemaps = BasemapType.offered,
    String key = '',
    Size size = const Size(390, 844),
    double textScale = 1,
    EdgeInsets safe = EdgeInsets.zero,
    bool reduceMotion = false,
  }) async {
    tester.setScreen(size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(openMemoryDatabase()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, page) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              padding: safe,
              viewPadding: safe,
              disableAnimations: reduceMotion,
            ),
            child: page!,
          ),
          home: AppShell(
            createTiles: createTiles,
            basemaps: basemaps,
            esriApiKey: key,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  MapController controllerOf(WidgetTester tester) =>
      tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!;

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(find.bySemanticsLabel('Ganti peta dasar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();
  }

  group('halaman', () {
    testWidgets('menampilkan header, peta, kartu, dan navigasi', (
      tester,
    ) async {
      await openHome(tester);
      await tester.pumpAndSettle();
      expect(find.text('GeoMetric'), findsOneWidget);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text(osmCredit), findsOneWidget);
      expect(find.text('Foto Geotag'), findsOneWidget);
      expect(find.text('Buat Bidang'), findsOneWidget);
      expect(find.byType(FloatingNavBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('kartu berhenti sebelum kapsul navigasi', (tester) async {
      await openHome(
        tester,
        size: const Size(402, 874),
        safe: const EdgeInsets.only(top: 62, bottom: 34),
      );
      final cards = tester.getRect(find.byType(HomeActionCards));
      final capsule = tester.getRect(find.bySemanticsLabel('Beranda'));
      expect(cards.bottom, lessThanOrEqualTo(capsule.top));
      // Header berada di bawah status bar.
      expect(tester.getRect(find.text('GeoMetric')).top, greaterThan(62));
      // Halaman tidak perlu digulir pada ukuran biasa.
      final scroll = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(scroll.position.maxScrollExtent, 0);
    });

    for (final (size, scale) in const [
      (Size(320, 568), 1.0),
      (Size(320, 568), 2.0),
      (Size(390, 844), 2.0),
      (Size(844, 390), 1.0),
      (Size(820, 1180), 1.0),
    ]) {
      testWidgets('muat di $size dengan teks $scale kali', (tester) async {
        await openHome(tester, size: size, textScale: scale);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // Kartu tetap bisa dicapai dan tidak tertutup navigasi.
        await tester.drag(find.text('GeoMetric'), const Offset(0, -2000));
        await tester.pumpAndSettle();
        final cards = tester.getRect(find.byType(HomeActionCards));
        final capsule = tester.getRect(find.bySemanticsLabel('Beranda'));
        expect(cards.bottom, lessThanOrEqualTo(capsule.top));
      });
    }

    testWidgets('Bantuan menjelaskan alur, lalu bisa ditutup', (tester) async {
      await openHome(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Bantuan'));
      await tester.pumpAndSettle();
      expect(find.byType(GuidePage), findsOneWidget);
      expect(find.text('1. Foto setiap patok'), findsOneWidget);
      expect(find.text('2. Jadikan bidang'), findsOneWidget);
      expect(find.text('3. Kirim laporan'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Kembali'));
      await tester.pumpAndSettle();
      expect(find.byType(GuidePage), findsNothing);
      final nav = tester.widget<FloatingNavBar>(find.byType(FloatingNavBar));
      expect(nav.selectedIndex, 0);
    });

    testWidgets('Bantuan mengantar ke pilihan foto', (tester) async {
      await openHome(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Bantuan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mulai foto patok'));
      await tester.pumpAndSettle();
      expect(find.byType(GuidePage), findsNothing);
      expect(find.text('Posisi Saya (GPS)'), findsOneWidget);
    });

    testWidgets('Bantuan muat di layar kecil dengan teks besar', (
      tester,
    ) async {
      await openHome(tester, size: const Size(320, 568), textScale: 2);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Bantuan'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Bukan ukuran resmi'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('kartu Foto Geotag membuka pilihan letak', (tester) async {
      await openHome(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Foto Geotag'));
      await tester.pumpAndSettle();
      expect(find.text('Ambil Foto Geotag'), findsOneWidget);
      expect(find.text('Posisi Saya (GPS)'), findsOneWidget);
    });

    testWidgets('sheet langsung tampil saat gerakan dikurangi', (tester) async {
      await openHome(tester, reduceMotion: true);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Ganti peta dasar'));
      await tester.pump();
      await tester.pump();
      final top = tester.getTopLeft(find.text('Peta dasar'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Peta dasar')), top);
    });
  });

  group('peta', () {
    testWidgets('mulai dari titik awal dengan OpenStreetMap', (tester) async {
      await openHome(tester);
      await tester.pumpAndSettle();
      final camera = controllerOf(tester).camera;
      expect(camera.center, MapConfig.initialCenter);
      expect(camera.zoom, MapConfig.initialZoom);
      expect(created.single.urls, isNotEmpty);
      expect(
        created.single.urls,
        everyElement(startsWith('https://tile.openstreetmap.org/15/')),
      );
    });

    testWidgets('bisa digeser tetapi tidak bisa diputar', (tester) async {
      await openHome(tester);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(FlutterMap), const Offset(80, 60));
      await tester.pumpAndSettle();
      expect(
        controllerOf(tester).camera.center,
        isNot(MapConfig.initialCenter),
      );
      final options = tester
          .widget<FlutterMap>(find.byType(FlutterMap))
          .options;
      expect(
        InteractiveFlag.hasRotate(options.interactionOptions.flags),
        isFalse,
      );
    });

    testWidgets('dua jari memperbesar peta', (tester) async {
      await openHome(tester);
      await tester.pumpAndSettle();
      final center = tester.getCenter(find.byType(FlutterMap));
      final a = await tester.startGesture(center - const Offset(20, 0));
      final b = await tester.startGesture(center + const Offset(20, 0));
      for (var i = 0; i < 6; i++) {
        await a.moveBy(const Offset(-15, 0));
        await b.moveBy(const Offset(15, 0));
        await tester.pump();
      }
      await a.up();
      await b.up();
      await tester.pumpAndSettle();
      expect(
        controllerOf(tester).camera.zoom,
        greaterThan(MapConfig.initialZoom),
      );
    });

    testWidgets('kredit menjelaskan lisensi dan alamatnya', (tester) async {
      await openHome(tester);
      await tester.pumpAndSettle();
      expect(
        tester
            .getSize(
              find
                  .ancestor(
                    of: find.text(osmCredit),
                    matching: find.byType(GestureDetector),
                  )
                  .first,
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.text(osmCredit));
      await tester.pumpAndSettle();
      expect(find.textContaining('ODbL'), findsOneWidget);
      expect(find.text('openstreetmap.org/copyright'), findsOneWidget);
    });
  });

  group('ganti peta dasar', () {
    testWidgets('Esri disembunyikan dan tidak pernah diminta', (tester) async {
      // Kunci sengaja diisi, karena penundaan tidak bergantung pada kunci.
      await openHome(tester, key: 'kunci-tes');
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Ganti peta dasar'));
      await tester.pumpAndSettle();
      expect(find.text(osmLabel), findsOneWidget);
      expect(find.textContaining('Esri'), findsNothing);
      expect(find.textContaining('ArcGIS'), findsNothing);
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();
      expect(find.byType(OptionSheet<BasemapType>), findsNothing);
      expect(find.text(osmCredit), findsOneWidget);
      // Peta tidak dimuat ulang dan semua alamat milik OpenStreetMap.
      expect(created, hasLength(1));
      expect(
        created.single.urls,
        everyElement(startsWith('https://tile.openstreetmap.org/')),
      );
    });

    testWidgets('Esri terkunci jika tidak ada kunci', (tester) async {
      await openHome(tester, basemaps: withEsri);
      await tester.pumpAndSettle();
      await choose(tester, esriLabel);
      expect(find.text(osmCredit), findsOneWidget);
      expect(created, hasLength(1));
      await tester.tap(find.bySemanticsLabel('Ganti peta dasar'));
      await tester.pumpAndSettle();
      expect(find.text('Belum tersedia, perlu kunci ArcGIS'), findsOneWidget);
    });

    testWidgets('mengganti tile dan kredit, posisi tetap', (tester) async {
      await openHome(tester, basemaps: withEsri, key: 'kunci-tes');
      await tester.pumpAndSettle();
      final controller = controllerOf(tester);
      const center = LatLng(-0.05, 109.35);
      controller.move(center, 17);
      await tester.pumpAndSettle();

      await choose(tester, esriLabel);
      expect(controllerOf(tester), same(controller));
      expect(controller.camera.center, center);
      expect(controller.camera.zoom, 17);
      expect(find.text(BasemapType.esriWorldImagery.attribution), findsOne);
      expect(find.text(osmCredit), findsNothing);
      // Hanya satu lapisan tile, dan pengambil lama sudah ditutup.
      expect(find.byType(TileLayer), findsOneWidget);
      expect(created.first.isDisposed, isTrue);
      expect(created.last.isDisposed, isFalse);
      expect(
        created.last.urls,
        everyElement(
          allOf(contains('World_Imagery'), endsWith('?token=kunci-tes')),
        ),
      );

      await choose(tester, osmLabel);
      expect(find.text(osmCredit), findsOneWidget);
      expect(controller.camera.center, center);
    });

    testWidgets('pilihan baru dipakai setelah Terapkan', (tester) async {
      await openHome(tester, basemaps: withEsri, key: 'kunci-tes');
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Ganti peta dasar'));
      await tester.pumpAndSettle();
      final semantics = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.text(osmLabel)),
        isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true),
      );
      await tester.tap(find.text(esriLabel));
      await tester.pump();
      expect(
        tester.getSemantics(find.text(esriLabel)),
        isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true),
      );
      semantics.dispose();
      // Tutup tanpa menerapkan.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(OptionSheet<BasemapType>), findsNothing);
      expect(created, hasLength(1));
      expect(find.text(osmCredit), findsOneWidget);
    });

    testWidgets('berkali-kali berganti tetap satu peta aktif', (tester) async {
      // Tile tidak pernah selesai, jadi pergantian terjadi di tengah pemuatan.
      result = (_) => TileResult.pending;
      await openHome(tester, basemaps: withEsri, key: 'kunci-tes');
      for (var i = 0; i < 6; i++) {
        await choose(tester, i.isEven ? esriLabel : osmLabel);
      }
      expect(created, hasLength(7));
      expect(created.where((tiles) => !tiles.isDisposed), hasLength(1));
      expect(find.byType(TileLayer), findsOneWidget);
      expect(find.text(osmCredit), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('pemuatan', () {
    testWidgets('pesan memuat hilang setelah tile tampil', (tester) async {
      result = (_) => TileResult.pending;
      await openHome(tester);
      expect(find.text('Memuat peta'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());

      result = (_) => TileResult.loaded;
      await openHome(tester);
      await tester.pumpAndSettle();
      expect(find.byType(StatusBanner), findsNothing);
    });

    testWidgets('semua tile gagal lalu berhasil setelah dicoba lagi', (
      tester,
    ) async {
      result = (_) => TileResult.failed;
      await openHome(tester);
      await tester.pump(GeoMap.errorGrace);
      await tester.pumpAndSettle();
      final failed = find.textContaining('Peta gagal dimuat');
      expect(failed, findsOneWidget);
      // Kredit tetap terlihat saat gagal.
      expect(find.text(osmCredit), findsOneWidget);

      result = (_) => TileResult.loaded;
      await tester.tap(failed);
      await tester.pumpAndSettle();
      expect(find.byType(StatusBanner), findsNothing);
      expect(created, hasLength(2));
      expect(created.first.isDisposed, isTrue);
    });

    for (final (cause, message) in const [
      (TileResult.offline, 'Periksa internet, lalu coba lagi'),
      (TileResult.timeout, 'Server terlalu lama menjawab, coba lagi'),
      (TileResult.unauthorized, 'Kunci Esri salah atau kedaluwarsa'),
      (TileResult.forbidden, 'Penyedia peta menolak akses'),
      (TileResult.rateLimited, 'Permintaan terlalu banyak, coba lagi nanti'),
      (TileResult.server, 'Server peta bermasalah, coba lagi nanti'),
      (TileResult.failed, 'Coba lagi'),
    ]) {
      testWidgets('penyebab ${cause.name} punya pesan sendiri', (tester) async {
        result = (_) => cause;
        await openHome(tester);
        await tester.pump(GeoMap.errorGrace);
        await tester.pump();
        expect(find.text('Peta gagal dimuat. $message'), findsOneWidget);
      });
    }

    testWidgets('mencoba lagi bisa gagal dengan penyebab baru', (tester) async {
      result = (_) => TileResult.offline;
      await openHome(tester);
      await tester.pump(GeoMap.errorGrace);
      await tester.pump();
      result = (_) => TileResult.server;
      await tester.tap(find.textContaining('Peta gagal dimuat'));
      await tester.pump();
      expect(find.text('Memuat peta'), findsOneWidget);
      // Satu frame lagi agar kabar gagal diterima.
      await tester.pump();
      await tester.pump(GeoMap.errorGrace);
      await tester.pump();
      expect(find.textContaining('Server peta bermasalah'), findsOneWidget);
      expect(find.textContaining('Periksa internet'), findsNothing);
    });

    testWidgets('kunci Esri ditolak lalu kembali ke OpenStreetMap', (
      tester,
    ) async {
      result = (url) =>
          url.contains('arcgis') ? TileResult.unauthorized : TileResult.loaded;
      await openHome(tester, basemaps: withEsri, key: 'kunci-tes');
      await tester.pumpAndSettle();
      await choose(tester, esriLabel);
      await tester.pump(GeoMap.errorGrace);
      await tester.pump();
      expect(find.textContaining('Kunci Esri salah'), findsOneWidget);
      expect(find.textContaining('kunci-tes'), findsNothing);
      await choose(tester, osmLabel);
      expect(find.byType(StatusBanner), findsNothing);
      expect(find.text(osmCredit), findsOneWidget);
    });

    testWidgets('kegagalan peta lama tidak mengubah peta baru', (tester) async {
      await openHome(tester, basemaps: withEsri, key: 'kunci-tes');
      await tester.pumpAndSettle();
      final old = tester.widget<TileLayer>(find.byType(TileLayer));
      await choose(tester, esriLabel);
      // Panggil kabar gagal milik lapisan yang sudah dibuang.
      old.errorTileCallback!(_FakeTileImage(), TileFailure.server, null);
      await tester.pump();
      await tester.pump(GeoMap.errorGrace);
      expect(find.byType(StatusBanner), findsNothing);
    });

    testWidgets('sebagian tile gagal diberi pesan berbeda', (tester) async {
      var count = 0;
      result = (_) => count++ == 0 ? TileResult.failed : TileResult.loaded;
      await openHome(tester);
      await tester.pumpAndSettle();
      expect(find.textContaining('Sebagian peta gagal'), findsOneWidget);
      expect(find.textContaining('Peta gagal dimuat'), findsNothing);
      // Peta tidak berubah menjadi gagal total setelah batas waktu.
      await tester.pump(GeoMap.loadTimeout);
      expect(find.textContaining('Peta gagal dimuat'), findsNothing);
    });

    testWidgets('server yang diam tidak membuat peta memuat selamanya', (
      tester,
    ) async {
      result = (_) => TileResult.pending;
      await openHome(tester);
      await tester.pump(GeoMap.loadTimeout);
      await tester.pump();
      expect(find.text('Memuat peta'), findsNothing);
      expect(find.textContaining('Peta gagal dimuat'), findsOneWidget);
    });

    testWidgets('menutup halaman saat memuat tidak menimbulkan error', (
      tester,
    ) async {
      result = (_) => TileResult.pending;
      await openHome(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(GeoMap.loadTimeout);
      expect(tester.takeException(), isNull);
      expect(created.single.isDisposed, isTrue);
    });
  });
}
