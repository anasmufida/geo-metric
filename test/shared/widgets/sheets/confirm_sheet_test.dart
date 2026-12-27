import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/inputs/app_check_row.dart';
import 'package:geo_metric/shared/widgets/navigation/floating_nav_bar.dart';
import 'package:geo_metric/shared/widgets/sheets/confirm_sheet.dart';

import '../widget_tester_helper.dart';

// Tempat semua tes dijalankan.
void main() {
  // Semua jawaban yang diterima pemanggil.
  late List<bool> answers;
  setUp(() => answers = []);

  // Membuka konfirmasi hapus.
  Future<void> open(WidgetTester tester, {bool destructive = true}) {
    return tester.openSheet(
      (context) async => answers.add(
        await ConfirmSheet.show(
          context: context,
          title: 'Hapus bidang?',
          description: 'Titik fotonya tetap ada.',
          confirmLabel: 'Hapus bidang',
          isDestructive: destructive,
        ),
      ),
    );
  }

  // Tes setuju.
  testWidgets('tombol setuju menghasilkan true satu kali', (tester) async {
    await open(tester);
    // Tekan dua kali sebelum layar sempat digambar ulang.
    await tester.tap(find.text('Hapus bidang'));
    await tester.tap(find.text('Hapus bidang'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(answers, [true]);
    // Halaman di bawahnya tidak ikut tertutup.
    expect(find.text('Buka'), findsOneWidget);
  });

  // Tes batal.
  testWidgets('tombol batal menghasilkan false', (tester) async {
    await open(tester);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(answers, [false]);
  });

  // Tes menutup tanpa memilih.
  testWidgets('menutup tanpa memilih dianggap batal', (tester) async {
    await open(tester);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(answers, [false]);
  });

  // Tes tampilan tombol.
  testWidgets('tombol hapus merah dan tombol batal tanpa latar', (
    tester,
  ) async {
    // Membaca variant kedua tombol dari atas.
    List<AppButtonVariant> variants() => tester
        .widgetList<AppButton>(find.byType(AppButton))
        .map((button) => button.variant)
        .toList();
    await open(tester);
    expect(variants(), [AppButtonVariant.danger, AppButtonVariant.text]);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    // Konfirmasi biasa memakai tombol utama.
    await open(tester, destructive: false);
    expect(variants(), [AppButtonVariant.primary, AppButtonVariant.text]);
  });

  // Tes isi tambahan yang statusnya disimpan pemanggil.
  testWidgets('baris centang di dalamnya bisa diubah', (tester) async {
    var deleteFile = false;
    await tester.openSheet(
      (context) => ConfirmSheet.show(
        context: context,
        title: 'Hapus titik foto?',
        description: 'Foto ini akan hilang.',
        confirmLabel: 'Hapus titik foto',
        isDestructive: true,
        child: StatefulBuilder(
          builder: (context, setState) => AppCheckRow(
            label: 'Hapus juga file',
            value: deleteFile,
            onChanged: (value) => setState(() => deleteFile = value),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Hapus juga file'));
    await tester.pumpAndSettle();
    expect(deleteFile, isTrue);
    expect(tester.widget<AppCheckRow>(find.byType(AppCheckRow)).value, isTrue);
  });

  // Tes konfirmasi yang dibuka dari dalam tab.
  testWidgets('konfirmasi dari tab menutupi navigasi bawah', (tester) async {
    final tabs = <int>[];
    for (final (label, expected) in [('Hapus', true), ('Batal', false)]) {
      await tester.openSheetInTab(
        (context) async => answers.add(
          await ConfirmSheet.show(
            context: context,
            title: 'Hapus bidang?',
            description: 'Titik fotonya tetap ada.',
            confirmLabel: 'Hapus',
          ),
        ),
        onTabChanged: tabs.add,
      );
      expect(find.byType(FloatingNavBar).hitTestable(), findsNothing);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(answers.last, expected);
      expect(find.text('Buka'), findsOneWidget);
    }
    expect(tabs, isEmpty);
  });
}
