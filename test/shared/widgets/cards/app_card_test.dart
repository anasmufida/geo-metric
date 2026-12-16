import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/theme/app_dimens.dart';
import 'package:geo_metric/core/theme/app_effects.dart';
import 'package:geo_metric/shared/widgets/cards/app_card.dart';

import '../widget_tester_helper.dart';

// Membaca latar kartu.
BoxDecoration decoration(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(AppCard),
        matching: find.byType(DecoratedBox),
      ),
    )
    .map((box) => box.decoration)
    .whereType<BoxDecoration>()
    .first;

// Isi contoh berukuran tetap.
const content = SizedBox(width: 100, height: 50, child: Text('Isi'));

// Tempat semua tes dijalankan.
void main() {
  // Tes tampilan bawaan.
  testWidgets('memakai latar, sudut, dan jarak dari token', (tester) async {
    await tester.show(const AppCard(child: content));
    expect(decoration(tester).gradient, AppGradients.card);
    expect(
      decoration(tester).borderRadius,
      BorderRadius.circular(AppRadius.card),
    );
    // Ukuran isi ditambah jarak 16 di setiap sisi.
    expect(tester.getSize(find.byType(AppCard)), const Size(132, 82));
  });

  // Tes jarak dan sudut yang dikirim sendiri.
  testWidgets('jarak dan sudut bisa diganti', (tester) async {
    await tester.show(
      const AppCard(
        padding: EdgeInsets.all(AppSpacing.s8),
        radius: AppRadius.cardSmall,
        child: content,
      ),
    );
    expect(
      decoration(tester).borderRadius,
      BorderRadius.circular(AppRadius.cardSmall),
    );
    expect(tester.getSize(find.byType(AppCard)), const Size(116, 66));
  });

  // Tes kartu yang hanya menampilkan isi.
  testWidgets('kartu tanpa aksi bukan tombol', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.show(const AppCard(child: content));
    expect(find.byType(InkWell), findsNothing);
    expect(
      tester.getSemantics(find.text('Isi')),
      isSemantics(isButton: false, hasTapAction: false),
    );
    semantics.dispose();
  });

  // Tes kartu yang bisa ditekan.
  testWidgets('kartu dengan aksi menjadi tombol berukuran sama', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var count = 0;
    await tester.show(AppCard(onTap: () => count++, child: content));
    // Ukurannya tidak boleh berbeda dari kartu biasa.
    expect(tester.getSize(find.byType(AppCard)), const Size(132, 82));
    expect(
      tester.getSemantics(find.text('Isi')),
      isSemantics(label: 'Isi', isButton: true, hasTapAction: true),
    );
    await tester.tap(find.byType(AppCard));
    expect(count, 1);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  // Tes animasi tekan.
  testWidgets('mengecil lalu memantul', (tester) async {
    await tester.show(AppCard(onTap: () {}, child: content));
    await tester.expectPressBounce(AppCard, 0.98);
  });

  // Tes kartu di dalam daftar.
  testWidgets('menggulir daftar tidak menjalankan aksi', (tester) async {
    var count = 0;
    await tester.show(
      ListView(
        children: [
          for (var i = 0; i < 20; i++)
            AppCard(onTap: () => count++, child: Text('Kartu $i')),
        ],
      ),
    );
    await tester.drag(find.text('Kartu 3'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(count, 0);
  });
}
