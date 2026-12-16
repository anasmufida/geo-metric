import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/shared/widgets/inputs/app_check_row.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';

import '../widget_tester_helper.dart';

// Ikon yang sedang terlihat.
AppIcon visibleIcon(WidgetTester tester) =>
    tester.widget<AppIcon>(find.byType(AppIcon).hitTestable());

// Tempat semua tes dijalankan.
void main() {
  // Tes status dari halaman.
  testWidgets('ikon mengikuti status dari halaman', (tester) async {
    await tester.show(
      AppCheckRow(label: 'Hapus file', value: false, onChanged: (_) {}),
    );
    expect(visibleIcon(tester).icon, AppIcons.circleLinear);
    // Menekan saja tidak mengubah tampilan, status milik halaman.
    await tester.tap(find.byType(AppCheckRow));
    await tester.pumpAndSettle();
    expect(visibleIcon(tester).icon, AppIcons.circleLinear);
    // Tampilan berubah setelah halaman mengirim status baru.
    await tester.show(
      AppCheckRow(label: 'Hapus file', value: true, onChanged: (_) {}),
    );
    expect(visibleIcon(tester).icon, AppIcons.checkCircleLinear);
  });

  // Tes callback di seluruh baris.
  testWidgets('ikon, tulisan, dan sisa baris menjalankan aksi sekali', (
    tester,
  ) async {
    final values = <bool>[];
    await tester.show(
      AppCheckRow(label: 'Hapus file', value: false, onChanged: values.add),
    );
    // Tekan ikon.
    await tester.tapAt(tester.getCenter(find.byType(AppIcon).first));
    expect(values, [true]);
    // Tekan tulisan.
    await tester.tap(find.text('Hapus file'));
    expect(values, [true, true]);
    // Tekan ujung kanan baris yang kosong.
    final row = tester.getRect(find.byType(AppCheckRow));
    await tester.tapAt(row.centerRight - const Offset(4, 0));
    expect(values, [true, true, true]);
    await tester.pumpAndSettle();
  });

  // Tes baris nonaktif.
  testWidgets('baris nonaktif pudar', (tester) async {
    await tester.show(
      const AppCheckRow(label: 'Hapus file', value: false, onChanged: null),
    );
    await tester.tap(find.byType(AppCheckRow));
    await tester.pump();
    expect(visibleIcon(tester).color, AppColors.muted);
    expect(
      tester.widget<Text>(find.text('Hapus file')).style!.color,
      AppColors.muted,
    );
  });

  // Tes pembaca layar.
  testWidgets('dibacakan sebagai satu centang', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.show(
      AppCheckRow(label: 'Hapus file', value: true, onChanged: (_) {}),
    );
    expect(
      tester.getSemantics(find.text('Hapus file')),
      isSemantics(
        label: 'Hapus file',
        hasCheckedState: true,
        isChecked: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    // Baris nonaktif tidak punya aksi.
    await tester.show(
      const AppCheckRow(label: 'Hapus file', value: false, onChanged: null),
    );
    expect(
      tester.getSemantics(find.text('Hapus file')),
      isSemantics(isChecked: false, isEnabled: false, hasTapAction: false),
    );
    semantics.dispose();
  });

  // Tes tulisan panjang.
  testWidgets('tulisan panjang turun baris', (tester) async {
    await tester.show(
      SizedBox(
        width: 160,
        child: AppCheckRow(
          label: 'Hapus juga file di galeri HP',
          value: false,
          onChanged: (_) {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    // Satu baris setinggi 18, jadi lebih dari itu berarti turun baris.
    expect(
      tester.getSize(find.text('Hapus juga file di galeri HP')).height,
      greaterThan(18),
    );
  });
}
