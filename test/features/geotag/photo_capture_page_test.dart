import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/platform/camera/camera_failure.dart';
import 'package:geo_metric/core/platform/location/location_failure.dart';
import 'package:geo_metric/core/platform/location/location_source.dart';
import 'package:geo_metric/features/geotag/domain/models/device_fix.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_failure.dart';
import 'package:geo_metric/features/geotag/presentation/pages/photo_capture_page.dart';
import 'package:geo_metric/features/geotag/presentation/providers/photo_capture_state.dart';
import 'package:geo_metric/features/geotag/presentation/widgets/photo_pin.dart';
import 'package:geo_metric/features/geotag/presentation/widgets/photo_tile.dart';
import 'package:geo_metric/features/geotag/presentation/widgets/shutter_button.dart';
import 'package:geo_metric/features/parcel/presentation/pages/photo_polygon_page.dart';

import '../../core/database/test_database.dart';
import '../../shared/widgets/widget_tester_helper.dart';
import '../home/fake_tiles.dart';
import 'photo_shell.dart';

void main() {
  setUpAll(() async {
    await FakeTiles.prepare();
    await loadAppFont();
  });

  Future<PhotoShell> openCamera(
    WidgetTester tester, {
    void Function(PhotoShell shell)? prepare,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    final shell = PhotoShell(tester);
    prepare?.call(shell);
    await shell.open(size: size, textScale: textScale);
    await shell.openCamera();
    return shell;
  }

  testWidgets('kamera dan GPS baru menyala setelah mode dipilih', (
    tester,
  ) async {
    final shell = PhotoShell(tester);
    await shell.open();
    await shell.tapText('Foto Geotag');
    expect(shell.camera.opens, 0);
    expect(shell.location.calls, isEmpty);
    // Estimasi Objek disebut belum teruji sebelum dipilih.
    expect(find.textContaining('Eksperimental'), findsOneWidget);
    await shell.tapText('Posisi Saya (GPS)');
    expect(find.byType(PhotoCapturePage), findsOneWidget);
    expect(shell.camera.active, 1);
    expect(shell.location.isWatching, isTrue);
    // Foto GPS langsung tidak pernah menyalakan sensor arah.
    expect(shell.sensor.calls, isEmpty);
    await shell.goBack();
    expect(shell.camera.active, 0);
    expect(shell.location.isWatching, isFalse);
  });

  testWidgets('foto tersimpan dengan posisi saat tombol ditekan', (
    tester,
  ) async {
    final shell = await openCamera(tester);
    shell.location.send(shell.fix(latitude: -7.71, longitude: 110.36));
    await tester.pump();
    final gate = shell.camera.captureGate = Completer<void>();
    await tester.tap(find.byType(ShutterButton));
    await tester.pump();
    // Posisi baru selama memotret tidak mengubah posisi yang dikunci.
    shell.location.send(shell.fix(latitude: -7.9, longitude: 110.9));
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();
    final photo = (await shell.photos()).single;
    expect(photo.position.latitude, -7.71);
    expect(photo.fixSource, FixSource.stream);
    expect(find.text('1 foto tersimpan'), findsOneWidget);
    // Tulisan di foto berasal dari data yang sama.
    final lines = [for (final line in shell.stamper.stamps.single) line.text];
    expect(lines.first, 'GPS langsung   ± 3 m');
    expect(lines[1], '-7.710000, 110.360000');
    expect(lines[2], startsWith('TM-3 49.1   E '));
    expect(shell.camera.discarded, ['sementara-1.jpg']);
  });

  testWidgets('tekanan berulang hanya mengambil satu foto', (tester) async {
    final shell = await openCamera(tester);
    final gate = shell.camera.captureGate = Completer<void>();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(ShutterButton));
    }
    await tester.pump();
    expect(shell.canShoot, isFalse);
    // Layar tidak bisa ditinggalkan selama foto dikerjakan.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(PhotoCapturePage), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(shell.camera.captures, 1);
    expect(await count(shell.database, 'photo_points'), 1);
  });

  testWidgets('hitungan naik hanya setelah tersimpan', (tester) async {
    final shell = await openCamera(tester);
    final gate = shell.repository.saveGate = Completer<void>();
    await tester.tap(find.byType(ShutterButton));
    await tester.pump();
    await tester.pump();
    expect(shell.capture.step, CaptureStep.saving);
    expect(find.textContaining(RegExp(r'\d foto tersimpan')), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('1 foto tersimpan'), findsOneWidget);
  });

  testWidgets('foto berurutan menjadi titik terpisah', (tester) async {
    final shell = await openCamera(tester);
    for (var i = 0; i < 5; i++) {
      shell.location.send(shell.fix(latitude: -7.7 - i / 1000));
      await tester.pump();
      await shell.shoot();
    }
    expect(find.text('5 foto tersimpan'), findsOneWidget);
    // Kamera tidak dibuka ulang di antara foto.
    expect(shell.camera.opens, 1);
    final photos = await shell.photos();
    expect(photos.map((photo) => photo.id).toSet(), hasLength(5));
    expect(photos.map((photo) => photo.fileName).toSet(), hasLength(5));
    expect(photos.map((photo) => photo.position).toSet(), hasLength(5));
  });

  testWidgets('foto kedua gagal, lalu berhasil dicoba lagi', (tester) async {
    final shell = await openCamera(tester);
    await shell.shoot();
    shell.repository.saveFailure = PhotoFailure.storageFull;
    await shell.shoot();
    expect(find.textContaining('Penyimpanan HP penuh'), findsOneWidget);
    expect(find.text('1 foto tersimpan'), findsOneWidget);
    expect(shell.canShoot, isFalse);
    shell.repository.saveFailure = null;
    await shell.tapText('Coba lagi');
    expect(find.text('2 foto tersimpan'), findsOneWidget);
    // Percobaan ulang memakai foto yang sama, bukan jepretan baru.
    expect(shell.camera.captures, 2);
    final ids = shell.repository.attempts.map((photo) => photo.id).toList();
    expect(ids[1], ids[2]);
    expect(await count(shell.database, 'photo_points'), 2);
  });

  testWidgets('foto gagal ditanyakan sebelum layar ditutup', (tester) async {
    final shell = await openCamera(tester);
    await shell.shoot();
    shell.repository.saveFailure = PhotoFailure.storageUnavailable;
    await shell.shoot();
    await shell.goBack();
    expect(find.text('Buang foto ini?'), findsOneWidget);
    await shell.tapText('Batal');
    expect(find.byType(PhotoCapturePage), findsOneWidget);
    await shell.goBack();
    await shell.tapText('Buang foto');
    expect(find.byType(PhotoCapturePage), findsNothing);
    // Foto pertama tetap ada dan berkas sementara tidak tertinggal.
    expect(await count(shell.database, 'photo_points'), 1);
    expect(shell.camera.discarded, ['sementara-1.jpg', 'sementara-2.jpg']);
  });

  testWidgets('foto rusak hanya bisa dibuang', (tester) async {
    final shell = await openCamera(
      tester,
      prepare: (shell) => shell.stamper.isBroken = true,
    );
    await shell.shoot();
    expect(find.textContaining('tidak bisa diolah'), findsOneWidget);
    expect(find.text('Coba lagi'), findsNothing);
    await shell.tapText('Buang foto');
    expect(shell.canShoot, isTrue);
    expect(await count(shell.database, 'photo_points'), 0);
  });

  testWidgets('kamera gagal memotret, lalu bisa dipakai lagi', (tester) async {
    final shell = await openCamera(tester);
    shell.camera.captureFailure = CameraFailure.capture;
    await shell.shoot();
    expect(find.text('Foto gagal diambil. Coba lagi.'), findsOneWidget);
    shell.camera.captureFailure = null;
    await shell.shoot();
    expect(find.text('1 foto tersimpan'), findsOneWidget);
    expect(find.text('Foto gagal diambil. Coba lagi.'), findsNothing);
  });

  group('GPS', () {
    testWidgets('tanpa posisi, rana tidak bisa ditekan', (tester) async {
      final shell = await openCamera(
        tester,
        prepare: (shell) => shell.location.gate = Completer<void>(),
      );
      expect(find.text('Mencari posisi GPS'), findsOneWidget);
      expect(shell.canShoot, isFalse);
      shell.location.send(shell.fix());
      await tester.pump();
      expect(find.text('GPS aktif   ± 3 m'), findsOneWidget);
      expect(shell.canShoot, isTrue);
      await shell.goBack();
    });

    testWidgets('posisi lama tidak dipakai dan diminta ulang', (tester) async {
      final shell = await openCamera(tester);
      expect(shell.canShoot, isTrue);
      final gate = shell.location.gate = Completer<void>();
      final before = shell.location.count('fix');
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Posisi lama   ± 3 m'), findsOneWidget);
      expect(shell.canShoot, isFalse);
      // Permintaan tambahan tidak pernah berjalan dua sekaligus.
      expect(shell.location.count('fix'), before + 1);
      shell.location.result = shell.fix(latitude: -7.8);
      gate.complete();
      await tester.pump();
      await tester.pump();
      expect(shell.canShoot, isTrue);
      await shell.shoot();
      final photo = (await shell.photos()).single;
      expect(photo.position.latitude, -7.8);
      expect(photo.fixSource, FixSource.single);
    });

    testWidgets('posisi simpanan sistem tidak dianggap baru', (tester) async {
      final shell = await openCamera(
        tester,
        prepare: (shell) =>
            shell.location.result = shell.fix(age: const Duration(minutes: 5)),
      );
      expect(find.text('Posisi lama   ± 3 m'), findsOneWidget);
      expect(shell.canShoot, isFalse);
    });

    testWidgets('titik 0,0 dan posisi tanpa akurasi ditolak', (tester) async {
      final shell = await openCamera(
        tester,
        prepare: (shell) =>
            shell.location.result = shell.fix(latitude: 0, longitude: 0),
      );
      expect(shell.canShoot, isFalse);
      shell.location.send(shell.fix(accuracy: null));
      await tester.pump();
      expect(shell.canShoot, isFalse);
      expect(find.textContaining('tidak sah'), findsOneWidget);
    });

    testWidgets('akurasi buruk diperingatkan tetapi tidak dilarang', (
      tester,
    ) async {
      final shell = await openCamera(
        tester,
        prepare: (shell) => shell.location.result = shell.fix(accuracy: 24),
      );
      expect(find.textContaining('Akurasi ± 24 m'), findsOneWidget);
      await shell.shoot();
      expect(find.text('1 foto tersimpan'), findsOneWidget);
    });

    testWidgets('lokasi perkiraan mengantar ke pengaturan', (tester) async {
      final shell = await openCamera(
        tester,
        prepare: (shell) => shell.location.approximate = true,
      );
      expect(find.textContaining('Lokasi perkiraan'), findsOneWidget);
      expect(shell.canShoot, isFalse);
      await tester.tap(find.textContaining('Aktifkan lokasi akurat'));
      await tester.pump();
      expect(shell.location.count('app settings'), 1);
    });

    testWidgets('izin lokasi ditolak tidak meminta berulang', (tester) async {
      final shell = await openCamera(
        tester,
        prepare: (shell) => shell.location
          ..access = LocationAccess.denied
          ..answer = LocationAccess.denied,
      );
      expect(find.textContaining('Izin lokasi ditolak'), findsOneWidget);
      expect(shell.location.count('request'), 1);
      await shell.hide();
      await shell.show();
      // Kembali ke aplikasi hanya memeriksa, tanpa dialog baru.
      expect(shell.location.count('request'), 1);
      shell.location.answer = LocationAccess.granted;
      await tester.tap(find.textContaining('Izin lokasi ditolak'));
      await tester.pumpAndSettle();
      expect(shell.canShoot, isTrue);
    });

    testWidgets('lokasi HP mati membuka pengaturan lokasi', (tester) async {
      final shell = await openCamera(
        tester,
        prepare: (shell) => shell.location.serviceOn = false,
      );
      await tester.tap(find.textContaining('Lokasi HP mati'));
      await tester.pump();
      expect(shell.location.count('location settings'), 1);
      shell.location.serviceOn = true;
      await shell.hide();
      await shell.show();
      await tester.pump();
      expect(shell.canShoot, isTrue);
    });

    testWidgets('waktu habis ditampilkan, tetapi aliran tetap jalan', (
      tester,
    ) async {
      final shell = await openCamera(
        tester,
        prepare: (shell) => shell.location.result = LocationFailure.timeout,
      );
      expect(find.textContaining('Posisi belum ditemukan'), findsOneWidget);
      shell.location.send(shell.fix());
      await tester.pump();
      expect(find.textContaining('Posisi belum ditemukan'), findsNothing);
      expect(shell.canShoot, isTrue);
    });
  });

  group('kamera', () {
    testWidgets('izin ditolak menawarkan pengaturan dan Riwayat', (
      tester,
    ) async {
      final shell = await openCamera(
        tester,
        prepare: (shell) => shell.camera.openFailure = CameraFailure.denied,
      );
      expect(find.text('Akses kamera ditolak'), findsOneWidget);
      // Kembali tanpa ke pengaturan tidak memunculkan dialog lagi.
      await shell.hide();
      await shell.show();
      expect(shell.camera.opens, 1);
      await tester.tap(find.text('Buka pengaturan'));
      await tester.pump();
      expect(shell.location.count('app settings'), 1);
      shell.camera.openFailure = null;
      await shell.hide();
      await shell.show();
      expect(shell.camera.active, 1);
      expect(find.byType(ShutterButton), findsOneWidget);
      await shell.goBack();
    });

    testWidgets('perangkat tanpa kamera tetap bisa membuka Riwayat', (
      tester,
    ) async {
      final shell = await openCamera(
        tester,
        prepare: (shell) =>
            shell.camera.openFailure = CameraFailure.unavailable,
      );
      expect(find.text('Kamera tidak ditemukan'), findsOneWidget);
      // GPS tidak menyala tanpa kamera.
      expect(shell.location.isWatching, isFalse);
      await shell.tapText('Lihat titik foto');
      expect(find.byType(PhotoCapturePage), findsNothing);
      expect(find.text('Belum ada titik foto'), findsOneWidget);
    });

    testWidgets('kamera direbut aplikasi lain bisa dibuka lagi', (
      tester,
    ) async {
      final shell = await openCamera(tester);
      shell.camera.sessions.single.interrupt();
      await tester.pumpAndSettle();
      expect(find.text('Kamera terputus'), findsOneWidget);
      expect(shell.camera.active, 0);
      await shell.tapText('Coba lagi');
      expect(shell.camera.active, 1);
    });

    testWidgets('kamera dan GPS mati di belakang layar', (tester) async {
      final shell = await openCamera(tester);
      await shell.hide();
      expect(shell.camera.active, 0);
      expect(shell.location.isWatching, isFalse);
      await shell.show();
      expect(shell.camera.active, 1);
      expect(shell.location.isWatching, isTrue);
      // Hanya satu kamera yang pernah menyala bersamaan.
      expect(shell.camera.sessions, hasLength(2));
    });

    testWidgets('layar ditutup saat kamera masih menyala', (tester) async {
      final shell = PhotoShell(tester);
      final gate = shell.camera.openGate = Completer<void>();
      await shell.open();
      await shell.tapText('Foto Geotag');
      await tester.tap(find.text('Posisi Saya (GPS)'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Menyiapkan kamera'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      gate.complete();
      await tester.pumpAndSettle();
      expect(shell.camera.sessions, hasLength(1));
      expect(shell.camera.active, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('foto yang sedang disimpan selesai di belakang layar', (
      tester,
    ) async {
      final shell = await openCamera(tester);
      final gate = shell.repository.saveGate = Completer<void>();
      await tester.tap(find.byType(ShutterButton));
      await tester.pump();
      await tester.pump();
      await shell.hide();
      gate.complete();
      await tester.pump();
      await shell.show();
      await tester.pumpAndSettle();
      expect(find.text('1 foto tersimpan'), findsOneWidget);
      expect(await count(shell.database, 'photo_points'), 1);
    });
  });

  testWidgets('tiga titik cukup untuk langsung membuat bidang', (tester) async {
    final shell = PhotoShell(tester);
    await shell.open();
    await shell.openCamera();
    const label = 'Buat Bidang dari titik foto';
    for (final longitude in [110.35, 110.351, 110.352]) {
      expect(find.text(label), findsNothing);
      shell.location.send(shell.fix(longitude: longitude));
      await tester.pumpAndSettle();
      await shell.shoot();
    }
    await shell.tapText(label);
    expect(find.byType(PhotoCapturePage), findsNothing);
    expect(find.byType(PhotoPolygonPage), findsOneWidget);
    // Ketiganya sudah terlihat dan belum ada yang dipilih sendiri.
    expect(find.byType(PhotoPin), findsNWidgets(3));
    // Kembali berakhir di Beranda, dan alur lain tetap bisa dibuka.
    await shell.goBack();
    await shell.tapText('Foto Geotag');
    expect(find.text('Posisi Saya (GPS)'), findsOneWidget);
  });

  testWidgets('tombol galeri membuka daftar Titik Foto', (tester) async {
    final shell = await openCamera(tester);
    await shell.shoot();
    await shell.tapLabel('Lihat titik foto');
    expect(find.byType(PhotoCapturePage), findsNothing);
    expect(find.byType(PhotoTile), findsOneWidget);
    expect(shell.camera.active, 0);
  });

  for (final (name, size, scale) in [
    ('HP kecil', const Size(320, 568), 1.0),
    ('huruf dua kali', const Size(390, 844), 2.0),
    ('mendatar', const Size(844, 390), 1.0),
  ]) {
    testWidgets('layar kamera muat di $name', (tester) async {
      final shell = await openCamera(
        tester,
        size: size,
        textScale: scale,
        prepare: (shell) => shell.location.result = shell.fix(accuracy: 24),
      );
      await shell.shoot();
      expect(tester.takeException(), isNull);
      expect(find.byType(ShutterButton).hitTestable(), findsOneWidget);
    });
  }
}
