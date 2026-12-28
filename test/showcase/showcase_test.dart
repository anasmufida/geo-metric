import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/feedback/loading_state.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';
import 'package:geo_metric/shared/widgets/navigation/app_tab_bar.dart';
import 'package:geo_metric/shared/widgets/navigation/floating_nav_bar.dart';
import 'package:geo_metric/shared/widgets/sheets/app_bottom_sheet.dart';

import '../../showcase/showcase_app.dart';
import '../shared/widgets/widget_tester_helper.dart';

// Ukuran layar yang diperiksa.
const _screens = {
  'kecil': Size(320, 568),
  'standar': Size(390, 844),
  'besar': Size(430, 932),
  'mendatar': Size(844, 390),
  'tablet': Size(834, 1194),
};

// Alat bantu khusus showcase.
extension on WidgetTester {
  // Menunggu gerakan selesai, walau ada loading yang terus berputar.
  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await pump(const Duration(milliseconds: 100));
    }
  }

  // Membuka showcase dengan ukuran layar dan huruf tertentu.
  Future<void> openShowcase(Size size, {double scale = 1}) async {
    setScreen(size);
    // Tiru ruang status bar dan garis bawah HP.
    view.padding = const FakeViewPadding(top: 47, bottom: 34);
    view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
    platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
    await pumpWidget(ShowcaseApp(key: UniqueKey()));
    await settle();
  }

  // Menggulir sampai tulisan terlihat, lalu menekannya.
  Future<void> open(String label) async {
    final target = find.text(label);
    await ensureVisible(target);
    await settle();
    await tap(target);
    await settle();
  }

  // Mengambil tulisan yang terpotong di layar.
  List<String> cutTexts() => [
    for (final text in renderObjectList<RenderParagraph>(find.byType(RichText)))
      if (text.didExceedMaxLines) text.text.toPlainText(),
  ];
}

