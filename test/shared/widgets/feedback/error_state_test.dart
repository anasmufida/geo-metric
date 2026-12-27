import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/feedback/error_state.dart';
import 'package:geo_metric/shared/widgets/icons/app_icon.dart';
import 'package:geo_metric/shared/widgets/feedback/status_banner.dart';

import '../widget_tester_helper.dart';

// Tempat semua tes dijalankan.
void main() {
  // Tes isi, ikon, dan aksi.
  testWidgets('menampilkan pesan dan menjalankan coba lagi', (tester) async {
    final taps = <String>[];
    await tester.show(
      ErrorState(
        title: 'Tidak ada koneksi',
        description: 'Peta dasar membutuhkan internet.',
        primaryAction: AppButton(
          label: 'Coba lagi',
          onPressed: () => taps.add('ulang'),
        ),
        secondaryAction: AppButton(
          label: 'Buka Riwayat',
          variant: AppButtonVariant.text,
          onPressed: () => taps.add('riwayat'),
        ),
        child: const StatusBanner(
          tone: StatusTone.warning,
          message: 'Foto lokal tetap dapat dibuka.',
        ),
      ),
    );
    final icon = tester.widget<AppIcon>(find.byType(AppIcon).first);
    expect(icon.icon, AppIcons.dangerCircleLinear);
    expect(icon.color, AppColors.error);
    expect(find.byType(StatusBanner), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.tap(find.text('Buka Riwayat'));
    expect(taps, ['ulang', 'riwayat']);
    await tester.pumpAndSettle();
  });

  // Tes pembaca layar.
  testWidgets('kesalahan langsung diumumkan', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.show(
      const ErrorState(title: 'Gagal memuat', description: 'Coba lagi nanti.'),
    );
    expect(
      tester.getSemantics(find.text('Gagal memuat')),
      isSemantics(label: 'Gagal memuat\nCoba lagi nanti.', isLiveRegion: true),
    );
    // Tanpa aksi, tidak ada tombol kosong.
    expect(find.byType(AppButton), findsNothing);
    semantics.dispose();
  });
}
