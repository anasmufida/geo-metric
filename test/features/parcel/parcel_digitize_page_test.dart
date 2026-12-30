import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/app/app_shell.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/map/map_config.dart';
import 'package:geo_metric/core/map/widgets/user_location_layer.dart';
import 'package:geo_metric/core/providers/current_location_provider.dart';
import 'package:geo_metric/core/providers/database_provider.dart';
import 'package:geo_metric/core/providers/infrastructure_providers.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/core/theme/app_theme.dart';
import 'package:geo_metric/features/map/presentation/pages/map_page.dart';
import 'package:geo_metric/features/parcel/domain/models/polygon_draft.dart';
import 'package:geo_metric/features/parcel/presentation/pages/parcel_digitize_page.dart';
import 'package:geo_metric/features/parcel/presentation/providers/parcel_draft_provider.dart';
import 'package:geo_metric/features/parcel/presentation/widgets/review_panel.dart';
import 'package:geo_metric/features/parcel/presentation/widgets/vertex_pin.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/map/map_footer.dart';
import 'package:geo_metric/shared/widgets/navigation/floating_nav_bar.dart';
import 'package:latlong2/latlong.dart';

import '../../core/database/test_database.dart';
import '../../core/platform/location/fake_location_source.dart';
import '../../shared/widgets/widget_tester_helper.dart';
import '../home/fake_tiles.dart';

// Bidang contoh di Sleman, berurutan mengelilingi batas.
const sleman = [
  LatLng(-7.7, 110.35),
  LatLng(-7.7, 110.351088),
  LatLng(-7.700723, 110.351088),
  LatLng(-7.700723, 110.35),
];

// Tengah bidang contoh.
const middle = LatLng(-7.7003615, 110.350544);