// Tempat semua tes dijalankan.
void main() {
  // Pakai huruf asli agar lebar tulisan sama dengan di HP.
  setUpAll(loadAppFont);

  // Tes semua halaman di semua ukuran layar dan huruf.
  for (final MapEntry(key: name, value: size) in _screens.entries) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('layar $name dengan huruf ${scale}x tetap utuh', (
        tester,
      ) async {
        await tester.openShowcase(size, scale: scale);
        for (final (title, _, _) in showcasePages) {
          await tester.open(title);
          // Isi yang meluap dilaporkan Flutter sebagai kesalahan.
          expect(tester.takeException(), isNull, reason: title);
          // Hanya tulisan tab yang boleh dipotong.
          final tabs = {
            for (final bar in tester.widgetList<AppTabBar>(
              find.byType(AppTabBar),
            ))
              ...bar.tabs,
          };
          expect(tester.cutTexts().toSet().difference(tabs), isEmpty);
          // Kembali ke daftar.
          await tester.tap(find.bySemanticsLabel('Kembali').first);
          await tester.settle();
        }
      });
    }
  }

  // Tes ukuran sentuh, nama tombol, dan kontras di semua halaman.
  testWidgets('semua halaman memenuhi pedoman aksesibilitas', (tester) async {
    final semantics = tester.ensureSemantics();
    // Layar tinggi supaya seluruh isi halaman ikut diperiksa.
    await tester.openShowcase(const Size(390, 3600));
    for (final (title, _, _) in showcasePages) {
      await tester.open(title);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await tester.tap(find.bySemanticsLabel('Kembali').first);
      await tester.settle();
    }
    semantics.dispose();
  });

  // Tes kelengkapan ikon.
  testWidgets('semua ikon ditampilkan', (tester) async {
    await tester.openShowcase(const Size(390, 844));
    await tester.open('Ikon');
    final shown = {
      for (final icon in tester.widgetList<AppIcon>(find.byType(AppIcon)))
        icon.icon,
    };
    expect(shown, containsAll(AppIcons.all));
  });

  // Tes aksi ganda.
  testWidgets('tombol yang memuat hanya menjalankan satu aksi', (tester) async {
    await tester.openShowcase(const Size(390, 844));
    await tester.open('Tombol');
    final button = find.widgetWithText(AppButton, 'Simpan');
    await tester.ensureVisible(button);
    await tester.settle();
    // Tekan tiga kali berturut-turut.
    final center = tester.getCenter(button);
    for (var i = 0; i < 3; i++) {
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Aksi berjalan: 1'), findsOneWidget);
    // Tunggu loading selesai agar pewaktunya habis.
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Simpan'), findsOneWidget);
  });

  // Tes pengaturan percobaan.
  testWidgets('pilihan huruf dan gerakan berlaku di halaman lain', (
    tester,
  ) async {
    await tester.openShowcase(const Size(390, 844));
    await tester.tap(find.text('2x'));
    await tester.tap(find.text('Kurangi gerakan'));
    await tester.settle();
    await tester.open('Status');
    await tester.open('Memuat');
    final media = MediaQuery.of(tester.element(find.byType(LoadingState)));
    expect(media.textScaler.scale(10), 20);
    expect(media.disableAnimations, isTrue);
    // Lingkaran loading diam.
    await tester.pumpAndSettle();
  });

  // Tes sheet dengan keyboard dan isi panjang di layar terkecil.
  for (final scale in [1.0, 2.0]) {
    testWidgets('tombol sheet terjangkau dengan huruf ${scale}x', (
      tester,
    ) async {
      await tester.openShowcase(const Size(320, 568), scale: scale);
      await tester.open('Sheet');
      // Keyboard menutup sebagian layar.
      await tester.open('Kolom isian');
      await tester.showKeyboard(find.byType(TextField));
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.settle();
      expect(tester.takeException(), isNull);
      // Tombolnya bisa dicapai dan berada di atas keyboard.
      final save = find.widgetWithText(AppButton, 'Simpan');
      await tester.ensureVisible(save);
      await tester.settle();
      expect(tester.getBottomLeft(save).dy, lessThanOrEqualTo(568 - 260));
      await tester.tap(save);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.settle();
      expect(find.byType(AppBottomSheet), findsNothing);

      // Isi panjang tidak mendorong tombol keluar layar.
      await tester.open('Isi panjang');
      expect(tester.takeException(), isNull);
      final done = find.widgetWithText(AppButton, 'Selesai');
      await tester.ensureVisible(done);
      await tester.settle();
      expect(tester.getBottomLeft(done).dy, lessThanOrEqualTo(568));
      await tester.tap(done);
      await tester.settle();
      expect(find.text('Hasil terakhir: selesai'), findsOneWidget);
    });
  }

  // Tes navigasi bawah saat sheet terbuka dan saat isi digulir habis.
  testWidgets('navigasi bawah tertutup sheet dan tidak menutupi isi', (
    tester,
  ) async {
    await tester.openShowcase(const Size(390, 844));
    await tester.open('Navigasi');
    final bar = find.byType(FloatingNavBar);
    await tester.open('Buka sheet');
    // Tekan tab kedua. Yang terkena adalah area gelap.
    await tester.tapAt(tester.getCenter(bar) + const Offset(0, 10));
    await tester.settle();
    expect(tester.widget<FloatingNavBar>(bar).selectedIndex, 0);
    // Tutup sheet jika masih terbuka.
    if (find.text('Batal').evaluate().isNotEmpty) await tester.open('Batal');
    // Gulir sampai habis.
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -5000),
    );
    await tester.settle();
    expect(
      tester.getBottomLeft(find.text('Baris 8 dari 8')).dy,
      lessThan(tester.getCenter(bar).dy),
    );
  });

  // Tes proses yang selesai setelah halamannya hilang.
  testWidgets('proses async tidak menutup halaman lain', (tester) async {
    await tester.openShowcase(const Size(390, 844));
    await tester.open('Sheet');
    await tester.open('Proses async');
    await tester.tap(find.text('Mulai'));
    await tester.settle();
    await tester.tap(find.text('Batal'));
    await tester.settle();
    // Lewati waktu proses.
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
    expect(find.text('Hasil terakhir: ditutup'), findsOneWidget);
  });
}
