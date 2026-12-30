import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/app/app_shell.dart';
import 'package:geo_metric/core/database/app_database.dart';
import 'package:geo_metric/core/platform/location/location_fix.dart';
import 'package:geo_metric/core/platform/orientation/orientation_sample.dart';
import 'package:geo_metric/core/providers/database_provider.dart';
import 'package:geo_metric/core/providers/infrastructure_providers.dart';
import 'package:geo_metric/core/theme/app_theme.dart';
import 'package:geo_metric/features/geotag/data/repositories/stored_photo_repository.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_failure.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_point.dart';
import 'package:geo_metric/features/geotag/presentation/providers/geotag_clock.dart';
import 'package:geo_metric/features/geotag/presentation/providers/photo_capture_provider.dart';
import 'package:geo_metric/features/geotag/presentation/providers/photo_capture_state.dart';
import 'package:geo_metric/features/geotag/presentation/providers/photo_providers.dart';
import 'package:geo_metric/features/geotag/presentation/widgets/shutter_button.dart';

import '../../core/database/test_database.dart';
import '../../core/platform/camera/fake_camera_source.dart';
import '../../core/platform/location/fake_location_source.dart';
import '../../core/platform/orientation/fake_orientation_source.dart';
import '../../core/platform/photo_image/fake_photo_stamper.dart';
import '../../core/platform/photo_storage/memory_photo_storage.dart';
import '../../shared/widgets/widget_tester_helper.dart';
import '../home/fake_tiles.dart';
import 'fake_photo_repository.dart';

// Aplikasi utuh dengan kamera, GPS, dan berkas tiruan.
// Databasenya SQLite sungguhan di memori.
class PhotoShell {
  PhotoShell(this.tester) {
    storage.clock = now;
    camera.clock = now;
    repository = ControlledPhotoRepository(
      StoredPhotoRepository(database, storage, clock: now),
    );
    location.result = fix();
  }

  final WidgetTester tester;
  final AppDatabase database = openMemoryDatabase();
  final storage = MemoryPhotoStorage();
  final camera = FakeCameraSource();
  final location = FakeLocationSource();
  final sensor = FakeOrientationSource();
  final stamper = FakePhotoStamper();
  late final ControlledPhotoRepository repository;

  // Jam tes, hanya maju lewat pump.
  DateTime now() => tester.binding.clock.now();

  // Posisi buatan dengan waktu ukur menurut jam tes.
  LocationFix fix({
    double latitude = -7.7,
    double longitude = 110.35,
    double? accuracy = 3,
    Duration age = Duration.zero,
  }) => LocationFix(
    latitude: latitude,
    longitude: longitude,
    accuracy: accuracy,
    timestamp: now().subtract(age),
  );

  Future<void> open({
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.setScreen(size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          cameraSourceProvider.overrideWithValue(camera),
          locationSourceProvider.overrideWithValue(location),
          orientationSourceProvider.overrideWithValue(sensor),
          photoStamperProvider.overrideWithValue(stamper),
          photoRepositoryProvider.overrideWithValue(repository),
          geotagClockProvider.overrideWithValue(now),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, page) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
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

  // Membuka kamera dari Beranda lewat pilihan Posisi Saya.
  Future<void> openCamera() async {
    await tapText('Foto Geotag');
    await tapText('Posisi Saya (GPS)');
  }

  // Membuka kamera lewat pilihan Estimasi Objek. Layarnya terus berubah
  // mengikuti sensor, jadi waktunya dimajukan sendiri.
  Future<void> openAim() async {
    await tapText('Foto Geotag');
    await tester.ensureVisible(find.text('Estimasi Objek').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Estimasi Objek').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }

  // Mengirim bacaan buatan setiap 50 milidetik.
  Future<void> aim({
    double heading = 90,
    double depression = 30,
    OrientationAccuracy accuracy = OrientationAccuracy.high,
    bool isValid = true,
    int count = 24,
  }) async {
    // GPS ikut hidup, supaya yang diuji hanya sensornya.
    location.result = fix();
    if (location.isWatching) location.send(fix());
    for (var i = 0; i < count; i++) {
      sensor.send(
        sampleAim(
          now(),
          heading: heading,
          depression: depression,
          accuracy: accuracy,
          isValid: isValid,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  // Foto tersimpan. Database baru menjawab setelah jam tes berjalan.
  Future<List<PhotoPoint>> photos() async {
    List<PhotoPoint>? found;
    final reading = repository.watchAll().listen((value) => found = value);
    await tester.pump();
    await tester.pump();
    unawaited(reading.cancel());
    await tester.pump();
    return found!;
  }

  // Membuat pembacaan daftar foto gagal. Beranda menahan daftarnya,
  // jadi pembacaan ulang harus dipicu.
  void failReading(PhotoFailure failure) {
    repository.readFailure = failure;
    ProviderScope.containerOf(
      tester.element(find.byType(AppShell, skipOffstage: false)),
    ).invalidate(photoPointsProvider);
  }

  Future<void> tapText(String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> tapLabel(String label) async {
    await tester.tap(find.bySemanticsLabel(label).last);
    await tester.pumpAndSettle();
  }

  // Menekan rana dan menunggu semuanya selesai.
  Future<void> shoot() async {
    await tester.tap(find.byType(ShutterButton));
    await tester.pumpAndSettle();
  }

  // Tanda rana bisa ditekan.
  bool get canShoot =>
      tester.widget<ShutterButton>(find.byType(ShutterButton)).onPressed !=
      null;

  // Keadaan kamera yang sedang tampil.
  PhotoCaptureState get capture => ProviderScope.containerOf(
    tester.element(find.byType(ShutterButton)),
  ).read(photoCaptureProvider);

  Future<void> goBack() async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  // Tiru aplikasi masuk ke belakang layar dan kembali.
  Future<void> hide() => _lifecycle([
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]);
  Future<void> show() => _lifecycle([
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]);
  Future<void> _lifecycle(List<AppLifecycleState> states) async {
    states.forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }
}
