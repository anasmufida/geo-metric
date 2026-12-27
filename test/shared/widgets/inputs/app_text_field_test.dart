import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/shared/widgets/inputs/app_text_field.dart';

import '../widget_tester_helper.dart';

// Membaca warna label yang benar-benar tampil.
Color? labelColor(WidgetTester tester) => tester
    .renderObject<RenderParagraph>(find.text('Nama bidang'))
    .text
    .style!
    .color;

// Tempat semua tes dijalankan.
void main() {
  // Lebar label dihitung dengan huruf asli.
  setUpAll(loadAppFont);

  // Penyimpan isi dan pengatur fokus milik tes, seperti milik halaman.
  late TextEditingController controller;
  late FocusNode focus;
  setUp(() {
    controller = TextEditingController();
    focus = FocusNode();
  });
  tearDown(() {
    controller.dispose();
    focus.dispose();
  });

  // Kolom contoh dengan lebar kolom di dalam sheet.
  Widget field({
    String? error,
    bool enabled = true,
    bool readOnly = false,
    List<TextInputFormatter>? formatters,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
  }) => SizedBox(
    width: 326,
    child: AppTextField(
      controller: controller,
      focusNode: focus,
      label: 'Nama bidang',
      hint: 'Contoh: Kebun',
      icon: AppIcons.penLinear,
      errorText: error,
      enabled: enabled,
      readOnly: readOnly,
      inputFormatters: formatters,
      textInputAction: TextInputAction.done,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    ),
  );

  // Tes ukuran dan letak.
  testWidgets('tinggi dan jarak sesuai rancangan', (tester) async {
    controller.text = 'Kebun Sleman';
    await tester.show(field());
    final box = tester.getRect(find.byType(AppTextField));
    expect(box.height, 48);
    // Label dimulai setelah jarak 16, ikon 16, dan jarak 8.
    final label = tester.getRect(find.text('Nama bidang'));
    expect(label.left - box.left, 40);
    // Isi dimulai 8 setelah label.
    final value = tester.getRect(find.byType(EditableText));
    expect(value.left - label.right, closeTo(8, 0.1));
    expect(value.center.dy, closeTo(label.center.dy, 0.5));
  });

  // Tes mengetik, callback, dan warna label.
  testWidgets('mengetik mengubah controller dan menjalankan callback', (
    tester,
  ) async {
    final changes = <String>[];
    String? submitted;
    await tester.show(
      field(onChanged: changes.add, onSubmitted: (text) => submitted = text),
    );
    // Label menonjol saat kosong.
    expect(labelColor(tester), AppColors.ink);
    await tester.enterText(find.byType(TextField), 'Kebun');
    await tester.pump();
    expect(controller.text, 'Kebun');
    expect(changes, ['Kebun']);
    // Label memudar setelah terisi.
    expect(labelColor(tester), AppColors.muted);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submitted, 'Kebun');
  });

  // Tes isi yang diubah oleh halaman.
  testWidgets('perubahan controller dari halaman ikut tampil', (tester) async {
    await tester.show(field());
    controller.text = 'Sawah Bantul';
    await tester.pump();
    expect(find.text('Sawah Bantul'), findsOneWidget);
    expect(labelColor(tester), AppColors.muted);
  });

  // Tes kepemilikan controller.
  testWidgets('controller dan fokus tetap hidup setelah kolom dibuang', (
    tester,
  ) async {
    await tester.show(field());
    await tester.show(const SizedBox());
    // Kedua baris ini gagal jika kolom ikut membuangnya.
    controller.text = 'masih bisa dipakai';
    focus.addListener(() {});
    expect(tester.takeException(), isNull);
  });

  // Tes fokus lewat label.
  testWidgets('menekan label membuka kolom dan garis tepi', (tester) async {
    await tester.show(field());
    await tester.tap(find.text('Nama bidang'));
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isTrue);
    // Periksa garis dari tema.
    final decoration = tester
        .widget<InputDecorator>(find.byType(InputDecorator))
        .decoration;
    expect(decoration.focusedBorder!.borderSide.color, AppColors.ink);
    expect(tester.getSize(find.byType(AppTextField)).height, 48);
  });

  // Tes pesan kesalahan.
  testWidgets('pesan kesalahan tampil di bawah kolom', (tester) async {
    await tester.show(field(error: 'Nama bidang wajib diisi'));
    await tester.pumpAndSettle();
    final message = find.text('Nama bidang wajib diisi');
    final style = tester.renderObject<RenderParagraph>(message).text.style!;
    expect(style.color, AppColors.error);
    expect(style.fontSize, 12);
    // Tinggi 48, jarak 4, dan pesan 16.
    expect(tester.getSize(find.byType(AppTextField)).height, 68);
    // Pesan sejajar dengan ikon.
    final left = tester.getTopLeft(find.byType(AppTextField)).dx;
    expect(tester.getTopLeft(message).dx - left, 16);
  });

  // Tes kolom nonaktif.
  testWidgets('kolom nonaktif tidak bisa dipilih', (tester) async {
    controller.text = 'Kebun';
    await tester.show(field(enabled: false));
    await tester.tap(find.byType(TextField), warnIfMissed: false);
    await tester.pump();
    expect(focus.hasFocus, isFalse);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).style.color,
      AppColors.muted,
    );
  });

  // Tes kolom hanya baca.
  testWidgets('kolom hanya baca tidak membuka keyboard', (tester) async {
    controller.text = 'Kebun';
    await tester.show(field(readOnly: true));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(controller.text, 'Kebun');
  });

  // Tes penyaring huruf.
  testWidgets('penyaring membuang huruf yang tidak boleh', (tester) async {
    await tester.show(
      field(formatters: [FilteringTextInputFormatter.digitsOnly]),
    );
    await tester.enterText(find.byType(TextField), 'a1b2');
    expect(controller.text, '12');
  });

  // Tes pembaca layar.
  testWidgets('label dan isi dibacakan sebagai kolom isian', (tester) async {
    final semantics = tester.ensureSemantics();
    controller.text = 'Kebun';
    await tester.show(field());
    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(
        label: 'Nama bidang',
        value: 'Kebun',
        isTextField: true,
        isEnabled: true,
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });

  // Tes huruf besar di HP.
  testWidgets('huruf besar tidak membuat isi meluber', (tester) async {
    controller.text = 'Kebun';
    await tester.show(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: field(),
      ),
    );
    expect(tester.takeException(), isNull);
    // Isi masih punya ruang untuk dibaca.
    expect(tester.getSize(find.byType(EditableText)).width, greaterThan(100));
  });

  // Tes contoh isian yang butuh ruang lebih.
  testWidgets('contoh isian terlihat utuh di kolom sempit', (tester) async {
    for (final (width, scale) in [(326.0, 1.0), (256.0, 1.0), (326.0, 1.5)]) {
      await tester.show(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: SizedBox(
            width: width,
            child: AppTextField(
              controller: controller,
              label: 'Nama bidang',
              hint: 'Contoh: Kebun Sleman',
              icon: AppIcons.penLinear,
            ),
          ),
        ),
      );
      final hint = tester.renderObject<RenderParagraph>(
        find.text('Contoh: Kebun Sleman'),
      );
      expect(hint.didExceedMaxLines, isFalse, reason: '$width, $scale');
      // Lebar rancangan tetap satu baris.
      if (width == 326 && scale == 1) {
        expect(tester.getSize(find.byType(AppTextField)).height, 48);
      }
    }
  });

  // Tes label saat huruf diperbesar atau kolom sempit.
  testWidgets('label pindah ke atas jika ruangnya tidak cukup', (tester) async {
    final semantics = tester.ensureSemantics();
    // Menampilkan kolom dengan lebar dan ukuran huruf tertentu.
    Future<void> showAt(double width, double scale) => tester.show(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: SizedBox(
          width: width,
          child: AppTextField(
            controller: controller,
            focusNode: focus,
            label: 'Nama bidang',
            icon: AppIcons.penLinear,
          ),
        ),
      ),
    );
    // Ukuran normal tetap satu baris di semua lebar yang dipakai.
    for (final width in [256.0, 288.0, 326.0, 358.0]) {
      await showAt(width, 1);
      expect(tester.getSize(find.byType(AppTextField)).height, 48);
    }
    // Ketik sesuatu, lalu perbesar huruf saat kolom sedang diisi.
    await tester.enterText(find.byType(TextField), 'Kebun');
    final state = tester.state(find.byType(EditableText));
    for (final width in [256.0, 326.0]) {
      await showAt(width, 2);
      expect(tester.takeException(), isNull);
      // Label utuh dan berada di atas kolom.
      final label = tester.renderObject<RenderParagraph>(
        find.text('Nama bidang'),
      );
      expect(label.didExceedMaxLines, isFalse);
      expect(
        tester.getBottomLeft(find.text('Nama bidang')).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(TextField)).dy),
      );
      // Isi, fokus, dan bacaannya tetap.
      expect(tester.state(find.byType(EditableText)), same(state));
      expect(focus.hasFocus, isTrue);
      expect(controller.text, 'Kebun');
      expect(
        tester.getSemantics(find.byType(EditableText)),
        isSemantics(label: 'Nama bidang', value: 'Kebun', isTextField: true),
      );
    }
    // Kembali ke samping saat huruf dikecilkan lagi.
    await showAt(326, 1);
    expect(tester.getSize(find.byType(AppTextField)).height, 48);
    expect(tester.state(find.byType(EditableText)), same(state));
    semantics.dispose();
  });
}
