import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/shared/widgets/navigation/floating_nav_bar.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';

import '../widget_tester_helper.dart';

// Tab contoh.
const items = [
  FloatingNavItem(icon: AppIcons.home2Linear, label: 'Beranda'),
  FloatingNavItem(icon: AppIcons.mapLinear, label: 'Peta'),
  FloatingNavItem(icon: AppIcons.clipboardListLinear, label: 'Riwayat'),
];

// Letak lingkaran hitam.
Rect circle(WidgetTester tester) => tester.getRect(
  find.descendant(
    of: find.byType(AnimatedPositionedDirectional),
    matching: find.byType(DecoratedBox),
  ),
);

// Warna ikon pada urutan tertentu.
Color? iconColor(WidgetTester tester, int index) =>
    tester.widget<AppIcon>(find.byType(AppIcon).at(index)).color;

// Navigasi contoh.
Widget navBar(
  int selected, {
  List<FloatingNavItem> tabs = items,
  ValueChanged<int>? onChanged,
}) => FloatingNavBar(
  items: tabs,
  selectedIndex: selected,
  onChanged: onChanged ?? (_) {},
);

// Tempat semua tes dijalankan.
void main() {
  // Tes ukuran dan warna.
  testWidgets('ukuran, ikon, dan warna sesuai rancangan', (tester) async {
    await tester.show(navBar(0));
    // Latar 98 terdiri dari jarak 20, kapsul 58, dan jarak 20.
    expect(tester.getSize(find.byType(FloatingNavBar)).height, 98);
    expect(circle(tester).size, const Size.square(54));
    // Setiap tab memakai ikon yang dikirim.
    final icons = tester.widgetList<AppIcon>(find.byType(AppIcon));
    expect(icons.map((icon) => icon.icon), items.map((item) => item.icon));
    // Hanya ikon aktif yang putih.
    expect(iconColor(tester, 0), AppColors.paper);
    expect(iconColor(tester, 1), AppColors.ink);
    expect(iconColor(tester, 2), AppColors.ink);
  });

  // Tes callback.
  testWidgets('mengirim urutan yang benar hanya saat berganti', (tester) async {
    final changes = <int>[];
    await tester.show(navBar(0, onChanged: changes.add));
    await tester.tap(find.byType(AppIcon).at(2));
    await tester.tap(find.byType(AppIcon).at(1));
    // Beranda sudah aktif, jadi tidak mengirim apa pun.
    await tester.tap(find.byType(AppIcon).at(0));
    expect(changes, [2, 1]);
    await tester.pumpAndSettle();
  });

  // Tes jumlah tab berbeda.
  testWidgets('menerima jumlah tab lain', (tester) async {
    await tester.show(navBar(3, tabs: [...items, items.first]));
    expect(find.byType(AppIcon), findsNWidgets(4));
    expect(
      circle(tester).center.dx,
      closeTo(tester.getCenter(find.byType(AppIcon).last).dx, 0.1),
    );
  });

  // Tes animasi.
  testWidgets('lingkaran bergeser halus tanpa mengubah ukuran', (tester) async {
    await tester.show(navBar(0));
    final start = circle(tester).left;
    await tester.show(navBar(2));
    await tester.pump(const Duration(milliseconds: 30));
    expect(circle(tester).left, inExclusiveRange(start, start + 112));
    expect(tester.getSize(find.byType(FloatingNavBar)).height, 98);
    await tester.pumpAndSettle();
    // Dua tab 54 dan dua jarak 2.
    expect(circle(tester).left, start + 112);
    expect(iconColor(tester, 0), AppColors.ink);
    expect(iconColor(tester, 2), AppColors.paper);
  });

  // Tes pengaturan kurangi gerakan.
  testWidgets('langsung berpindah saat animasi dimatikan', (tester) async {
    await tester.show(navBar(0), reduceMotion: true);
    final start = circle(tester).left;
    await tester.show(navBar(1), reduceMotion: true);
    await tester.pump();
    expect(circle(tester).left, start + 56);
    expect(iconColor(tester, 1), AppColors.paper);
  });

  // Tes jarak dari sisi bawah HP.
  testWidgets('jarak bawah mengikuti ruang aman HP', (tester) async {
    await tester.show(
      MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(bottom: 34)),
        child: navBar(0),
      ),
    );
    // Jarak 34 lebih besar dari 20, jadi dipakai yang 34.
    expect(tester.getSize(find.byType(FloatingNavBar)).height, 20 + 58 + 34);
  });

  // Tes isi halaman di belakang latar.
  testWidgets('latar memudar tidak menghalangi sentuhan', (tester) async {
    var count = 0;
    await tester.show(
      Scaffold(
        extendBody: true,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => count++,
        ),
        bottomNavigationBar: navBar(0),
      ),
    );
    // Tekan sisi kiri navigasi, di luar kapsul.
    final bar = tester.getRect(find.byType(FloatingNavBar));
    await tester.tapAt(bar.centerLeft + const Offset(20, 0));
    expect(count, 1);
  });

  // Tes pembaca layar.
  testWidgets('nama dan status tab dibacakan', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.show(navBar(1));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Peta')),
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Riwayat')),
      isSemantics(isSelected: false, hasTapAction: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
