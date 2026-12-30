import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/map/map_config.dart';
import 'package:geo_metric/features/home/presentation/pages/home_page.dart';
import 'package:geo_metric/features/parcel/presentation/pages/parcel_detail_page.dart';
import 'package:latlong2/latlong.dart';

import '../features/home/fake_tiles.dart';
import '../features/parcel/saved_parcels.dart';
import '../shared/widgets/widget_tester_helper.dart';
import 'saved_parcel_shell.dart';

void main() {
  setUpAll(() async {
    await FakeTiles.prepare();
    await loadAppFont();
  });

  testWidgets('Beranda kosong tetap di pusat awal', (tester) async {
    final shell = SavedParcelShell(tester);
    await shell.open();
    expect(shell.camera.center, MapConfig.initialCenter);
  });

  testWidgets('Beranda menampilkan bidang dan membukanya', (tester) async {
    final shell = SavedParcelShell(tester);
    final parcel = newParcel();
    await shell.repository.save(parcel);
    await shell.open();
    // Semua sudutnya terlihat tanpa peta digeser.
    for (final vertex in parcel.vertices) {
      expect(
        shell.camera.visibleBounds.contains(
          LatLng(vertex.latitude, vertex.longitude),
        ),
        isTrue,
      );
    }
    await tester.tap(find.textContaining('${parcel.name}  ·  '));
    await tester.pumpAndSettle();
    expect(find.byType(ParcelDetailPage), findsOneWidget);
  });

  testWidgets('peta yang sudah digeser tidak dipindahkan', (tester) async {
    final shell = SavedParcelShell(tester);
    await shell.open();
    await tester.drag(
      find.descendant(
        of: find.byType(HomePage),
        matching: find.byType(FlutterMap),
      ),
      const Offset(60, 60),
    );
    await tester.pumpAndSettle();
    final center = shell.camera.center;
    expect(center, isNot(MapConfig.initialCenter));
    await shell.repository.save(newParcel());
    await tester.pumpAndSettle();
    expect(find.byType(PolygonLayer), findsOneWidget);
    expect(shell.camera.center, center);
  });
}
