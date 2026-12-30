import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/app/app_shell.dart';
import 'package:geo_metric/core/database/app_database.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/providers/database_provider.dart';
import 'package:geo_metric/core/providers/infrastructure_providers.dart';
import 'package:geo_metric/core/theme/app_theme.dart';
import 'package:geo_metric/features/parcel/data/repositories/drift_parcel_repository.dart';
import 'package:geo_metric/features/parcel/presentation/providers/parcel_draft_provider.dart';
import 'package:geo_metric/features/parcel/presentation/providers/parcel_providers.dart';

import '../core/database/test_database.dart';
import '../core/platform/location/fake_location_source.dart';
import '../core/platform/photo_storage/memory_photo_storage.dart';
import '../features/home/fake_tiles.dart';
import '../features/parcel/fake_parcel_repository.dart';
import '../shared/widgets/widget_tester_helper.dart';

// Aplikasi utuh dengan SQLite di memori, tanpa jaringan dan tanpa GPS.
class SavedParcelShell {
  SavedParcelShell(this.tester) {
    useNewDatabase();
  }

  // Mengganti database, seperti yang terjadi saat aplikasi membukanya ulang.
  void useNewDatabase() {
    database = openMemoryDatabase();
    repository = ControlledParcelRepository(
      DriftParcelRepository(
        database,
        clock: () => DateTime(2026, 12, 28, 14, 30),
      ),
    );
  }

  final WidgetTester tester;
  late AppDatabase database;
  late ControlledParcelRepository repository;

  // Banyaknya permintaan membuka ulang database.
  var opened = 0;

  Future<void> open({
    Size size = const Size(390, 844),
    double textScale = 1,
    bool reduceMotion = false,
    EdgeInsets safe = EdgeInsets.zero,
  }) async {
    tester.setScreen(size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationSourceProvider.overrideWithValue(FakeLocationSource()),
          photoStorageProvider.overrideWithValue(MemoryPhotoStorage()),
          appDatabaseProvider.overrideWith((ref) {
            opened++;
            return database;
          }),
          parcelRepositoryProvider.overrideWith((ref) {
            ref.watch(appDatabaseProvider);
            return repository;
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, page) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reduceMotion,
              padding: safe,
              viewPadding: safe,
            ),
            child: page!,
          ),
          home: AppShell(
            createTiles: () => FakeTiles((_) => TileResult.loaded),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Membuka tab dari navigasi bawah.
  Future<void> openTab(String label) async {
    await tester.tap(find.bySemanticsLabel(label));
    await tester.pumpAndSettle();
  }

  // Membuka daftar bidang di Riwayat.
  Future<void> openParcelHistory() async {
    await openTab('Riwayat');
    await tapText('Bidang');
  }

  // Menekan tulisan, digulir dulu jika perlu.
  Future<void> tapText(String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  // Menggambar bidang sampai tahap tinjauan.
  Future<void> drawAndReview(List<GeographicCoordinate> vertices) async {
    await tapText('Buat Bidang');
    await tapText('Gambar Manual');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AppShell, skipOffstage: false)),
    );
    final drafts = container.read(parcelDraftProvider.notifier);
    vertices.forEach(drafts.add);
    await tester.pumpAndSettle();
    await tapText('Selesai');
  }

  // Tiru tombol kembali HP.
  Future<void> goBack() async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  // Kamera peta yang sedang terlihat.
  MapCamera get camera =>
      tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!.camera;
}
