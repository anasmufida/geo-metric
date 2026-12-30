import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/app/app_shell.dart';
import 'package:geo_metric/core/map/basemap.dart';
import 'package:geo_metric/core/map/map_config.dart';
import 'package:geo_metric/core/map/map_scale.dart';
import 'package:geo_metric/core/map/widgets/geo_map.dart';
import 'package:geo_metric/core/platform/location/location_failure.dart';
import 'package:geo_metric/core/platform/location/location_source.dart';
import 'package:geo_metric/core/providers/current_location_provider.dart';
import 'package:geo_metric/core/providers/database_provider.dart';
import 'package:geo_metric/core/providers/infrastructure_providers.dart';
import 'package:geo_metric/core/theme/app_theme.dart';
import 'package:geo_metric/features/history/presentation/pages/history_page.dart';
import 'package:geo_metric/features/home/presentation/pages/home_page.dart';
import 'package:geo_metric/features/map/presentation/pages/map_page.dart';
import 'package:geo_metric/features/map/presentation/widgets/position_panel.dart';
import 'package:geo_metric/features/map/presentation/widgets/survey_panel.dart';
import 'package:geo_metric/core/map/widgets/user_location_layer.dart';
import 'package:geo_metric/shared/widgets/feedback/status_banner.dart';
import 'package:geo_metric/shared/widgets/navigation/floating_nav_bar.dart';
import 'package:latlong2/latlong.dart';

import '../core/database/test_database.dart';
import '../core/platform/location/fake_location_source.dart';
import '../features/home/fake_tiles.dart';

import '../shared/widgets/widget_tester_helper.dart';

const osmCredit = '© OpenStreetMap contributors';
const withEsri = [BasemapType.esriWorldImagery, BasemapType.openStreetMap];

