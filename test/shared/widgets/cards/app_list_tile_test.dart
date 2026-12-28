import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/shared/widgets/cards/app_card.dart';
import 'package:geo_metric/shared/widgets/cards/app_list_tile.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';

import '../widget_tester_helper.dart';

// Tempat semua tes dijalankan.
void main() {
  // Tes tinggi empat bentuk di rancangan.
  testWidgets('tinggi setiap bentuk sesuai rancangan', (tester) async {
    // Pasangkan setiap bentuk dengan tingginya.
    final tiles = {
      const AppListTile(title: 'Belum ada bidang', subtitle: 'Mulai'): 60.0,
      AppListTile(title: 'Citra tidak muncul?', onTap: () {}): 48.0,
      const AppListTile(
        title: 'PDF saja',
        subtitle: 'Dua halaman',
        icon: AppIcons.documentTextBoldDuotone,
      ): 68.0,
      const AppListTile(
        title: 'Patok',
        subtitle: '-7.700000',
        meta: 'GPS langsung',
        leading: ColoredBox(color: Colors.green),
      ): 70.0,
    };
    for (final MapEntry(key: tile, value: height) in tiles.entries) {
      await tester.show(tile);
      expect(
        tester.getSize(find.byType(AppListTile)).height,
        closeTo(height, 0.1),
      );
      // Sudut mengikuti ada tidaknya kotak kiri.
      expect(
        tester.widget<AppCard>(find.byType(AppCard)).radius,
        height > 60 ? 24 : 20,
      );
    }
  });

  // Tes isi kotak kiri.
  testWidgets('gambar mengisi kotak dan ikon berada di tengah', (tester) async {
    await tester.show(
      const AppListTile(
        title: 'Patok',
        leading: ColoredBox(key: Key('foto'), color: Colors.green),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('foto'))), const Size(52, 52));
    await tester.show(
      const AppListTile(title: 'GPS', icon: AppIcons.gpsBoldDuotone),
    );
    expect(tester.getSize(find.byType(AppIcon)), const Size(32, 32));
    expect(
      tester.widget<AppIcon>(find.byType(AppIcon)).color,
      AppColors.accent,
    );
  });

  // Tes isi kanan.
  testWidgets('panah hanya tampil saat bisa ditekan', (tester) async {
    await tester.show(const AppListTile(title: 'Baris'));
    expect(find.byType(AppIcon), findsNothing);
    await tester.show(AppListTile(title: 'Baris', onTap: () {}));
    expect(
      tester.widget<AppIcon>(find.byType(AppIcon)).icon,
      AppIcons.altArrowRightLinear,
    );
    // Isi dari pemakai menggantikan panah.
    await tester.show(
      AppListTile(title: 'Baris', trailing: const Text('3'), onTap: () {}),
    );
    expect(find.byType(AppIcon), findsNothing);
    expect(find.text('3'), findsOneWidget);
  });

  // Tes aksi dan pembaca layar.
  testWidgets('seluruh baris menjadi satu tombol', (tester) async {
    var count = 0;
    final semantics = tester.ensureSemantics();
    await tester.show(
      AppListTile(title: 'PDF', subtitle: 'Dua halaman', onTap: () => count++),
    );
    await tester.tap(find.byType(AppListTile));
    expect(count, 1);
    expect(
      tester.getSemantics(find.text('PDF')),
      isSemantics(
        label: 'PDF\nDua halaman',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await tester.pumpAndSettle();
    // Baris tanpa aksi bukan tombol.
    await tester.show(const AppListTile(title: 'PDF', subtitle: 'Halaman'));
    expect(
      tester.getSemantics(find.text('PDF')),
      isSemantics(label: 'PDF\nHalaman', isButton: false),
    );
    semantics.dispose();
  });

  // Tes tulisan panjang di layar sempit.
  testWidgets('tulisan panjang dan huruf besar tidak meluber', (tester) async {
    await tester.show(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: SizedBox(
          width: 288,
          child: AppListTile(
            title: 'Patok batas barat laut kebun Sleman Utara',
            subtitle: '-7.700000, 110.350000',
            meta: 'GPS langsung, ketelitian 3 meter',
            icon: AppIcons.gpsBoldDuotone,
            onTap: () {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
