import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/app/reduced_motion_scope.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/feedback/loading_state.dart';

import '../widget_tester_helper.dart';

// Nilai lingkaran. Null berarti terus berputar.
double? spinnerValue(WidgetTester tester) => tester
    .widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator))
    .value;

// Tempat semua tes dijalankan.
void main() {
  // Tes isi dan aksi.
  testWidgets('lingkaran berputar dan aksinya bisa ditekan', (tester) async {
    var count = 0;
    await tester.show(
      LoadingState(
        title: 'Menunggu posisi GPS',
        description: 'Tetap di tempat terbuka.',
        primaryAction: AppButton(label: 'Batalkan', onPressed: () => count++),
      ),
    );
    expect(spinnerValue(tester), isNull);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.tap(find.text('Batalkan'));
    expect(count, 1);
  });

  // Tes pengaturan kurangi gerakan di kedua sistem.
  testWidgets('lingkaran diam saat gerakan dikurangi', (tester) async {
    await tester.show(const LoadingState(title: 'Memuat'), reduceMotion: true);
    expect(spinnerValue(tester), 0.75);
    await tester.pumpAndSettle();
    tester.enableIosReduceMotion();
    await tester.show(const LoadingState(title: 'Memuat bidang'));
    expect(spinnerValue(tester), 0.75);
  });

  // Tes pengaturan yang berubah saat loading sedang tampil.
  testWidgets('lingkaran ikut berubah saat pengaturan iOS berubah', (
    tester,
  ) async {
    await tester.show(
      const ReducedMotionScope(child: LoadingState(title: 'Memuat')),
    );
    expect(spinnerValue(tester), isNull);
    tester.enableIosReduceMotion();
    await tester.pump();
    expect(spinnerValue(tester), 0.75);
    expect(tester.hasRunningAnimations, isFalse);
  });

  // Tes pembaca layar dan huruf besar.
  testWidgets('hanya pesannya yang dibacakan', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.show(
      const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(2)),
        child: SizedBox(width: 288, child: LoadingState(title: 'Memuat data')),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSemantics(find.text('Memuat data')),
      isSemantics(label: 'Memuat data', isLiveRegion: true, value: ''),
    );
    semantics.dispose();
  });
}
