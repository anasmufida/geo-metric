import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';
import 'package:geo_metric/shared/widgets/feedback/status_banner.dart';

import '../widget_tester_helper.dart';

// Menghitung perbandingan terang dengan latar putih.
double contrastOnPaper(Color color) => 1.05 / (color.computeLuminance() + 0.05);

// Tempat semua tes dijalankan.
void main() {
  // Tes keempat jenis.
  testWidgets('setiap jenis memakai ikon, warna, dan sebutannya', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final tone in StatusTone.values) {
      await tester.show(StatusBanner(tone: tone, message: 'Pesan'));
      expect(tester.getSize(find.byType(StatusBanner)).height, 40);
      final icon = tester.widget<AppIcon>(find.byType(AppIcon));
      expect((icon.icon, icon.color), (tone.icon, tone.iconColor));
      expect(
        tester.widget<Text>(find.text('Pesan')).style!.color,
        tone.textColor,
      );
      // Jenis dan pesan dibacakan bersama. Masalah langsung diumumkan.
      expect(
        tester.getSemantics(find.text('Pesan')),
        isSemantics(
          label: '${tone.label}: Pesan',
          isLiveRegion: tone == StatusTone.warning || tone == StatusTone.error,
        ),
      );
    }
    // Tidak ada dua jenis dengan ikon yang sama.
    expect(StatusTone.values.map((tone) => tone.icon).toSet(), hasLength(4));
    semantics.dispose();
  });

  // Tes warna cukup jelas.
  test('tulisan dan ikon cukup jelas dibaca', () {
    for (final tone in StatusTone.values) {
      expect(contrastOnPaper(tone.textColor), greaterThanOrEqualTo(4.5));
      expect(contrastOnPaper(tone.iconColor), greaterThanOrEqualTo(3));
    }
    expect(StatusTone.info.iconColor, AppColors.accent);
  });

  // Tes pesan yang bisa ditekan.
  testWidgets('pesan dengan aksi punya panah dan area sentuh cukup', (
    tester,
  ) async {
    var count = 0;
    final semantics = tester.ensureSemantics();
    await tester.show(
      StatusBanner(
        tone: StatusTone.info,
        message: 'Sesuaikan ke titik foto',
        onTap: () => count++,
      ),
    );
    await tester.tap(find.byType(StatusBanner));
    expect(count, 1);
    expect(find.byType(AppIcon), findsNWidgets(2));
    expect(
      tester.getSemantics(find.text('Sesuaikan ke titik foto')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  // Tes pesan panjang dengan huruf besar.
  testWidgets('pesan panjang turun baris', (tester) async {
    await tester.show(
      const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(2)),
        child: SizedBox(
          width: 288,
          child: StatusBanner(
            tone: StatusTone.warning,
            message: 'Survei dan foto lokal tetap dapat dibuka tanpa internet.',
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(StatusBanner)).height, greaterThan(56));
  });
}