void main() {
  setUpAll(() async {
    await FakeTiles.prepare();
    await loadAppFont();
  });

  late List<FakeTiles> created;
  late TileResult Function(String url) result;
  late FakeLocationSource source;
  setUp(() {
    created = [];
    result = (_) => TileResult.loaded;
    source = FakeLocationSource();
  });

  FakeTiles createTiles() {
    final tiles = FakeTiles((url) => result(url));
    created.add(tiles);
    return tiles;
  }

  Future<void> openShell(
    WidgetTester tester, {
    List<BasemapType> basemaps = BasemapType.offered,
    String key = '',
    Size size = const Size(390, 844),
    double textScale = 1,
    bool reduceMotion = false,
  }) async {
    tester.setScreen(size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationSourceProvider.overrideWithValue(source),
          appDatabaseProvider.overrideWithValue(openMemoryDatabase()),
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
          home: AppShell(
            createTiles: createTiles,
            basemaps: basemaps,
            esriApiKey: key,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapLabel(WidgetTester tester, String label) async {
    await tester.tap(find.bySemanticsLabel(label));
    await tester.pumpAndSettle();
  }

  Future<void> openMap(WidgetTester tester) => tapLabel(tester, 'Peta');
  Future<void> locate(WidgetTester tester) =>
      tapLabel(tester, 'Tampilkan posisi saya');

  // Peta milik satu halaman, termasuk saat tabnya tersembunyi.
  MapController controllerIn(WidgetTester tester, Type page) => tester
      .widget<FlutterMap>(
        find.descendant(
          of: find.byType(page, skipOffstage: false),
          matching: find.byType(FlutterMap, skipOffstage: false),
        ),
      )
      .mapController!;

  int selectedTab(WidgetTester tester) =>
      tester.widget<FloatingNavBar>(find.byType(FloatingNavBar)).selectedIndex;

  // Tiru tombol kembali HP.
  Future<void> goBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  group('kerangka', () {
    testWidgets('halaman Peta baru dibuat saat dibuka', (tester) async {
      await openShell(tester);
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(MapPage, skipOffstage: false), findsNothing);
      expect(created, hasLength(1));

      await openMap(tester);
      expect(selectedTab(tester), 1);
      expect(find.byType(MapPage), findsOneWidget);
      expect(find.byType(HomePage), findsNothing);
      expect(created, hasLength(2));
      expect(find.text(osmCredit), findsOneWidget);
      // Membuka halaman tidak meminta lokasi.
      expect(source.calls, isEmpty);
    });

    testWidgets('posisi dan zoom kedua peta terjaga dan terpisah', (
      tester,
    ) async {
      await openShell(tester);
      await openMap(tester);
      const center = LatLng(-7.7, 110.35);
      controllerIn(tester, MapPage).move(center, 17);
      await tester.pumpAndSettle();
      await tapLabel(tester, 'Beranda');
      expect(
        controllerIn(tester, HomePage).camera.center,
        MapConfig.initialCenter,
      );
      final requests = created.length;
      await openMap(tester);
      expect(controllerIn(tester, MapPage).camera.center, center);
      expect(controllerIn(tester, MapPage).camera.zoom, 17);
      // Kembali ke tab lama tidak memuat ulang peta.
      expect(created, hasLength(requests));
    });

    testWidgets('Riwayat terbuka langsung dari Beranda', (tester) async {
      await openShell(tester);
      await tapLabel(tester, 'Riwayat');
      expect(selectedTab(tester), 2);
      expect(find.byType(HistoryPage), findsOneWidget);
      // Peta tidak ikut dibuat, dan peta Beranda tidak dimuat ulang.
      expect(find.byType(MapPage, skipOffstage: false), findsNothing);
      expect(created, hasLength(1));
      await openMap(tester);
      await tapLabel(tester, 'Riwayat');
      await goBack(tester);
      expect(selectedTab(tester), 0);
    });

    testWidgets('tombol kembali menutup panel, lalu ke Beranda, lalu keluar', (
      tester,
    ) async {
      final exits = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.pop') exits.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await openShell(tester);
      await openMap(tester);
      await locate(tester);
      expect(find.byType(PositionPanel), findsOneWidget);
      await goBack(tester);
      expect(find.byType(PositionPanel), findsNothing);
      expect(selectedTab(tester), 1);
      await goBack(tester);
      expect(selectedTab(tester), 0);
      expect(exits, isEmpty);
      await goBack(tester);
      expect(exits, hasLength(1));
    });

    testWidgets('peta dasar dipakai bersama tanpa memuat peta tersembunyi', (
      tester,
    ) async {
      await openShell(tester, basemaps: withEsri, key: 'kunci-tes');
      await openMap(tester);
      await tapLabel(tester, 'Ganti peta dasar');
      await tester.tap(find.text('Satelit (Esri)'));
      await tester.pump();
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();
      expect(find.text(BasemapType.esriWorldImagery.attribution), findsOne);
      // Hanya peta yang terlihat yang dimuat ulang.
      expect(created, hasLength(3));
      await tapLabel(tester, 'Beranda');
      expect(created, hasLength(4));
      expect(created.last.urls, everyElement(contains('World_Imagery')));
      expect(find.text(BasemapType.esriWorldImagery.attribution), findsOne);
    });

    testWidgets('Esri tetap tersembunyi di halaman Peta', (tester) async {
      await openShell(tester, key: 'kunci-tes');
      await openMap(tester);
      await tapLabel(tester, 'Ganti peta dasar');
      expect(find.text('Jalan (OpenStreetMap)'), findsOneWidget);
      expect(find.textContaining('Esri'), findsNothing);
      expect(
        created.expand((tiles) => tiles.urls),
        everyElement(startsWith('https://tile.openstreetmap.org/')),
      );
    });

    for (final (size, scale) in const [
      (Size(320, 568), 1.0),
      (Size(320, 568), 2.0),
      (Size(390, 844), 2.0),
      (Size(844, 390), 1.0),
      (Size(820, 1180), 1.0),
    ]) {
      testWidgets('Peta muat di $size dengan teks $scale kali', (tester) async {
        await openShell(tester, size: size, textScale: scale);
        await openMap(tester);
        expect(tester.takeException(), isNull);
        await locate(tester);
        expect(find.byType(PositionPanel), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('panel berganti tanpa gerakan saat dikurangi', (tester) async {
      await openShell(tester, reduceMotion: true);
      await openMap(tester);
      await locate(tester);
      expect(find.byType(PositionPanel), findsOneWidget);
      expect(find.byType(SurveyPanel), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('lokasi', () {
    testWidgets('titik, lingkaran, dan peta mengikuti posisi', (tester) async {
      await openShell(tester);
      await openMap(tester);
      controllerIn(tester, MapPage).move(MapConfig.initialCenter, 16.5);
      await tester.pumpAndSettle();
      await locate(tester);
      const point = LatLng(-7.7, 110.35);
      final camera = controllerIn(tester, MapPage).camera;
      expect(camera.center.latitude, closeTo(point.latitude, 1e-6));
      expect(camera.center.longitude, closeTo(point.longitude, 1e-6));
      expect(camera.zoom, 16.5);
      final marker = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
      expect(marker.markers.single.point, point);
      final circle = tester
          .widget<CircleLayer>(find.byType(CircleLayer))
          .circles
          .single;
      expect(circle.point, point);
      expect(circle.radius, 3.4);
      expect(circle.useRadiusInMeter, isTrue);
      expect(find.text('GPS ± 3,4 m'), findsOneWidget);
      expect(find.text('Posisi ditemukan · ± 3,4 m'), findsOneWidget);
      expect(find.text('-7.700000, 110.350000'), findsOneWidget);
    });

    testWidgets('akurasi kosong tidak menggambar lingkaran', (tester) async {
      source.result = sampleFix(accuracy: null);
      await openShell(tester);
      await openMap(tester);
      await locate(tester);
      expect(find.byType(UserLocationLayer), findsOneWidget);
      expect(find.byType(CircleLayer), findsNothing);
      expect(find.textContaining('Akurasi tidak diketahui'), findsWidgets);
    });

    testWidgets('posisi perkiraan dan posisi lama tidak ditulis presisi', (
      tester,
    ) async {
      source
        ..approximate = true
        ..result = sampleFix(accuracy: 2000);
      await openShell(tester);
      await openMap(tester);
      await locate(tester);
      expect(find.text('Lokasi perkiraan · ± 2000 m'), findsNWidgets(2));
      source
        ..approximate = false
        ..result = sampleFix(age: const Duration(minutes: 10));
      await locate(tester);
      expect(find.text('Posisi lama · ± 3,4 m'), findsNWidgets(2));
    });

    testWidgets('panel bisa ditutup dan dibuka tanpa mencari lagi', (
      tester,
    ) async {
      await openShell(tester);
      await openMap(tester);
      await locate(tester);
      await tester.tap(find.text('Posisi saya'));
      await tester.pumpAndSettle();
      expect(find.byType(SurveyPanel), findsOneWidget);
      await tester.tap(find.text('GPS ± 3,4 m'));
      await tester.pumpAndSettle();
      expect(find.byType(PositionPanel), findsOneWidget);
      expect(source.count('fix'), 1);
    });

    testWidgets('selama mencari tombol terkunci dan pesan tampil', (
      tester,
    ) async {
      source.gate = Completer();
      await openShell(tester);
      await openMap(tester);
      await locate(tester);
      expect(find.textContaining('Mencari posisi'), findsOneWidget);
      await locate(tester);
      expect(source.count('fix'), 1);
      source.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.textContaining('Mencari posisi'), findsNothing);
      expect(find.byType(PositionPanel), findsOneWidget);
    });

    testWidgets('peta tidak bergerak jika pengguna sempat berpindah tab', (
      tester,
    ) async {
      source.gate = Completer();
      await openShell(tester);
      await openMap(tester);
      await locate(tester);
      await tapLabel(tester, 'Beranda');
      source.gate!.complete();
      await tester.pumpAndSettle();
      await openMap(tester);
      expect(
        controllerIn(tester, MapPage).camera.center,
        MapConfig.initialCenter,
      );
      expect(find.byType(PositionPanel), findsNothing);
      // Hasilnya tetap bisa dibuka lewat label akurasi.
      expect(find.text('GPS ± 3,4 m'), findsOneWidget);
    });

    testWidgets('peta tidak bergerak setelah aplikasi disembunyikan', (
      tester,
    ) async {
      source.gate = Completer();
      await openShell(tester);
      await openMap(tester);
      await locate(tester);
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      source.gate!.complete();
      await tester.pumpAndSettle();
      expect(
        controllerIn(tester, MapPage).camera.center,
        MapConfig.initialCenter,
      );
    });

    testWidgets('halaman dibuang saat mencari tidak menimbulkan error', (
      tester,
    ) async {
      source.gate = Completer();
      await openShell(tester);
      await openMap(tester);
      await locate(tester);
      await tester.pumpWidget(const SizedBox());
      source.gate!.complete();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('izin ditolak bisa diminta lagi dari pesan', (tester) async {
      source
        ..access = LocationAccess.denied
        ..answer = LocationAccess.denied;
      await openShell(tester);
      await openMap(tester);
      await locate(tester);
      source.answer = LocationAccess.granted;
      await tester.tap(find.textContaining('Izin lokasi ditolak'));
      await tester.pumpAndSettle();
      expect(source.count('request'), 2);
      expect(find.byType(PositionPanel), findsOneWidget);
    });

    testWidgets('izin permanen menawarkan pengaturan, bukan membukanya', (
      tester,
    ) async {
      source.access = LocationAccess.deniedForever;
      await openShell(tester);
      await openMap(tester);
      await locate(tester);
      expect(find.text('Akses lokasi ditolak'), findsOneWidget);
      expect(source.count('app settings'), 0);
      await tester.tap(find.text('Buka pengaturan'));
      await tester.pumpAndSettle();
      expect(source.count('app settings'), 1);

      // Izin diaktifkan, lalu pengguna kembali ke aplikasi.
      source.access = LocationAccess.granted;
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(find.byType(StatusBanner), findsNothing);
      expect(source.count('fix'), 0);
    });

    testWidgets('lokasi mati menawarkan pengaturan lokasi', (tester) async {
      source.serviceOn = false;
      await openShell(tester);
      await openMap(tester);
      await locate(tester);
      expect(find.text('Lokasi HP mati'), findsOneWidget);
      await tester.tap(find.text('Nanti saja'));
      await tester.pumpAndSettle();
      expect(source.count('location settings'), 0);
      // Pesan tetap tampil dan membuka penjelasan yang sama.
      await tester.tap(find.textContaining('Lokasi HP mati'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buka pengaturan lokasi'));
      await tester.pumpAndSettle();
      expect(source.count('location settings'), 1);
    });

    for (final failure in [
      LocationFailure.timeout,
      LocationFailure.unavailable,
      LocationFailure.invalid,
      LocationFailure.platform,
    ]) {
      testWidgets('gagal ${failure.name} bisa dicoba lagi', (tester) async {
        source.result = failure;
        await openShell(tester);
        await openMap(tester);
        await locate(tester);
        final banner = find.byType(StatusBanner);
        expect(banner, findsOneWidget);
        // Masalah GPS tidak disebut masalah internet.
        expect(find.textContaining('internet'), findsNothing);
        source.result = sampleFix();
        await tester.tap(banner);
        await tester.pumpAndSettle();
        expect(find.byType(PositionPanel), findsOneWidget);
      });
    }

    testWidgets('posisi tetap didapat saat peta offline, lalu peta pulih', (
      tester,
    ) async {
      result = (_) => TileResult.offline;
      await openShell(tester);
      await openMap(tester);
      await tester.pump(GeoMap.errorGrace);
      await tester.pumpAndSettle();
      await locate(tester);
      expect(find.text('GPS ± 3,4 m'), findsOneWidget);
      final failed = find.textContaining('Peta gagal dimuat');
      expect(failed, findsOneWidget);
      result = (_) => TileResult.loaded;
      await tester.tap(failed);
      await tester.pumpAndSettle();
      expect(failed, findsNothing);
      expect(find.byType(UserLocationLayer), findsOneWidget);
    });
  });

  group('lokasi bersama Beranda dan Peta', () {
    const point = LatLng(-7.7, 110.35);

    // Titik biru milik satu halaman, termasuk di tab tersembunyi.
    Finder dotIn(Type page) => find.descendant(
      of: find.byType(page, skipOffstage: false),
      matching: find.byType(UserLocationLayer, skipOffstage: false),
      skipOffstage: false,
    );

    void expectCenter(WidgetTester tester, Type page, LatLng center) {
      final camera = controllerIn(tester, page).camera;
      expect(camera.center.latitude, closeTo(center.latitude, 1e-6));
      expect(camera.center.longitude, closeTo(center.longitude, 1e-6));
    }

    testWidgets('tidak ada titik di pusat awal sebelum dicari', (tester) async {
      await openShell(tester);
      expect(dotIn(HomePage), findsNothing);
      expect(find.textContaining('Lokasi saya'), findsNothing);
      await openMap(tester);
      expect(dotIn(MapPage), findsNothing);
      expect(source.calls, isEmpty);
    });

    testWidgets('Beranda menggeser petanya dan menampilkan akurasi', (
      tester,
    ) async {
      await openShell(tester);
      controllerIn(tester, HomePage).move(MapConfig.initialCenter, 16.5);
      await tester.pumpAndSettle();
      await locate(tester);
      expectCenter(tester, HomePage, point);
      expect(controllerIn(tester, HomePage).camera.zoom, 16.5);
      expect(find.text('Lokasi saya · ± 3,4 m'), findsOneWidget);
      final circle = tester.widget<CircleLayer>(find.byType(CircleLayer));
      expect(circle.circles.single.radius, 3.4);
      expect(circle.circles.single.useRadiusInMeter, isTrue);
      // Tetap di Beranda.
      expect(selectedTab(tester), 0);
    });

    testWidgets('posisi dari Beranda langsung ada saat Peta dibuka', (
      tester,
    ) async {
      await openShell(tester);
      await locate(tester);
      await openMap(tester);
      expect(dotIn(MapPage), findsOneWidget);
      expect(find.text('GPS ± 3,4 m'), findsOneWidget);
      expectCenter(tester, MapPage, point);
      expect(source.count('fix'), 1);
    });

    testWidgets('kamera Peta yang sudah terbuka tidak ikut bergeser', (
      tester,
    ) async {
      await openShell(tester);
      await openMap(tester);
      await tapLabel(tester, 'Beranda');
      await locate(tester);
      expectCenter(tester, HomePage, point);
      expectCenter(tester, MapPage, MapConfig.initialCenter);
      await openMap(tester);
      expect(dotIn(MapPage), findsOneWidget);
      // Label akurasi membawa peta ke titik tanpa mencari lagi.
      await tester.tap(find.text('GPS ± 3,4 m'));
      await tester.pumpAndSettle();
      expectCenter(tester, MapPage, point);
      expect(source.count('fix'), 1);
    });

    testWidgets('posisi dari Peta tampil di Beranda tanpa menggesernya', (
      tester,
    ) async {
      await openShell(tester);
      await openMap(tester);
      await locate(tester);
      await tapLabel(tester, 'Beranda');
      expect(dotIn(HomePage), findsOneWidget);
      expectCenter(tester, HomePage, MapConfig.initialCenter);
      expect(source.count('fix'), 1);
    });

    testWidgets('pencarian dari Beranda mengunci tombol di Peta', (
      tester,
    ) async {
      source.gate = Completer();
      await openShell(tester);
      await locate(tester);
      expect(find.textContaining('Mencari posisi'), findsOneWidget);
      await openMap(tester);
      await locate(tester);
      expect(source.count('fix'), 1);
      source.gate!.complete();
      await tester.pumpAndSettle();
      expect(dotIn(MapPage), findsOneWidget);
      // Beranda sudah ditinggalkan, jadi petanya tidak digeser.
      expectCenter(tester, HomePage, MapConfig.initialCenter);
    });

    testWidgets('posisi menua ditandai lama di kedua halaman', (tester) async {
      await openShell(tester);
      await locate(tester);
      await tester.pump(CurrentLocation.oldAfter + const Duration(seconds: 1));
      expect(find.text('Lokasi saya · ± 3,4 m'), findsNothing);
      expect(find.text('Posisi lama · ± 3,4 m'), findsOneWidget);
      await openMap(tester);
      expect(find.text('Posisi lama · ± 3,4 m'), findsOneWidget);
      expect(source.count('fix'), 1);
    });

    testWidgets('izin ditolak permanen di Beranda, lalu diperbaiki', (
      tester,
    ) async {
      source.access = LocationAccess.deniedForever;
      await openShell(tester);
      await openMap(tester);
      await tapLabel(tester, 'Beranda');
      await locate(tester);
      expect(find.text('Akses lokasi ditolak'), findsOneWidget);
      await tester.tap(find.text('Buka pengaturan'));
      await tester.pumpAndSettle();
      expect(source.count('app settings'), 1);
      source
        ..access = LocationAccess.granted
        ..calls.clear();
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(find.byType(StatusBanner), findsNothing);
      // Dua halaman hidup, tetapi izin diperiksa satu kali.
      expect(source.calls, ['service', 'check']);
    });

    for (final (size, scale) in const [
      (Size(320, 568), 2.0),
      (Size(844, 390), 1.0),
      (Size(820, 1180), 1.0),
    ]) {
      testWidgets('Beranda muat di $size dengan teks $scale kali', (
        tester,
      ) async {
        await openShell(tester, size: size, textScale: scale);
        final button = find.bySemanticsLabel('Tampilkan posisi saya');
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await locate(tester);
        expect(dotIn(HomePage), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('skala mengikuti zoom dan lintang', (tester) async {
    await openShell(tester);
    await openMap(tester);
    final controller = controllerIn(tester, MapPage);
    for (final (center, zoom) in const [
      (LatLng(0, 110), 15.0),
      (LatLng(0, 110), 18.0),
      (LatLng(60, 110), 15.0),
    ]) {
      controller.move(center, zoom);
      await tester.pumpAndSettle();
      final expected = MapScale.fit(
        latitude: controller.camera.center.latitude,
        zoom: zoom,
        maxWidth: 64,
      );
      expect(find.text(expected.label), findsOneWidget);
      final line = find.byKey(const ValueKey('map-scale-line'));
      expect(tester.getSize(line).width, closeTo(expected.width, 0.01));
    }
  });
}
