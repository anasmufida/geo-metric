import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_theme.dart';
import 'package:geo_metric/core/theme/app_typography.dart';
import 'package:geo_metric/shared/widgets/navigation/floating_nav_bar.dart';

// Memuat Poppins asli, supaya lebar tulisan di tes sama dengan di HP.
Future<void> loadAppFont() async {
  final loader = FontLoader(AppTypography.fontFamily);
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    final bytes = File(
      'assets/fonts/poppins/Poppins-$weight.ttf',
    ).readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

// Alat bantu untuk tes widget global.
extension WidgetTesterHelper on WidgetTester {
  // Menampilkan satu widget di tengah layar dengan tema aplikasi.
  Future<void> show(Widget child, {bool reduceMotion = false}) {
    return pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        // Tiru pengaturan kurangi gerakan dari HP.
        builder: (context, page) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: page!,
        ),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  // Menampilkan tombol yang membuka sheet, lalu menekannya.
  Future<void> openSheet(
    void Function(BuildContext context) open, {
    bool reduceMotion = false,
  }) async {
    await show(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => open(context),
          child: const Text('Buka'),
        ),
      ),
      reduceMotion: reduceMotion,
    );
    await tap(find.text('Buka'));
    await pumpAndSettle();
  }

  // Membuka sheet dari Navigator milik tab, di atas navigasi bawah.
  Future<void> openSheetInTab(
    void Function(BuildContext context) open, {
    required ValueChanged<int> onTabChanged,
  }) async {
    await pumpWidget(
      MaterialApp(
        // Mulai dari aplikasi baru, bukan sisa percobaan sebelumnya.
        key: UniqueKey(),
        theme: AppTheme.light,
        home: Scaffold(
          extendBody: true,
          bottomNavigationBar: FloatingNavBar(
            items: const [
              FloatingNavItem(icon: AppIcons.home2Linear, label: 'Beranda'),
              FloatingNavItem(icon: AppIcons.mapLinear, label: 'Peta'),
            ],
            selectedIndex: 0,
            onChanged: onTabChanged,
          ),
          // Setiap tab punya tumpukan halaman sendiri.
          body: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => open(context),
                  child: const Text('Buka'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tap(find.text('Buka'));
    await pumpAndSettle();
  }

  // Mengubah ukuran layar selama satu tes.
  void setScreen(Size size) {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
  }

  // Meniru pengaturan Reduce Motion di iOS selama satu tes.
  void enableIosReduceMotion() {
    platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  // Membaca ukuran animasi sebuah widget, 1 berarti ukuran asli.
  double scaleOf(Type type) {
    return widget<ScaleTransition>(
      find.descendant(
        of: find.byType(type),
        matching: find.byType(ScaleTransition),
      ),
    ).scale.value;
  }

  // Menekan widget, menahan, melepas, lalu memeriksa gerakannya.
  Future<void> expectPressBounce(Type type, double smallest) async {
    // Tekan dan tahan.
    final gesture = await press(find.byType(type));
    // Tunggu gerakan mengecil selesai.
    await pump();
    await pump(const Duration(milliseconds: 150));
    // Pastikan ukurannya menjadi yang terkecil.
    expect(scaleOf(type), closeTo(smallest, 0.001));
    // Lepaskan.
    await gesture.up();
    // Catat ukuran terbesar selama kembali.
    var largest = 0.0;
    for (var i = 0; i < 60; i++) {
      await pump(const Duration(milliseconds: 16));
      if (scaleOf(type) > largest) largest = scaleOf(type);
    }
    // Pastikan sempat melewati ukuran asli, itulah pantulannya.
    expect(largest, greaterThan(1));
    // Pastikan pantulannya ringan.
    expect(largest, lessThan(1.03));
    // Pastikan akhirnya kembali ke ukuran asli.
    await pumpAndSettle();
    expect(scaleOf(type), 1);
  }
}
