import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/app/app.dart';
import 'package:geo_metric/app/startup.dart';
import 'package:geo_metric/core/providers/database_provider.dart';
import 'package:geo_metric/features/home/presentation/pages/home_page.dart';
import 'package:geo_metric/features/splash/splash_gate.dart';
import 'package:geo_metric/features/splash/splash_logo.dart';
import 'package:geo_metric/features/splash/splash_view.dart';

import 'core/database/test_database.dart';
import 'features/home/fake_tiles.dart';

// Lingkungan tes yang menganggap frame pertama langsung tampil di layar.
class SplashTestBinding extends AutomatedTestWidgetsFlutterBinding {
  // Tes tidak punya layar sungguhan, jadi tidak ada yang perlu ditunggu.
  @override
  Future<void> get waitUntilFirstFrameRasterized => Future.value();
}

// Membuat splash dengan pekerjaan khusus untuk tes.
Widget gate(List<StartupStep> steps) => MaterialApp(
  // Halaman tujuan cukup berupa satu teks.
  home: SplashGate(steps: steps, builder: (_) => const Text('Halaman')),
);

// Membuka widget setelah logo dimuat, karena tes tidak menunggu berkas asli.
Future<void> open(WidgetTester tester, Widget widget) async {
  // Tampilkan logo saja untuk mendapatkan konteks layar.
  await tester.pumpWidget(const SplashLogo());
  // Ambil konteks dari logo tadi.
  final context = tester.element(find.byType(SplashLogo));
  // Muat berkas logo dengan waktu sungguhan.
  await tester.runAsync(() => precacheImage(SplashLogo.image, context));
  // Tampilkan widget yang diuji.
  await tester.pumpWidget(widget);
  // Beri kesempatan splash memulai pekerjaannya.
  await tester.pump();
}

// Tempat semua tes dijalankan.
void main() {
  // Pakai lingkungan tes di atas.
  SplashTestBinding();
  // Siapkan gambar tile tiruan.
  setUpAll(FakeTiles.prepare);

  // Tes alur normal dari splash ke Beranda.
  testWidgets('splash tampil lalu hilang dan Beranda terlihat', (tester) async {
    // Buka aplikasi.
    await open(
      tester,
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(openMemoryDatabase()),
        ],
        child: const GeoMetricApp(createTiles: FakeTiles.loaded),
      ),
    );
    // Pastikan splash tampil.
    expect(find.byType(SplashView), findsOneWidget);

    // Tunggu semua animasi selesai.
    await tester.pumpAndSettle();
    // Pastikan splash sudah hilang.
    expect(find.byType(SplashView), findsNothing);
    // Pastikan Beranda terlihat.
    expect(find.byType(HomePage), findsOneWidget);
  });

  // Tes halaman tidak muncul sebelum data siap.
  testWidgets('halaman menunggu data selesai', (tester) async {
    // Penahan proses data.
    final data = Completer<void>();
    // Buka splash yang menunggu penahan tadi.
    await open(tester, gate([() => data.future]));
    // Majukan waktu 5 detik.
    await tester.pump(const Duration(seconds: 5));
    // Pastikan halaman belum muncul.
    expect(find.text('Halaman'), findsNothing);

    // Lepas penahan, artinya data sudah siap.
    data.complete();
    // Tunggu semua animasi selesai.
    await tester.pumpAndSettle();
    // Pastikan halaman muncul.
    expect(find.text('Halaman'), findsOneWidget);
    // Pastikan splash sudah hilang.
    expect(find.byType(SplashView), findsNothing);
  });

  // Tes tombol coba lagi saat pemuatan gagal.
  testWidgets('gagal memuat menampilkan coba lagi dan bisa pulih', (
    tester,
  ) async {
    // Penghitung jumlah percobaan.
    var attempts = 0;
    // Buka splash dengan pekerjaan yang gagal sekali.
    await open(
      tester,
      gate([
        () async {
          // Percobaan pertama sengaja dibuat gagal.
          if (++attempts == 1) throw StateError('gagal');
        },
      ]),
    );
    // Tunggu semua animasi selesai.
    await tester.pumpAndSettle();
    // Pastikan error tercatat.
    expect(tester.takeException(), isStateError);
    // Pastikan halaman belum muncul.
    expect(find.text('Halaman'), findsNothing);

    // Tekan tombol coba lagi.
    await tester.tap(find.text('Coba lagi'));
    // Tunggu semua animasi selesai.
    await tester.pumpAndSettle();
    // Pastikan pekerjaan dijalankan dua kali.
    expect(attempts, 2);
    // Pastikan halaman muncul.
    expect(find.text('Halaman'), findsOneWidget);
    // Pastikan splash sudah hilang.
    expect(find.byType(SplashView), findsNothing);
  });

  // Ulangi tes posisi di layar biasa, layar kecil, dan layar mendatar.
  for (final size in const [Size(390, 844), Size(320, 480), Size(844, 390)]) {
    // Tes posisi logo dan bar.
    testWidgets('posisi sesuai desain di $size', (tester) async {
      // Atur ukuran layar tes.
      tester.view.physicalSize = size;
      // Samakan 1 piksel dengan 1 satuan ukuran Flutter.
      tester.view.devicePixelRatio = 1;
      // Kembalikan ukuran layar setelah tes.
      addTearDown(tester.view.reset);
      // Penahan agar splash tetap tampil.
      final data = Completer<void>();
      // Buka splash.
      await open(tester, gate([() => data.future]));

      // Hitung titik tengah layar.
      final center = size.center(Offset.zero);
      // Ambil posisi bar.
      final bar = tester.getRect(find.byType(LinearProgressIndicator));
      // Pastikan logo tepat di tengah.
      expect(tester.getCenter(find.byType(SplashLogo)), center);
      // Pastikan bar berjarak 89 dari titik tengah.
      expect(bar.top, center.dy + 89);
      // Pastikan ukuran bar benar.
      expect(bar.size, const Size(96, 3));
      // Pastikan nama aplikasi tidak menabrak bar.
      expect(
        tester.getRect(find.text('GeoMetric')).top,
        greaterThan(bar.bottom),
      );
      // Pastikan tidak ada error tampilan.
      expect(tester.takeException(), isNull);
      // Lepas penahan.
      data.complete();
      // Tunggu semua animasi selesai.
      await tester.pumpAndSettle();
    });
  }

  // Tes pengaturan iOS yang berubah saat aplikasi terbuka.
  testWidgets('Reduce Motion iOS langsung diikuti halaman', (tester) async {
    await open(
      tester,
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(openMemoryDatabase()),
        ],
        child: const GeoMetricApp(createTiles: FakeTiles.loaded),
      ),
    );
    await tester.pumpAndSettle();
    // Membaca pengaturan dari halaman yang sedang tampil.
    bool isReduced() =>
        MediaQuery.disableAnimationsOf(tester.element(find.byType(HomePage)));
    expect(isReduced(), isFalse);
    // Nyalakan, lalu matikan lagi.
    for (final value in [true, false]) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(reduceMotion: value);
      await tester.pump();
      expect(isReduced(), value);
    }
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
  });
}
