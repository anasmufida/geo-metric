import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/features/history/presentation/pages/history_page.dart';
import 'package:geo_metric/features/map/presentation/pages/map_page.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_failure.dart';
import 'package:geo_metric/shared/widgets/cards/app_list_tile.dart';
import 'package:geo_metric/shared/widgets/feedback/error_state.dart';
import 'package:geo_metric/shared/widgets/feedback/loading_state.dart';
import 'package:geo_metric/shared/widgets/navigation/floating_nav_bar.dart';

import '../../app/saved_parcel_shell.dart';
import '../../shared/widgets/widget_tester_helper.dart';
import '../home/fake_tiles.dart';
import '../parcel/saved_parcels.dart';

void main() {
  setUpAll(() async {
    await FakeTiles.prepare();
    await loadAppFont();
  });

  Future<SavedParcelShell> openHistory(
    WidgetTester tester, {
    int parcels = 0,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    final shell = SavedParcelShell(tester);
    for (var i = 0; i < parcels; i++) {
      await shell.repository.save(
        newParcel(id: '$i'.padLeft(3, '0'), name: 'Bidang $i'),
      );
    }
    await shell.open(size: size, textScale: textScale);
    await shell.openParcelHistory();
    return shell;
  }

  testWidgets('tab baru dibuat saat dibuka, database dibuka sekali', (
    tester,
  ) async {
    final shell = SavedParcelShell(tester);
    await shell.open();
    expect(find.byType(HistoryPage, skipOffstage: false), findsNothing);
    // Beranda sudah membaca data tersimpan untuk petanya.
    expect(shell.opened, 1);
    await shell.openTab('Riwayat');
    expect(find.byType(HistoryPage), findsOneWidget);
    expect(shell.opened, 1);
    await shell.openTab('Beranda');
    await shell.openTab('Riwayat');
    // Berpindah tab tidak membuka database lagi.
    expect(shell.opened, 1);
  });

  testWidgets('daftar kosong mengantar ke Peta', (tester) async {
    await openHistory(tester);
    expect(find.text('Belum ada bidang'), findsOneWidget);
    await tester.tap(find.text('Buka peta'));
    await tester.pumpAndSettle();
    expect(find.byType(MapPage), findsOneWidget);
  });

  testWidgets('Titik Foto tidak menampilkan data palsu', (tester) async {
    await openHistory(tester, parcels: 2);
    await tester.tap(find.text('Titik Foto'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada titik foto'), findsOneWidget);
    expect(find.text('Ambil Foto Geotag'), findsOneWidget);
    expect(find.byType(AppListTile), findsNothing);
    expect(find.byType(Image), findsNothing);
    await tester.tap(find.text('Bidang'));
    await tester.pumpAndSettle();
    expect(find.byType(AppListTile), findsNWidgets(2));
  });

  testWidgets('baris berisi ukuran, cara, dan waktu dari database', (
    tester,
  ) async {
    await openHistory(tester, parcels: 1);
    expect(find.text('Bidang 0'), findsOneWidget);
    expect(find.text('0,96 ha  ·  400 m  ·  4 titik'), findsOneWidget);
    expect(find.text('Gambar Manual  ·  28 Des 2026, 14.30'), findsOneWidget);
    // Daftar tidak membuat peta untuk setiap baris.
    expect(find.byType(FlutterMap), findsNothing);
  });

  testWidgets('daftar berubah sendiri saat data berubah', (tester) async {
    final shell = await openHistory(tester, parcels: 1);
    await shell.repository.save(newParcel(id: 'baru', name: 'Baru'));
    await tester.pumpAndSettle();
    expect(find.byType(AppListTile), findsNWidgets(2));
    await shell.repository.rename('baru', 'Diganti');
    await tester.pumpAndSettle();
    expect(find.text('Diganti'), findsOneWidget);
    await shell.repository.delete('000');
    await tester.pumpAndSettle();
    expect(find.byType(AppListTile), findsOneWidget);
  });

  testWidgets('daftar panjang hanya menyusun baris yang terlihat', (
    tester,
  ) async {
    await openHistory(tester, parcels: 200);
    expect(tester.widgetList(find.byType(AppListTile)).length, lessThan(20));
    await tester.scrollUntilVisible(
      find.text('Bidang 0'),
      3000,
      scrollable: find.byType(Scrollable).last,
      maxScrolls: 60,
    );
    await tester.pumpAndSettle();
    // Baris terakhir berhenti di atas navigasi bawah.
    final capsule = tester.getRect(find.bySemanticsLabel('Beranda'));
    expect(
      tester.getRect(find.byType(AppListTile).last).bottom,
      lessThanOrEqualTo(capsule.top),
    );
  });

  testWidgets('kegagalan membaca bisa diulang, juga terlihat di Peta', (
    tester,
  ) async {
    final shell = SavedParcelShell(tester);
    shell.repository.readFailure = ParcelFailure.storageUnavailable;
    await shell.open();
    await shell.openTab('Peta');
    expect(find.text('Bidang tersimpan belum bisa dibaca'), findsOneWidget);
    await tester.tap(find.text('Bidang tersimpan belum bisa dibaca'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.textContaining('tidak bisa dibuka'), findsOneWidget);
    shell.useNewDatabase();
    await shell.repository.save(newParcel());
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Kebun Sleman'), findsOneWidget);
    expect(shell.opened, 2);
  });

  testWidgets('selama membaca tampil keadaan memuat', (tester) async {
    final shell = SavedParcelShell(tester);
    await shell.open();
    await shell.openTab('Riwayat');
    // Daftar ringkas bidang baru dibaca saat kategorinya dibuka.
    await tester.tap(find.text('Bidang'));
    await tester.pump();
    expect(find.byType(LoadingState), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(LoadingState), findsNothing);
  });

  for (final (size, scale) in const [
    (Size(320, 568), 1.0),
    (Size(320, 568), 2.0),
    (Size(390, 844), 2.0),
    (Size(844, 390), 1.0),
  ]) {
    testWidgets('muat di $size teks $scale kali', (tester) async {
      final shell = await openHistory(tester, size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      await shell.repository.save(newParcel());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(FloatingNavBar), findsOneWidget);
    });
  }
}
