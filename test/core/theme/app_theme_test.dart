import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/app/app.dart';
import 'package:geo_metric/core/providers/database_provider.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/core/theme/app_dimens.dart';
import 'package:geo_metric/core/theme/app_theme.dart';

import '../database/test_database.dart';
import '../../features/home/fake_tiles.dart';

// Menampilkan satu widget dengan tema aplikasi.
Future<void> show(WidgetTester tester, Widget child) {
  // Letakkan widget di tengah halaman kosong.
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

// Menghitung perbandingan terang antara dua warna.
double contrast(Color a, Color b) {
  // Hitung tingkat terang kedua warna.
  final values = [a.computeLuminance(), b.computeLuminance()]..sort();
  // Bagi warna terang dengan warna gelap sesuai rumus WCAG.
  return (values.last + 0.05) / (values.first + 0.05);
}

// Mengambil warna latar tombol yang sedang tampil.
Color? buttonColor(WidgetTester tester) {
  // Cari lapisan yang menggambar tombol.
  final material = find.descendant(
    of: find.byType(FilledButton),
    matching: find.byType(Material),
  );
  // Baca warnanya.
  return tester.widget<Material>(material).color;
}

// Mengambil gambar garis tepi kolom input yang sedang tampil.
InputBorder? inputBorder(WidgetTester tester) {
  // Baca hiasan yang sudah digabung dengan tema.
  final decorator = tester.widget<InputDecorator>(find.byType(InputDecorator));
  // Pilih garis sesuai keadaan kolom.
  return decorator.decoration.errorText != null
      ? decorator.decoration.errorBorder
      : decorator.isFocused
      ? decorator.decoration.focusedBorder
      : decorator.decoration.enabledBorder;
}

// Tempat semua tes dijalankan.
void main() {
  // Tes tema benar-benar dipakai aplikasi.
  testWidgets('aplikasi memakai AppTheme', (tester) async {
    // Buka aplikasi.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(openMemoryDatabase()),
        ],
        child: const GeoMetricApp(createTiles: FakeTiles.loaded),
      ),
    );
    // Ambil kerangka aplikasi.
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    // Pastikan temanya sama.
    expect(app.theme, same(AppTheme.light));
  });

  // Tes tinggi baris teks.
  testWidgets('tinggi baris teks sesuai rancangan', (tester) async {
    // Ambil daftar gaya teks.
    final text = AppTheme.light.textTheme;
    // Pasangkan setiap gaya dengan tinggi baris yang diharapkan.
    final lines = {
      text.displayLarge: 42,
      text.headlineLarge: 36,
      text.headlineMedium: 29,
      text.titleLarge: 23,
      text.titleMedium: 21,
      text.titleSmall: 18,
      text.bodyLarge: 18,
      text.bodyMedium: 21,
      text.bodySmall: 16,
      text.labelLarge: 18,
      text.labelMedium: 16,
      text.labelSmall: 14,
    };
    // Periksa satu per satu.
    for (final MapEntry(key: style, value: height) in lines.entries) {
      // Tampilkan satu baris teks.
      await show(tester, Text('Bidang', style: style));
      // Pastikan tingginya tepat.
      expect(
        tester.getSize(find.text('Bidang')).height,
        moreOrLessEquals(height.toDouble(), epsilon: 0.01),
      );
      // Pastikan memakai font aplikasi.
      expect(style?.fontFamily, 'Poppins');
    }
  });

  // Tes warna teks cukup jelas dibaca.
  test('warna teks memenuhi kontras 4,5', () {
    // Pasangan warna teks dan latarnya.
    const pairs = [
      (AppColors.ink, AppColors.paper),
      (AppColors.muted, AppColors.paper),
      (AppColors.muted, AppColors.surfaceMuted),
      (AppColors.success, AppColors.paper),
      (AppColors.warning, AppColors.paper),
      (AppColors.error, AppColors.paper),
      (AppColors.ink, AppColors.accent),
    ];
    // Periksa satu per satu.
    for (final (text, background) in pairs) {
      // Pastikan nilainya minimal 4,5.
      expect(contrast(text, background), greaterThanOrEqualTo(4.5));
    }
  });

  // Tes tombol utama.
  testWidgets('tombol utama tinggi 54 dan berwarna gelap', (tester) async {
    // Tampilkan tombol yang bisa ditekan.
    await show(
      tester,
      FilledButton(onPressed: () {}, child: const Text('Simpan')),
    );
    // Pastikan tingginya benar.
    expect(tester.getSize(find.byType(FilledButton)).height, AppSizes.button);
    // Pastikan warnanya benar.
    expect(buttonColor(tester), AppColors.ink);
  });

  // Tes tombol yang tidak bisa ditekan.
  testWidgets('tombol nonaktif berwarna abu-abu', (tester) async {
    // Tampilkan tombol tanpa aksi.
    await show(
      tester,
      const FilledButton(onPressed: null, child: Text('Simpan')),
    );
    // Pastikan warnanya benar.
    expect(buttonColor(tester), AppColors.disabled);
  });

  // Tes kolom input dalam tiga keadaan.
  testWidgets('input tinggi 48 dan garisnya mengikuti keadaan', (tester) async {
    // Tampilkan kolom biasa.
    await show(tester, const TextField());
    // Pastikan tingginya benar.
    expect(tester.getSize(find.byType(TextField)).height, AppSizes.field);
    // Pastikan tidak ada garis tepi.
    expect(inputBorder(tester)?.borderSide, BorderSide.none);

    // Tekan kolom agar siap diisi.
    await tester.tap(find.byType(TextField));
    // Tunggu perubahan tampilan.
    await tester.pumpAndSettle();
    // Pastikan garisnya gelap.
    expect(inputBorder(tester)?.borderSide.color, AppColors.ink);

    // Tampilkan kolom dengan pesan kesalahan.
    await show(
      tester,
      const TextField(decoration: InputDecoration(errorText: 'Wajib diisi')),
    );
    // Tunggu perubahan tampilan.
    await tester.pumpAndSettle();
    // Pastikan garisnya merah.
    expect(inputBorder(tester)?.borderSide.color, AppColors.error);
    // Pastikan pesan terlihat.
    expect(find.text('Wajib diisi'), findsOneWidget);
  });
}
