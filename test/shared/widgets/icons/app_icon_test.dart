import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/core/theme/app_dimens.dart';
import 'package:geo_metric/core/theme/app_theme.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';

// Menampilkan satu widget dengan tema aplikasi.
Future<void> show(WidgetTester tester, Widget child) {
  // Bungkus dengan RepaintBoundary agar gambarnya bisa diambil.
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Center(child: RepaintBoundary(child: child)),
    ),
  );
}

// Mengambil warna setiap piksel ikon yang sedang tampil.
Future<List<Color>> pixels(WidgetTester tester) async {
  // Jalankan dengan waktu sungguhan karena berkas dibaca dari aset.
  final data = await tester.runAsync(() async {
    // Ambil SVG yang sedang dipakai.
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    // Tunggu berkasnya selesai dibaca.
    await picture.bytesLoader.loadBytes(tester.element(find.byType(AppIcon)));
    // Beri waktu hasilnya diteruskan ke widget.
    await Future<void>.delayed(const Duration(milliseconds: 20));
    // Gambar ulang layar.
    await tester.pump();
    // Cari lapisan gambar milik ikon.
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find
          .ancestor(
            of: find.byType(AppIcon),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );
    // Ubah lapisan itu menjadi gambar.
    final image = await boundary.toImage();
    // Ambil data warnanya tanpa mengubah tingkat transparan.
    return image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
  });
  // Baca data sebagai deretan angka.
  final bytes = data!.buffer.asUint8List();
  // Setiap piksel terdiri dari merah, hijau, biru, dan kepekatan.
  return [
    for (var i = 0; i < bytes.length; i += 4)
      Color.fromARGB(bytes[i + 3], bytes[i], bytes[i + 1], bytes[i + 2]),
  ];
}

// Tempat semua tes dijalankan.
void main() {
  // Buat satu tes untuk setiap ikon.
  for (final icon in AppIcons.all) {
    // Tes ikon benar-benar tergambar.
    testWidgets('$icon tergambar', (tester) async {
      // Tampilkan ikon.
      await show(tester, AppIcon(icon: icon));
      // Ambil warna pikselnya.
      final result = await pixels(tester);
      // Pastikan ada bagian yang terisi.
      expect(result.where((color) => color.a > 0.4), isNotEmpty);
      // Pastikan tidak ada error.
      expect(tester.takeException(), isNull);
    });
  }

  // Tes ukuran dan warna bawaan.
  testWidgets('ukuran dan warna mengikuti tema', (tester) async {
    // Tampilkan ikon tanpa ukuran dan warna.
    await show(tester, const AppIcon(icon: AppIcons.home2Linear));
    // Pastikan ukurannya dari tema.
    expect(
      tester.getSize(find.byType(AppIcon)),
      const Size.square(AppSizes.iconLarge),
    );
    // Pastikan warnanya dari tema.
    expect(await pixels(tester), contains(AppColors.ink));
  });

  // Tes ukuran dan warna yang dikirim sendiri.
  testWidgets('ikon duotone tetap punya dua tingkat kepekatan', (tester) async {
    // Tampilkan ikon duotone berwarna oranye.
    await show(
      tester,
      const AppIcon(
        icon: AppIcons.cameraBoldDuotone,
        size: AppSizes.iconFeature,
        color: AppColors.accent,
      ),
    );
    // Pastikan ukurannya sesuai kiriman.
    expect(
      tester.getSize(find.byType(AppIcon)),
      const Size.square(AppSizes.iconFeature),
    );
    // Ambil warna pikselnya.
    final result = await pixels(tester);
    // Pastikan ada bagian oranye penuh.
    expect(result, contains(AppColors.accent));
    // Hitung piksel yang setengah transparan.
    final soft = result.where((color) => (color.a - 0.5).abs() < 0.02);
    // Badan kamera luas, jadi jumlahnya harus banyak.
    expect(soft.length, greaterThan(100));
  });

  // Tes pembaca layar.
  testWidgets('hanya ikon berlabel yang dibacakan', (tester) async {
    // Nyalakan pembacaan layar.
    final semantics = tester.ensureSemantics();
    // Tampilkan ikon dengan label.
    await show(
      tester,
      const AppIcon(
        icon: AppIcons.altArrowLeftLinear,
        semanticLabel: 'Kembali',
      ),
    );
    // Pastikan labelnya terbaca.
    expect(find.bySemanticsLabel('Kembali'), findsOneWidget);
    // Tampilkan ikon tanpa label.
    await show(tester, const AppIcon(icon: AppIcons.altArrowLeftLinear));
    // Pastikan ikon ditandai sebagai hiasan.
    expect(
      tester.widget<SvgPicture>(find.byType(SvgPicture)).excludeFromSemantics,
      isTrue,
    );
    // Matikan pembacaan layar.
    semantics.dispose();
  });
}
