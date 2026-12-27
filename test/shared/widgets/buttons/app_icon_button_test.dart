import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/shared/widgets/buttons/app_icon_button.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';

import '../widget_tester_helper.dart';

// Lingkaran yang terlihat.
final circle = find.descendant(
  of: find.byType(AppIconButton),
  matching: find.byType(Material),
);

// Tempat semua tes dijalankan.
void main() {
  // Buat satu tes untuk setiap ukuran.
  for (final (size, button, icon) in [
    (AppIconButtonSize.small, 40.0, 22.0),
    (AppIconButtonSize.medium, 44.0, 22.0),
    (AppIconButtonSize.large, 48.0, 24.0),
  ]) {
    testWidgets('ukuran ${size.name} sesuai rancangan', (tester) async {
      await tester.show(
        AppIconButton(
          icon: AppIcons.gpsLinear,
          semanticLabel: 'Lokasi saya',
          size: size,
          onPressed: () {},
        ),
      );
      // Periksa lingkaran, ikon, dan area sentuh.
      expect(tester.getSize(circle), Size.square(button));
      expect(tester.getSize(find.byType(AppIcon)), Size.square(icon));
      expect(tester.getSize(find.byType(AppIconButton)), const Size.square(48));
      // Periksa warna dan bentuk.
      final material = tester.widget<Material>(circle);
      expect(material.color, AppColors.paper);
      expect(material.shape, isA<StadiumBorder>());
    });
  }

  // Tes tekan di tepi area sentuh.
  testWidgets('bisa ditekan sampai tepi area sentuh', (tester) async {
    var count = 0;
    await tester.show(
      AppIconButton(
        icon: AppIcons.gpsLinear,
        semanticLabel: 'Lokasi saya',
        size: AppIconButtonSize.small,
        onPressed: () => count++,
      ),
    );
    // Titik ini berada di luar lingkaran 40, tetapi di dalam area 48.
    final area = tester.getRect(find.byType(AppIconButton));
    await tester.tapAt(area.topCenter + const Offset(0, 2));
    expect(count, 1);
    await tester.pumpAndSettle();
  });

  // Tes tombol nonaktif.
  testWidgets('tombol nonaktif berwarna abu dan tidak bergerak', (
    tester,
  ) async {
    await tester.show(
      const AppIconButton(
        icon: AppIcons.gpsLinear,
        semanticLabel: 'Lokasi saya',
        onPressed: null,
      ),
    );
    expect(tester.widget<Material>(circle).color, AppColors.disabled);
    await tester.press(find.byType(AppIconButton));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.scaleOf(AppIconButton), 1);
  });

  // Tes animasi tekan.
  testWidgets('mengecil lalu memantul', (tester) async {
    await tester.show(
      AppIconButton(
        icon: AppIcons.gpsLinear,
        semanticLabel: 'Lokasi saya',
        onPressed: () {},
      ),
    );
    await tester.expectPressBounce(AppIconButton, 0.9);
  });

  // Tes pembaca layar.
  testWidgets('label dibacakan sebagai tombol', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.show(
      AppIconButton(
        icon: AppIcons.altArrowLeftLinear,
        semanticLabel: 'Kembali',
        onPressed: () {},
      ),
    );
    // Tunggu berkas SVG selesai dibaca agar labelnya terpasang.
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Kembali')),
      isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
    );
    // Periksa ukuran sentuh dan label menurut pedoman Android dan iOS.
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
