import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/shared/widgets/buttons/app_chip.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';

import '../widget_tester_helper.dart';

// Kapsul yang terlihat pada chip yang bisa ditekan.
final capsule = find.descendant(
  of: find.byType(AppChip),
  matching: find.byType(Material),
);

// Membaca gaya tulisan chip yang benar-benar tampil.
TextStyle labelStyle(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(find.text(label)).text.style!;

// Tempat semua tes dijalankan.
void main() {
  // Tes chip biasa.
  testWidgets('chip biasa putih setinggi 36 dan menjalankan aksi', (
    tester,
  ) async {
    var count = 0;
    await tester.show(AppChip(label: '4 titik foto', onTap: () => count++));
    expect(tester.widget<Material>(capsule).color, AppColors.paper);
    expect(tester.getSize(capsule).height, 36);
    // Area sentuhnya lebih tinggi dari kapsul.
    expect(tester.getSize(find.byType(AppChip)).height, 48);
    // Periksa huruf dari tema.
    expect(labelStyle(tester, '4 titik foto').color, AppColors.ink);
    expect(labelStyle(tester, '4 titik foto').fontSize, 12);
    await tester.tap(find.byType(AppChip));
    expect(count, 1);
    await tester.pumpAndSettle();
  });

  // Tes chip aktif.
  testWidgets('chip aktif berwarna gelap', (tester) async {
    await tester.show(
      AppChip(label: 'Titik foto', isSelected: true, onTap: () {}),
    );
    expect(tester.widget<Material>(capsule).color, AppColors.ink);
    expect(labelStyle(tester, 'Titik foto').color, AppColors.paper);
  });

  // Tes chip hapus.
  testWidgets('chip hapus bertulisan merah dengan ikon gelap', (tester) async {
    await tester.show(
      AppChip(
        label: 'Hapus',
        icon: AppIcons.trashBinMinimalisticLinear,
        isDanger: true,
        onTap: () {},
      ),
    );
    expect(labelStyle(tester, 'Hapus').color, AppColors.error);
    final icon = tester.widget<AppIcon>(find.byType(AppIcon));
    expect(icon.color, AppColors.ink);
    expect(tester.getSize(find.byType(AppIcon)), const Size.square(16));
  });

  // Tes keterangan.
  testWidgets('tanpa aksi menjadi keterangan abu, bukan tombol', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.show(const AppChip(label: 'Gambar manual'));
    expect(find.byType(TextButton), findsNothing);
    expect(tester.getSize(find.byType(AppChip)).height, 36);
    expect(labelStyle(tester, 'Gambar manual').color, AppColors.ink);
    // Baca latar kapsul abu yang benar-benar tampil.
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(AppChip),
        matching: find.byType(DecoratedBox),
      ),
    );
    final background = (box.decoration as ShapeDecoration).color!;
    // Bandingkan terang tulisan dan latarnya.
    final contrast =
        (background.computeLuminance() + 0.05) /
        (labelStyle(tester, 'Gambar manual').color!.computeLuminance() + 0.05);
    expect(contrast, greaterThanOrEqualTo(4.5));
    expect(
      tester.getSemantics(find.text('Gambar manual')),
      isSemantics(isButton: false, hasTapAction: false),
    );
    semantics.dispose();
  });

  // Tes lebar chip di dalam baris.
  testWidgets('melebar jika pemakai memintanya', (tester) async {
    await tester.show(
      SizedBox(
        width: 358,
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: AppChip(label: 'Ubah nama', onTap: () {}),
            ),
            Expanded(
              child: AppChip(label: 'Hapus', onTap: () {}),
            ),
          ],
        ),
      ),
    );
    expect(tester.getSize(capsule.first).width, 173);
    expect(tester.getSize(capsule.last).width, 173);
    // Tulisan tetap di tengah kapsul.
    expect(
      tester.getCenter(find.text('Hapus')).dx,
      closeTo(tester.getCenter(capsule.last).dx, 0.5),
    );
  });

  // Tes animasi tekan.
  testWidgets('mengecil lalu memantul', (tester) async {
    await tester.show(AppChip(label: 'Layer', onTap: () {}));
    await tester.expectPressBounce(AppChip, 0.95);
  });

  // Tes pembaca layar.
  testWidgets('status aktif dan label pengganti dibacakan', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.show(
      AppChip(
        label: '+',
        semanticLabel: 'Tambah tinggi',
        isSelected: true,
        onTap: () {},
      ),
    );
    expect(
      tester.getSemantics(find.text('+')),
      isSemantics(
        label: 'Tambah tinggi',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });
}
