import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/shared/widgets/buttons/app_icon_button.dart';
import 'package:geo_metric/shared/widgets/navigation/app_top_bar.dart';

import '../widget_tester_helper.dart';

// Tempat semua tes dijalankan.
void main() {
  // Tes judul panjang dengan huruf besar di layar sempit.
  testWidgets('judul panjang tidak pernah dipotong', (tester) async {
    await tester.show(
      const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(2)),
        child: SizedBox(
          width: 288,
          child: AppTopBar(title: 'Judul panjang yang butuh banyak baris'),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final title = tester.renderObject<RenderParagraph>(
      find.text('Judul panjang yang butuh banyak baris'),
    );
    expect(title.didExceedMaxLines, isFalse);
  });

  // Tes judul saja.
  testWidgets('tanpa aksi hanya menampilkan judul di tengah', (tester) async {
    await tester.show(const AppTopBar(title: 'Riwayat survei'));
    expect(find.byType(AppIconButton), findsNothing);
    expect(tester.getSize(find.byType(AppTopBar)).height, 48);
    expect(tester.getCenter(find.text('Riwayat survei')).dx, 400);
  });

  // Tes kedua tombol.
  testWidgets('tombol kembali dan tombol kanan menjalankan aksinya', (
    tester,
  ) async {
    var back = 0;
    var help = 0;
    await tester.show(
      AppTopBar(
        title: 'Dari Titik Foto',
        onBack: () => back++,
        trailing: AppIconButton(
          icon: AppIcons.questionCircleLinear,
          semanticLabel: 'Panduan',
          onPressed: () => help++,
        ),
      ),
    );
    await tester.tap(find.byType(AppIconButton).first);
    expect((back, help), (1, 0));
    await tester.tap(find.byType(AppIconButton).last);
    expect((back, help), (1, 1));
    await tester.pumpAndSettle();
  });

  // Tes letak judul saat hanya ada satu tombol.
  testWidgets('judul tetap di tengah dengan satu tombol', (tester) async {
    await tester.show(AppTopBar(title: 'Foto Geotag', onBack: () {}));
    expect(tester.getCenter(find.text('Foto Geotag')).dx, 400);
  });

  // Tes jarak dari status bar.
  testWidgets('turun sesuai tinggi status bar', (tester) async {
    await tester.show(
      const MediaQuery(
        data: MediaQueryData(padding: EdgeInsets.only(top: 59, bottom: 34)),
        child: AppTopBar(title: 'Foto Geotag'),
      ),
    );
    // Sisi bawah tidak ikut ditambah.
    expect(tester.getSize(find.byType(AppTopBar)).height, 48 + 59);
  });

  // Tes huruf besar di layar sempit.
  testWidgets('judul panjang dengan huruf besar tidak meluber', (tester) async {
    await tester.show(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: SizedBox(
          width: 288,
          child: AppTopBar(title: 'Laporan Kebun Sleman Utara', onBack: () {}),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    // Tinggi mengikuti dua baris judul.
    expect(tester.getSize(find.byType(AppTopBar)).height, greaterThan(48));
  });

  // Tes pembaca layar.
  testWidgets('judul dan tombol kembali dikenali', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.show(AppTopBar(title: 'Foto Geotag', onBack: () {}));
    expect(
      tester.getSemantics(find.text('Foto Geotag')),
      isSemantics(label: 'Foto Geotag', isHeader: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Kembali')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });
}
