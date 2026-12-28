import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/cards/app_card.dart';
import 'package:geo_metric/shared/widgets/feedback/empty_state.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';

import '../widget_tester_helper.dart';

// Tempat semua tes dijalankan.
void main() {
  // Tes isi dan aksi.
  testWidgets('menampilkan pesan dan menjalankan kedua aksi', (tester) async {
    final taps = <String>[];
    await tester.show(
      EmptyState(
        icon: AppIcons.cameraLinear,
        title: 'Belum ada titik foto',
        description: 'Ambil foto untuk mulai.',
        primaryAction: AppButton(
          label: 'Ambil foto',
          onPressed: () => taps.add('foto'),
        ),
        secondaryAction: AppButton(
          label: 'Buka peta',
          variant: AppButtonVariant.text,
          onPressed: () => taps.add('peta'),
        ),
      ),
    );
    expect(find.text('Belum ada titik foto'), findsOneWidget);
    expect(
      tester.widget<AppIcon>(find.byType(AppIcon)).color,
      AppColors.accent,
    );
    await tester.tap(find.text('Ambil foto'));
    await tester.tap(find.text('Buka peta'));
    expect(taps, ['foto', 'peta']);
    await tester.pumpAndSettle();
  });

  // Tes ukuran dengan gambar.
  testWidgets('ukuran kartu bergambar sesuai rancangan', (tester) async {
    tester.setScreen(const Size(390, 844));
    await tester.show(
      const SizedBox(
        width: 358,
        child: EmptyState(
          image: ColoredBox(key: Key('gambar'), color: Colors.green),
          title: 'Belum ada',
          description: 'Mulai',
        ),
      ),
    );
    expect(
      tester.getSize(find.byKey(const Key('gambar'))),
      const Size(310, 168),
    );
    expect(tester.getSize(find.byType(AppCard)).height, closeTo(271, 0.1));
  });

  // Tes pembaca layar dan huruf besar.
  testWidgets('pesan dibacakan sekaligus dan huruf besar bisa digulir', (
    tester,
  ) async {
    tester.setScreen(const Size(320, 400));
    final semantics = tester.ensureSemantics();
    await tester.show(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: EmptyState(
          title: 'Belum ada bidang yang tersimpan',
          description: 'Pilih titik foto atau gambar batas bidang di peta.',
          primaryAction: AppButton(label: 'Buka peta', onPressed: () {}),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Buka peta').hitTestable(), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Belum ada bidang yang tersimpan')),
      isSemantics(
        label:
            'Belum ada bidang yang tersimpan\n'
            'Pilih titik foto atau gambar batas bidang di peta.',
        // Keadaan kosong bukan hal yang mendesak.
        isLiveRegion: false,
      ),
    );
    semantics.dispose();
  });
}
