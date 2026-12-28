import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/core/theme/app_dimens.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';

import '../widget_tester_helper.dart';

// Membaca warna latar tombol.
Color? background(WidgetTester tester) => tester
    .widget<Material>(
      find.descendant(
        of: find.byType(AppButton),
        matching: find.byType(Material),
      ),
    )
    .color;

// Membaca gaya tulisan tombol yang benar-benar tampil.
TextStyle labelStyle(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(find.text(label)).text.style!;

// Tempat semua tes dijalankan.
void main() {
  // Warna latar, warna tulisan, dan tinggi setiap variant.
  const variants = {
    AppButtonVariant.primary: (AppColors.ink, AppColors.paper, 54.0),
    AppButtonVariant.secondary: (AppColors.surfaceMuted, AppColors.ink, 54.0),
    AppButtonVariant.danger: (AppColors.error, AppColors.paper, 54.0),
    AppButtonVariant.text: (Colors.transparent, AppColors.ink, 44.0),
  };

  // Buat satu tes untuk setiap variant.
  for (final MapEntry(key: variant, value: (latar, tulisan, tinggi))
      in variants.entries) {
    testWidgets('variant ${variant.name} memakai token yang benar', (
      tester,
    ) async {
      await tester.show(
        AppButton(label: 'Simpan', variant: variant, onPressed: () {}),
      );
      // Periksa warna latar.
      expect(background(tester), latar);
      // Periksa warna dan huruf.
      expect(labelStyle(tester, 'Simpan').color, tulisan);
      expect(labelStyle(tester, 'Simpan').fontFamily, 'Poppins');
      expect(labelStyle(tester, 'Simpan').fontSize, 14);
      // Periksa tinggi bagian yang terlihat dan lebar penuh.
      final button = tester.getSize(
        find.descendant(
          of: find.byType(AppButton),
          matching: find.byType(Material),
        ),
      );
      expect(button, Size(800, tinggi));
    });
  }

  // Tes aksi dan ikon.
  testWidgets('menjalankan aksi dan menampilkan ikon', (tester) async {
    var count = 0;
    await tester.show(
      AppButton(
        label: 'Ekspor',
        icon: AppIcons.documentTextLinear,
        onPressed: () => count++,
      ),
    );
    // Ikon memakai ukuran tombol utama.
    expect(
      tester.getSize(find.byType(AppIcon)),
      const Size.square(AppSizes.iconMedium),
    );
    // Tekan sekali, aksi berjalan sekali.
    await tester.tap(find.byType(AppButton));
    expect(count, 1);
    await tester.pumpAndSettle();
  });

  // Tes tombol nonaktif.
  testWidgets('tombol nonaktif tidak bergerak dan berwarna abu', (
    tester,
  ) async {
    await tester.show(const AppButton(label: 'Selesai', onPressed: null));
    expect(background(tester), AppColors.disabled);
    expect(labelStyle(tester, 'Selesai').color, AppColors.muted);
    // Tekan dan pastikan ukurannya tetap.
    await tester.press(find.byType(AppButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.scaleOf(AppButton), 1);
  });

  // Tes tombol loading.
  testWidgets('tombol loading menahan aksi dan mempertahankan warna', (
    tester,
  ) async {
    var count = 0;
    await tester.show(
      AppButton(
        label: 'Menyimpan',
        icon: AppIcons.documentTextLinear,
        isLoading: true,
        onPressed: () => count++,
      ),
    );
    // Lingkaran loading menggantikan ikon, tulisan tetap ada.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(AppIcon), findsNothing);
    expect(find.text('Menyimpan'), findsOneWidget);
    expect(background(tester), AppColors.ink);
    // Tekan dan pastikan aksi tidak berjalan.
    await tester.tap(find.byType(AppButton));
    await tester.pump();
    expect(count, 0);
  });

  // Tes loading saat gerakan dikurangi di kedua sistem.
  testWidgets('loading diam saat gerakan dikurangi', (tester) async {
    var count = 0;
    final semantics = tester.ensureSemantics();
    final button = AppButton(
      label: 'Menyimpan',
      isLoading: true,
      onPressed: () => count++,
    );
    // Membaca nilai lingkaran. Null berarti terus berputar.
    double? value() => tester
        .widget<CircularProgressIndicator>(
          find.byType(CircularProgressIndicator),
        )
        .value;
    // Catat bacaan dan ukuran tombol dengan gerakan normal.
    await tester.show(button);
    expect(value(), isNull);
    expect(tester.hasRunningAnimations, isTrue);
    final size = tester.getSize(find.byType(AppButton));
    final label = tester.getSemantics(find.text('Menyimpan')).label;
    expect(label, contains('Memuat'));
    // Tiru pengaturan Android, lalu iOS.
    for (final isIos in [false, true]) {
      if (isIos) tester.enableIosReduceMotion();
      await tester.show(SizedBox(key: UniqueKey()));
      await tester.show(button, reduceMotion: !isIos);
      expect(value(), 0.75);
      expect(tester.hasRunningAnimations, isFalse);
      // Ukuran dan bacaannya tetap, tanpa angka persen.
      expect(tester.getSize(find.byType(AppButton)), size);
      final node = tester.getSemantics(find.text('Menyimpan'));
      expect((node.label, node.value), (label, ''));
      // Tombol tetap menahan aksi.
      await tester.tap(find.byType(AppButton));
      await tester.pump();
      expect(count, 0);
    }
    semantics.dispose();
  });

  // Tes animasi tekan.
  testWidgets('mengecil lalu memantul', (tester) async {
    await tester.show(AppButton(label: 'Simpan', onPressed: () {}));
    await tester.expectPressBounce(AppButton, 0.96);
  });

  // Tes ketukan cepat.
  testWidgets('ketukan cepat tetap terlihat mengecil', (tester) async {
    await tester.show(AppButton(label: 'Simpan', onPressed: () {}));
    await tester.tap(find.byType(AppButton));
    // Catat ukuran terkecil setelah jari diangkat.
    var smallest = 1.0;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final scale = tester.scaleOf(AppButton);
      if (scale < smallest) smallest = scale;
    }
    expect(smallest, closeTo(0.96, 0.005));
    await tester.pumpAndSettle();
    expect(tester.scaleOf(AppButton), 1);
  });

  // Tes pengaturan kurangi gerakan di Android.
  testWidgets('tidak bergerak saat animasi dimatikan', (tester) async {
    var count = 0;
    await tester.show(
      AppButton(label: 'Simpan', onPressed: () => count++),
      reduceMotion: true,
    );
    final gesture = await tester.press(find.byType(AppButton));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.scaleOf(AppButton), 1);
    // Aksi tetap berjalan.
    await gesture.up();
    expect(count, 1);
    await tester.pumpAndSettle();
  });

  // Tes pengaturan kurangi gerakan di iOS.
  testWidgets('tidak bergerak saat Reduce Motion iOS aktif', (tester) async {
    tester.enableIosReduceMotion();
    await tester.show(AppButton(label: 'Simpan', onPressed: () {}));
    final gesture = await tester.press(find.byType(AppButton));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.scaleOf(AppButton), 1);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  // Tes tombol dibuang saat animasinya masih berjalan.
  testWidgets('aman dibuang di tengah animasi', (tester) async {
    await tester.show(AppButton(label: 'Simpan', onPressed: () {}));
    await tester.press(find.byType(AppButton));
    await tester.pump(const Duration(milliseconds: 30));
    await tester.show(const SizedBox());
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
  });

  // Tes pembaca layar.
  testWidgets('dibacakan sebagai tombol beserta statusnya', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.show(AppButton(label: 'Simpan', onPressed: () {}));
    expect(
      tester.getSemantics(find.text('Simpan')),
      isSemantics(
        label: 'Simpan',
        isButton: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    await tester.show(const AppButton(label: 'Simpan', onPressed: null));
    expect(
      tester.getSemantics(find.text('Simpan')),
      isSemantics(isButton: true, isEnabled: false, hasTapAction: false),
    );
    semantics.dispose();
  });

  // Tes huruf besar di HP.
  testWidgets('tulisan panjang tidak meluber saat huruf diperbesar', (
    tester,
  ) async {
    await tester.show(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: SizedBox(
          width: 173,
          child: AppButton(label: 'Ambil Foto Geotag', onPressed: () {}),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(AppButton)).height, greaterThan(54));
  });
}
