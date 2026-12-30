import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/features/geotag/presentation/widgets/photo_pin.dart';
import 'package:geo_metric/features/parcel/presentation/pages/parcel_detail_page.dart';
import 'package:geo_metric/features/report/presentation/pages/report_page.dart';

import '../../shared/widgets/widget_tester_helper.dart';
import '../geotag/photo_shell.dart';
import '../geotag/sample_photos.dart';
import '../home/fake_tiles.dart';
import 'digitize_shell.dart';
import 'grid_fixture.dart';
import 'photo_corners.dart';

void main() {
  setUpAll(() async {
    await FakeTiles.prepare();
    await loadAppFont();
  });

  testWidgets(
    'bidang dari titik campuran menyebut estimasinya sampai laporan',
    (tester) async {
      final shell = PhotoShell(tester);
      for (final (index, position) in photoCorners.indexed) {
        final fix = deviceFix(
          latitude: position.latitude,
          longitude: position.longitude,
        );
        // Titik 1 estimasi, sisanya GPS langsung.
        await shell.repository.save(
          index == 0 ? newEstimate(1, fix: fix) : newPhoto(index + 1, fix: fix),
          sampleImage,
        );
      }
      await shell.open();
      await shell.tapText('Buat Bidang');
      await shell.tapText('Dari Titik Foto');
      // Bentuk penandanya berbeda, dan pembaca layar ikut menyebutkannya.
      expect(
        tester
            .widgetList<PhotoPin>(find.byType(PhotoPin))
            .where((pin) => pin.isEstimate),
        hasLength(1),
      );
      expect(
        find.bySemanticsLabel(
          RegExp(r'^Titik foto 1 \(nomor 1\).*estimasi objek'),
        ),
        findsWidgets,
      );
      for (var number = 1; number <= 4; number++) {
        await tester.tap(
          find.bySemanticsLabel(RegExp('^Titik foto $number \\(nomor')).first,
        );
        await tester.pumpAndSettle();
      }
      await shell.tapText('Selesai');
      expect(find.text('4 titik foto, 1 estimasi objek'), findsOneWidget);
      await shell.tapText('Simpan bidang');
      await tester.enterText(find.byType(EditableText).first, 'Kebun Campuran');
      await shell.tapText('Simpan bidang');
      expect(find.byType(ParcelDetailPage), findsOneWidget);
      expect(find.text('4 titik foto, 1 estimasi objek'), findsOneWidget);
      expect(find.textContaining('1 titik adalah estimasi'), findsOneWidget);
      // Foto asalnya dihapus: keterangan estimasinya tetap ada.
      await shell.repository.delete(photoId(1));
      await tester.pumpAndSettle();
      expect(find.text('Estimasi posisi objek'), findsOneWidget);
      await shell.tapText('Lihat laporan');
      expect(find.byType(ReportPage), findsOneWidget);
      expect(
        find.textContaining('estimasi objek, bukan hasil GPS'),
        findsOneWidget,
      );
    },
  );

  testWidgets('menempelkan sudut ke titik estimasi memberi keterangan', (
    tester,
  ) async {
    final page = DigitizeShell(tester);
    final target = grid(100, 80);
    await page.shell.repository.save(
      newEstimate(
        1,
        fix: deviceFix(latitude: target.latitude, longitude: target.longitude),
      ),
      sampleImage,
    );
    await page.open(const []);
    await page.draw();
    await page.openSnap(3);
    await tester.tap(page.pin(1));
    await tester.pumpAndSettle();
    expect(find.textContaining('Estimasi posisi objek'), findsOneWidget);
    await page.shell.tapText('Gunakan koordinat foto');
    // Letak yang disalin adalah objek, bukan HP.
    expect(page.draft.estimateCount, 1);
    expect(page.draft.committed[2].position, isNot(target));
  });
}
