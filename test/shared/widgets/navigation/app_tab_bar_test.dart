import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/shared/widgets/navigation/app_tab_bar.dart';

import '../widget_tester_helper.dart';

// Letak pil putih.
Rect pill(WidgetTester tester) => tester.getRect(
  find.descendant(
    of: find.byType(AnimatedPositionedDirectional),
    matching: find.byType(DecoratedBox),
  ),
);

// Membaca gaya tulisan tab yang benar-benar tampil.
TextStyle labelStyle(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(find.text(label)).text.style!;

// Deretan tab contoh dengan lebar layar rancangan.
Widget tabBar(
  int selected, {
  ValueChanged<int>? onChanged,
  List<String> tabs = const ['Titik Foto', 'Bidang'],
  double width = 358,
}) => SizedBox(
  width: width,
  child: AppTabBar(
    tabs: tabs,
    selectedIndex: selected,
    onChanged: onChanged ?? (_) {},
  ),
);

// Tempat semua tes dijalankan.
void main() {
  // Tes ukuran dan gaya.
  testWidgets('ukuran pil dan gaya tulisan sesuai rancangan', (tester) async {
    await tester.show(tabBar(0));
    final bar = tester.getRect(find.byType(AppTabBar));
    expect(bar.height, 48);
    expect(pill(tester).size, const Size(173, 40));
    expect(pill(tester).left - bar.left, 4);
    // Tab aktif tebal dan gelap, tab lain pudar.
    expect(labelStyle(tester, 'Titik Foto').fontWeight, FontWeight.w600);
    expect(labelStyle(tester, 'Titik Foto').color, AppColors.ink);
    expect(labelStyle(tester, 'Bidang').fontWeight, FontWeight.w500);
    expect(labelStyle(tester, 'Bidang').color, AppColors.muted);
  });

  // Tes callback.
  testWidgets('mengirim urutan yang benar hanya saat berganti', (tester) async {
    final changes = <int>[];
    await tester.show(
      tabBar(1, tabs: const ['A', 'B', 'C'], onChanged: changes.add),
    );
    await tester.tap(find.text('C'));
    await tester.tap(find.text('A'));
    // Tab B sudah aktif, jadi tidak mengirim apa pun.
    await tester.tap(find.text('B'));
    expect(changes, [2, 0]);
    // Pil tidak bergerak sendiri karena halaman belum mengubah status.
    await tester.pumpAndSettle();
    expect(pill(tester).center.dx, closeTo(400, 0.1));
  });

  // Tes jumlah tab berbeda.
  testWidgets('pil selalu tepat di belakang tab aktif', (tester) async {
    const tabs = ['A', 'B', 'C', 'D'];
    for (final index in [0, 1, 2, 3]) {
      await tester.show(tabBar(index, tabs: tabs));
      await tester.pumpAndSettle();
      expect(
        pill(tester).center.dx,
        closeTo(tester.getCenter(find.text(tabs[index])).dx, 0.1),
      );
    }
  });

  // Tes animasi.
  testWidgets('pil bergeser halus ke tab baru', (tester) async {
    await tester.show(tabBar(0));
    final start = pill(tester).left;
    await tester.show(tabBar(1));
    await tester.pump(const Duration(milliseconds: 30));
    // Di tengah gerakan, pil berada di antara kedua tab.
    expect(pill(tester).left, inExclusiveRange(start, start + 177));
    await tester.pumpAndSettle();
    expect(pill(tester).left, start + 177);
  });

  // Tes pengaturan kurangi gerakan di Android.
  testWidgets('pil langsung berpindah saat animasi dimatikan', (tester) async {
    await tester.show(tabBar(0), reduceMotion: true);
    final start = pill(tester).left;
    await tester.show(tabBar(1), reduceMotion: true);
    await tester.pump();
    expect(pill(tester).left, start + 177);
  });

  // Tes pengaturan kurangi gerakan di iOS.
  testWidgets('pil langsung berpindah saat Reduce Motion iOS aktif', (
    tester,
  ) async {
    tester.enableIosReduceMotion();
    await tester.show(tabBar(0));
    final start = pill(tester).left;
    await tester.show(tabBar(1));
    await tester.pump();
    expect(pill(tester).left, start + 177);
  });

  // Tes layar sempit dengan huruf besar.
  testWidgets('tetap rapi di layar sempit dengan huruf besar', (tester) async {
    await tester.show(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: tabBar(0, width: 260),
      ),
    );
    expect(tester.takeException(), isNull);
    // Pil ikut bertambah tinggi bersama tulisan.
    expect(tester.getSize(find.byType(AppTabBar)).height, greaterThan(48));
    expect(
      pill(tester).height,
      tester.getSize(find.byType(AppTabBar)).height - 8,
    );
  });

  // Tes pembaca layar.
  testWidgets('tab aktif dibacakan sebagai terpilih', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.show(tabBar(0));
    expect(
      tester.getSemantics(find.text('Titik Foto')),
      isSemantics(
        label: 'Titik Foto',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Bidang')),
      isSemantics(label: 'Bidang', isSelected: false, hasTapAction: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });
}