void main() {
  setUpAll(() async {
    await FakeTiles.prepare();
    await loadAppFont();
  });

  late FakeLocationSource source;
  setUp(() => source = FakeLocationSource());

  Future<void> openShell(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    bool reduceMotion = false,
    EdgeInsets safe = EdgeInsets.zero,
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
              padding: safe,
              viewPadding: safe,
            ),
            child: page!,
          ),
          home: AppShell(
            createTiles: () => FakeTiles((_) => TileResult.loaded),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Membuka Gambar Manual dari halaman yang sedang tampil.
  Future<void> openDigitizer(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Buat Bidang'));
    await tester.tap(find.text('Buat Bidang'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Gambar Manual'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gambar Manual'));
    await tester.pumpAndSettle();
  }

  // Hanya peta di halaman paling atas yang terlihat.
  final map = find.byType(FlutterMap);
  MapController controllerOf(WidgetTester tester) =>
      tester.widget<FlutterMap>(map).mapController!;

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(
        tester.element(find.byType(AppShell, skipOffstage: false)),
      );
  PolygonDraft draftOf(WidgetTester tester) =>
      containerOf(tester).read(parcelDraftProvider);

  Future<void> openAtSleman(WidgetTester tester) async {
    await openDigitizer(tester);
    controllerOf(tester).move(middle, 17.5);
    await tester.pumpAndSettle();
  }

  // Letak sebuah koordinat di layar.
  Offset screenOf(WidgetTester tester, LatLng point) =>
      tester.getTopLeft(map) +
      controllerOf(tester).camera.latLngToScreenOffset(point);

  // Ketuk peta, lalu tunggu kepastian bukan ketuk dua kali.
  Future<void> tapMap(WidgetTester tester, LatLng point) async {
    await tester.tapAt(screenOf(tester, point));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  // Memasukkan koordinat yang persis, tanpa pembulatan piksel.
  Future<void> addExact(WidgetTester tester, List<LatLng> points) async {
    final drafts = containerOf(tester).read(parcelDraftProvider.notifier);
    for (final point in points) {
      drafts.add(
        GeographicCoordinate(
          latitude: point.latitude,
          longitude: point.longitude,
        ),
      );
    }
    await tester.pumpAndSettle();
  }

  Finder pin(int number) => find.widgetWithText(VertexPin, '$number');

  // Menekan tulisan yang mungkin perlu digulir dulu.
  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  bool isEnabled(WidgetTester tester, String label) =>
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, label))
          .onPressed !=
      null;

  Future<void> goBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  group('masuk', () {
    testWidgets('dari Beranda memakai bagian peta yang dilihat', (
      tester,
    ) async {
      await openShell(tester);
      controllerOf(tester).move(middle, 16);
      await tester.pumpAndSettle();
      await openDigitizer(tester);
      expect(find.byType(ParcelDigitizePage), findsOneWidget);
      expect(find.byType(FloatingNavBar), findsNothing);
      expect(controllerOf(tester).camera.center, middle);
      expect(controllerOf(tester).camera.zoom, 16);
      expect(find.text('Tambah titik 1'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(2));
      expect(find.text('Urungkan'), findsNothing);
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
      // Menggambar tidak membutuhkan lokasi.
      expect(source.calls, isEmpty);
    });

    testWidgets('dari Peta, lalu keluar tanpa mengubah Peta', (tester) async {
      await openShell(tester);
      await tester.tap(find.bySemanticsLabel('Peta'));
      await tester.pumpAndSettle();
      controllerOf(tester).move(middle, 17);
      await tester.pumpAndSettle();
      await openDigitizer(tester);
      expect(controllerOf(tester).camera.center, middle);
      // Draf kosong ditutup tanpa pertanyaan.
      await goBack(tester);
      expect(find.byType(ParcelDigitizePage), findsNothing);
      expect(find.byType(MapPage), findsOneWidget);
      expect(controllerOf(tester).camera.zoom, 17);
    });

    testWidgets('Dari Titik Foto tanpa foto meminta foto dulu', (tester) async {
      await openShell(tester);
      await tester.tap(find.text('Buat Bidang'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dari Titik Foto'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada titik foto'), findsOneWidget);
      expect(find.byType(ParcelDigitizePage), findsNothing);
      await goBack(tester);
      expect(find.text('Belum ada titik foto'), findsNothing);
      // Setelah batal, alurnya bisa dibuka lagi.
      await openDigitizer(tester);
      expect(find.byType(ParcelDigitizePage), findsOneWidget);
    });

    testWidgets('dua tekanan cepat hanya membuka satu sheet', (tester) async {
      await openShell(tester);
      await tester.tap(find.text('Buat Bidang'));
      await tester.tap(find.text('Buat Bidang'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Gambar Manual'), findsOneWidget);
    });

    testWidgets('posisi yang sudah diketahui ikut tampil', (tester) async {
      await openShell(tester);
      await tester.tap(find.bySemanticsLabel('Tampilkan posisi saya'));
      await tester.pumpAndSettle();
      final calls = source.calls.length;
      await openDigitizer(tester);
      expect(find.byType(UserLocationLayer), findsOneWidget);
      expect(source.calls, hasLength(calls));
    });
  });

  group('menggambar', () {
    testWidgets('setiap ketukan menambah titik bernomor', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      final controller = controllerOf(tester);
      final camera = controller.camera;
      for (final (index, point) in sleman.indexed) {
        await tapMap(tester, point);
        final position = draftOf(tester).vertices.last.position;
        // Satu piksel pada zoom ini sekitar 0,000008 derajat.
        expect(position.latitude, closeTo(point.latitude, 1e-5));
        expect(position.longitude, closeTo(point.longitude, 1e-5));
        expect(pin(index + 1), findsOneWidget);
        expect(
          find.byType(PolylineLayer),
          index == 1 ? findsOne : findsNothing,
        );
        expect(find.byType(PolygonLayer), index >= 2 ? findsOne : findsNothing);
      }
      // Peta yang sama tetap dipakai dan tidak bergerak.
      expect(controllerOf(tester), same(controller));
      expect(controller.camera.center, camera.center);
      expect(controller.camera.zoom, camera.zoom);
      expect(find.text('Selesai'), findsOneWidget);
    });

    testWidgets('geser dan ketuk dua kali tidak menambah titik', (
      tester,
    ) async {
      await openShell(tester);
      await openAtSleman(tester);
      await tester.drag(map, const Offset(60, 40));
      await tester.pumpAndSettle();
      final target = tester.getCenter(map) + const Offset(40, 40);
      await tester.tapAt(target);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(target);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(draftOf(tester).vertices, isEmpty);
    });

    testWidgets('cubit tidak menambah titik', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      final center = tester.getCenter(map);
      final first = await tester.startGesture(center - const Offset(30, 0));
      final second = await tester.startGesture(center + const Offset(30, 0));
      for (var step = 0; step < 5; step++) {
        await first.moveBy(const Offset(-10, 0));
        await second.moveBy(const Offset(10, 0));
        await tester.pump();
      }
      await first.up();
      await second.up();
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(controllerOf(tester).camera.zoom, greaterThan(17.5));
      expect(draftOf(tester).vertices, isEmpty);
    });

    testWidgets('tombol menambah titik di tengah peta satu kali', (
      tester,
    ) async {
      await openShell(tester);
      await openAtSleman(tester);
      await tester.tap(find.text('Tambah titik 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambah titik 2'));
      await tester.pumpAndSettle();
      final position = draftOf(tester).vertices.single.position;
      expect(position.latitude, closeTo(middle.latitude, 1e-9));
      expect(position.longitude, closeTo(middle.longitude, 1e-9));
    });

    testWidgets('tombol di atas peta tidak menambah titik', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await tester.tap(find.bySemanticsLabel('Ganti peta dasar'));
      await tester.pumpAndSettle();
      expect(find.text('Peta dasar'), findsOneWidget);
      await tester.tapAt(const Offset(195, 200));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(draftOf(tester).vertices, isEmpty);
    });

    testWidgets('ukuran bidang tampil dan bisa diurungkan', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      expect(find.text('9.598 m²'), findsOneWidget);
      expect(find.text('Luas · 0,96 ha'), findsOneWidget);
      expect(find.text('400 m'), findsOneWidget);
      expect(isEnabled(tester, 'Selesai'), isTrue);
      await tapText(tester, 'Urungkan');
      expect(find.text('4.799 m²'), findsOneWidget);
      await tapText(tester, 'Urungkan');
      expect(find.text('—'), findsNWidgets(2));
      expect(find.text('Tambah titik 3'), findsOneWidget);
    });

    testWidgets('bentuk bersilangan ditolak sampai diperbaiki', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, [sleman[0], sleman[2], sleman[1], sleman[3]]);
      expect(find.textContaining('bersilangan'), findsOneWidget);
      expect(isEnabled(tester, 'Selesai'), isFalse);
      expect(find.text('—'), findsNWidgets(2));
      expect(find.byType(PolygonLayer), findsNothing);
      final lines = tester
          .widget<PolylineLayer>(find.byType(PolylineLayer))
          .polylines;
      expect(lines.where((l) => l.color == AppColors.error), hasLength(2));
      // Titik masih bisa ditambah walaupun bentuknya salah.
      await tapMap(tester, const LatLng(-7.7012, 110.3495));
      expect(draftOf(tester).vertices, hasLength(5));
      await tapText(tester, 'Urungkan');
      await tapText(tester, 'Urungkan');
      expect(find.textContaining('bersilangan'), findsNothing);
      expect(isEnabled(tester, 'Selesai'), isTrue);
    });

    testWidgets('draf bertahan saat aplikasi ditinggalkan', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      for (final state in [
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
      expect(draftOf(tester).vertices, hasLength(4));
      expect(find.text('9.598 m²'), findsOneWidget);
    });

    testWidgets('posisi GPS baru tidak menghitung ulang bidang', (
      tester,
    ) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      final draft = draftOf(tester);
      await containerOf(tester).read(currentLocationProvider.notifier).locate();
      await tester.pumpAndSettle();
      expect(find.byType(UserLocationLayer), findsOneWidget);
      expect(draftOf(tester), same(draft));
    });
  });

  group('mengubah titik', () {
    testWidgets('seretan menggeser titik, bukan peta', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      final center = controllerOf(tester).camera.center;
      final size = tester.getSize(map);
      final gesture = await tester.startGesture(tester.getCenter(pin(2)));
      await gesture.moveBy(const Offset(20, -20));
      await gesture.moveBy(const Offset(20, -20));
      await tester.pump();
      expect(find.text('Geser titik 2'), findsOneWidget);
      expect(find.textContaining('Titik bergeser'), findsOneWidget);
      expect(find.text('Luas sementara'), findsOneWidget);
      // Tinggi peta tetap, supaya titik tidak melompat di bawah jari.
      expect(tester.getSize(map), size);
      expect(isEnabled(tester, 'Selesai'), isFalse);
      final target = screenOf(tester, sleman[1]) + const Offset(40, -40);
      expect((tester.getCenter(pin(2)) - target).distance, lessThan(0.5));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(controllerOf(tester).camera.center, center);
      expect(find.text('Gambar Manual'), findsOneWidget);
      expect(draftOf(tester).vertices, hasLength(4));
      expect(draftOf(tester).edit, isNull);
      expect(find.text('9.598 m²'), findsNothing);
      await tapText(tester, 'Urungkan');
      expect(find.text('9.598 m²'), findsOneWidget);
    });

    testWidgets('seretan melewati tepi peta tetap selesai', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      final gesture = await tester.startGesture(tester.getCenter(pin(2)));
      for (var step = 0; step < 10; step++) {
        await gesture.moveBy(const Offset(40, -40));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(draftOf(tester).edit, isNull);
      expect(pin(2), findsOneWidget);
    });

    testWidgets('koordinat diketik, dilihat, lalu diterapkan', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      await tester.tap(pin(3));
      await tester.pumpAndSettle();
      expect(find.text('Edit posisi'), findsOneWidget);
      expect(find.text('-7.700723'), findsOneWidget);
      expect(find.text('110.351088'), findsOneWidget);
      expect(tester.widget<VertexPin>(pin(3)).isSelected, isTrue);
      // Mengetuk peta tidak menambah titik di tahap ini.
      await tapMap(tester, middle);
      expect(draftOf(tester).vertices, hasLength(4));

      final latitude = find.widgetWithText(TextField, '-7.700723');
      await tester.enterText(latitude, '-7,7010');
      await tester.pumpAndSettle();
      expect(draftOf(tester).vertices[2].position.latitude, -7.701);
      expect(draftOf(tester).committed[2].position.latitude, -7.700723);
      // Pesan kesalahan tidak menggeser kolom yang sedang diketik.
      final field = tester.getRect(find.byType(TextField).first);
      await tester.enterText(find.byType(TextField).first, '-7.6995');
      await tester.pumpAndSettle();
      expect(find.textContaining('bersilangan'), findsOneWidget);
      expect(tester.getRect(find.byType(TextField).first), field);
      await tester.enterText(find.byType(TextField).first, '-7.7010');
      await tester.pumpAndSettle();
      await tapText(tester, 'Terapkan posisi');
      expect(draftOf(tester).committed[2].position.latitude, -7.701);
      expect(find.text('Gambar Manual'), findsOneWidget);
    });

    testWidgets('kolom enam desimal menjaga angka lengkap di baliknya', (
      tester,
    ) async {
      await openShell(tester);
      await openAtSleman(tester);
      final exact = [
        for (final point in sleman)
          LatLng(point.latitude + 1.234567e-7, point.longitude + 1.234567e-7),
      ];
      await addExact(tester, exact);
      await tester.tap(pin(3));
      await tester.pumpAndSettle();
      // Yang terlihat hanya enam desimal, dan hanya bujur yang diganti.
      expect(find.widgetWithText(TextField, '-7.700723'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '110.3512');
      await tester.pumpAndSettle();
      await tapText(tester, 'Terapkan posisi');
      final kept = draftOf(tester).committed[2].position;
      expect(kept.latitude, exact[2].latitude);
      expect(kept.longitude, 110.3512);
    });

    testWidgets('titik yang diterapkan di luar layar ditampilkan', (
      tester,
    ) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      final center = controllerOf(tester).camera.center;
      await tester.tap(pin(3));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '-7.8');
      await tester.pumpAndSettle();
      // Peta tidak melompat selama angka masih diketik.
      expect(controllerOf(tester).camera.center, center);
      await tapText(tester, 'Terapkan posisi');
      expect(controllerOf(tester).camera.center.latitude, closeTo(-7.8, 1e-9));
      expect(pin(3), findsOneWidget);
    });

    testWidgets('kembali dari Edit posisi membatalkan pratinjau', (
      tester,
    ) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      await tester.tap(pin(3));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, '-7.700723'),
        '-7.7015',
      );
      await tester.pumpAndSettle();
      await goBack(tester);
      expect(find.text('Gambar Manual'), findsOneWidget);
      expect(find.text('9.598 m²'), findsOneWidget);
    });

    testWidgets('isian yang salah tidak bisa diterapkan', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      await tester.tap(pin(1));
      await tester.pumpAndSettle();
      final latitude = find.widgetWithText(TextField, '-7.700000');
      for (final text in ['', '-', '95']) {
        await tester.enterText(
          latitude.hitTestable().evaluate().isEmpty
              ? find.byType(TextField).first
              : latitude,
          text,
        );
        await tester.pumpAndSettle();
        expect(find.text('Isi angka dari -90 sampai 90.'), findsOneWidget);
        expect(isEnabled(tester, 'Terapkan posisi'), isFalse);
      }
      expect(draftOf(tester).vertices.first.position.latitude, -7.7);
    });

    testWidgets('seretan di Edit posisi mengisi kolom', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      await tester.tap(pin(2));
      await tester.pumpAndSettle();
      await tester.drag(pin(2), const Offset(30, -30));
      await tester.pumpAndSettle();
      expect(find.text('Edit posisi'), findsOneWidget);
      final shown = draftOf(tester).edit!.position;
      expect(shown.latitude, greaterThan(-7.7));
      expect(find.text(shown.latitude.toStringAsFixed(6)), findsOneWidget);
      await tapText(tester, 'Terapkan posisi');
      expect(draftOf(tester).committed[1].position, shown);
    });

    testWidgets('titik dihapus, nomor berikutnya menyesuaikan', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      await tester.tap(pin(2));
      await tester.pumpAndSettle();
      await tapText(tester, 'Hapus titik');
      expect(pin(4), findsNothing);
      expect([for (final v in draftOf(tester).vertices) v.id], [1, 3, 4]);
      expect(find.text('Gambar Manual'), findsOneWidget);
      await tapText(tester, 'Urungkan');
      expect(pin(4), findsOneWidget);
      expect(find.text('9.598 m²'), findsOneWidget);
    });
  });

  group('selesai dan batal', () {
    testWidgets('batal meminta kepastian', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      await goBack(tester);
      expect(find.text('Buang gambar bidang?'), findsOneWidget);
      await tester.tap(find.text('Lanjut menggambar'));
      await tester.pumpAndSettle();
      expect(draftOf(tester).vertices, hasLength(4));
      await tester.tap(find.bySemanticsLabel('Kembali'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buang gambar'));
      await tester.pumpAndSettle();
      expect(find.byType(ParcelDigitizePage), findsNothing);
      expect(find.byType(FloatingNavBar), findsOneWidget);
      // Draf berikutnya mulai kosong.
      await openDigitizer(tester);
      expect(find.text('Tambah titik 1'), findsOneWidget);
    });

    testWidgets('tinjauan jujur bahwa draf belum tersimpan', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      await tapText(tester, 'Selesai');
      expect(find.text('Tinjau bidang'), findsOneWidget);
      expect(find.byType(ReviewPanel), findsOneWidget);
      expect(find.textContaining('belum tersimpan'), findsOneWidget);
      expect(find.text('9.598 m²'), findsOneWidget);
      expect(find.text('400 m'), findsOneWidget);
      expect(find.text('0,96 ha'), findsOneWidget);
      expect(find.text('TM-3 49.1'), findsOneWidget);
      expect(find.text('Tanpa akurasi GPS'), findsOneWidget);
      expect(find.byType(PolygonLayer), findsOneWidget);
      expect(find.textContaining('berhasil'), findsNothing);
      expect(find.text('Simpan bidang'), findsOneWidget);
      // Semua titik terlihat, tetapi tidak bisa diubah.
      final frame = tester.getRect(map);
      for (var number = 1; number <= 4; number++) {
        final center = tester.getCenter(pin(number));
        expect(frame.contains(center), isTrue);
        // Lingkaran nomor tidak tertutup tombol, kredit, atau skala.
        final circle = Rect.fromCircle(center: center, radius: 12);
        for (final cover in [
          find.bySemanticsLabel('Ganti peta dasar'),
          find.byType(MapFooter),
        ]) {
          expect(
            tester.getRect(cover).overlaps(circle),
            isFalse,
            reason:
                'nomor $number $circle, ${tester.getRect(cover)}, peta $frame',
          );
        }
      }
      await tester.tap(pin(1));
      await tester.pumpAndSettle();
      expect(find.text('Tinjau bidang'), findsOneWidget);
      await tapText(tester, 'Lanjut menggambar');
      expect(draftOf(tester).vertices, hasLength(4));
      expect(find.text('9.598 m²'), findsOneWidget);
      await tapMap(tester, const LatLng(-7.7003615, 110.3499));
      expect(draftOf(tester).vertices, hasLength(5));
    });

    testWidgets('tombol kembali dari tinjauan ke gambar', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      await tapText(tester, 'Selesai');
      await goBack(tester);
      expect(find.text('Gambar Manual'), findsOneWidget);
      await tapText(tester, 'Selesai');
      await tapText(tester, 'Buang gambar');
      expect(find.text('Buang gambar bidang?'), findsOneWidget);
    });

    testWidgets('bidang di batas zona diberi keterangan', (tester) async {
      await openShell(tester);
      await openDigitizer(tester);
      await addExact(tester, const [
        LatLng(-7.7, 110.9995),
        LatLng(-7.7, 111.001),
        LatLng(-7.701, 111.001),
      ]);
      await tapText(tester, 'Selesai');
      expect(find.text('TM-3 49.2'), findsOneWidget);
      expect(find.textContaining('melintasi batas zona'), findsOneWidget);
    });
  });

  group('ukuran layar', () {
    for (final (size, scale) in const [
      (Size(320, 568), 1.0),
      (Size(320, 568), 2.0),
      (Size(390, 844), 2.0),
      (Size(844, 390), 1.0),
      (Size(820, 1180), 1.0),
    ]) {
      testWidgets('semua tahap muat di $size dengan teks $scale kali', (
        tester,
      ) async {
        await openShell(tester, size: size, textScale: scale);
        await openAtSleman(tester);
        expect(tester.takeException(), isNull);
        await addExact(tester, [sleman[0], sleman[2], sleman[1], sleman[3]]);
        expect(tester.takeException(), isNull);
        containerOf(tester).read(parcelDraftProvider.notifier).openEditor(1);
        await tester.pumpAndSettle();
        expect(find.text('Edit posisi'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await goBack(tester);
        for (var i = 0; i < 4; i++) {
          containerOf(tester).read(parcelDraftProvider.notifier).undo();
        }
        await addExact(tester, sleman);
        await tapText(tester, 'Selesai');
        expect(find.text('Tinjau bidang'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('header dan tombol tidak masuk area aman', (tester) async {
      await openShell(tester, safe: const EdgeInsets.only(top: 62, bottom: 34));
      await openDigitizer(tester);
      expect(tester.getRect(find.text('Gambar Manual')).top, greaterThan(62));
      expect(
        tester.getRect(find.widgetWithText(AppButton, 'Tambah titik 1')).bottom,
        lessThanOrEqualTo(844 - 34),
      );
    });

    testWidgets('kolom tetap terlihat di atas keyboard', (tester) async {
      await openShell(tester);
      await openAtSleman(tester);
      await addExact(tester, sleman);
      await tester.tap(pin(1));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField).last);
      tester.view.viewInsets = FakeViewPadding(
        bottom: 320 * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(TextField).last).bottom,
        lessThanOrEqualTo(844 - 320),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('halaman langsung tampil saat gerakan dikurangi', (
      tester,
    ) async {
      await openShell(tester, reduceMotion: true);
      await tester.tap(find.text('Buat Bidang'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gambar Manual'));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(find.text('Tambah titik 1').hitTestable(), findsOneWidget);
      expect(controllerOf(tester).camera.center, MapConfig.initialCenter);
      await tester.pumpAndSettle();
    });
  });
}
