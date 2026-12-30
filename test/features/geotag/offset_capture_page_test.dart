import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/platform/camera/camera_failure.dart';
import 'package:geo_metric/core/platform/orientation/orientation_failure.dart';
import 'package:geo_metric/core/platform/orientation/orientation_sample.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_failure.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_method.dart';
import 'package:geo_metric/features/geotag/presentation/pages/photo_capture_page.dart';
import 'package:geo_metric/features/geotag/presentation/pages/photo_detail_page.dart';
import 'package:geo_metric/features/geotag/presentation/providers/photo_capture_state.dart';
import 'package:geo_metric/features/geotag/presentation/widgets/photo_pin.dart';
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

  // Membuka layar Bidik dengan sensor yang sudah mengirim satu bacaan.
  Future<PhotoShell> openAim(
    WidgetTester tester, {
    void Function(PhotoShell shell)? prepare,
    bool sendsFirst = true,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    final shell = PhotoShell(tester);
    prepare?.call(shell);
    await shell.open(size: size, textScale: textScale);
    await shell.openAim();
    if (sendsFirst) await shell.aim(count: 2);
    return shell;
  }

  // Menekan rana sambil sensor tetap mengirim bacaan.
  Future<void> shoot(PhotoShell shell, {double heading = 90}) async {
    await shell.tester.tap(find.byType(ShutterButton));
    await shell.tester.pump();
    await shell.aim(count: 4, heading: heading);
  }

  // Memeriksa tinggi HP lewat pesannya.
  Future<void> confirmHeight(PhotoShell shell) async {
    await shell.tester.tap(find.textContaining('Ukur dari tanah ke lensa'));
    await shell.tester.pump();
  }

  // Menutup layar supaya tidak ada penghitung waktu yang tertinggal.
  Future<void> leave(PhotoShell shell) async {
    await shell.tester.binding.handlePopRoute();
    await shell.tester.pump();
    await shell.tester.pumpAndSettle();
    expect(shell.sensor.active, 0);
    expect(shell.camera.active, 0);
    expect(shell.location.isWatching, isFalse);
  }

  testWidgets('estimasi tersimpan di letak objek, bukan di letak HP', (
    tester,
  ) async {
    final shell = await openAim(tester);
    expect(find.text('Estimasi Objek'), findsOneWidget);
    // Rana mati sampai bacaan cukup lama tenang.
    expect(shell.canShoot, isFalse);
    expect(find.textContaining('Sensor belum stabil'), findsOneWidget);
    await shell.aim();
    await confirmHeight(shell);
    expect(find.textContaining('Bidikan siap'), findsOneWidget);
    expect(find.textContaining('2,6 m'), findsOneWidget);
    expect(find.textContaining('−30,0°'), findsOneWidget);
    expect(shell.canShoot, isTrue);
    await shoot(shell);
    final photo = (await shell.photos()).single;
    final offset = photo.offset!;
    expect(photo.method, PhotoMethod.offset);
    expect(offset.device.latitude, -7.7);
    expect(offset.device.longitude, 110.35);
    expect(offset.distance, closeTo(2.598076211, 1e-6));
    expect(offset.declination, 0.8);
    expect(offset.trueHeading, closeTo(90.8, 1e-6));
    expect(offset.hasWarning, isFalse);
    expect(photo.position.longitude, greaterThan(110.35002));
    // Tulisan di foto menyebut estimasi sebelum koordinatnya.
    final lines = [for (final line in shell.stamper.stamps.single) line.text];
    expect(lines.first, 'ESTIMASI OBJEK');
    expect(
      lines[1],
      '${photo.position.latitude.toStringAsFixed(6)}, '
      '${photo.position.longitude.toStringAsFixed(6)}',
    );
    expect(lines[2], '91° timur   2,6 m dari HP');
    expect(lines[3], 'GPS perangkat ± 3 m');
    expect(find.textContaining('1 estimasi tersimpan'), findsOneWidget);
    await leave(shell);
  });

  testWidgets('tinggi yang belum diperiksa dicatat sebagai peringatan', (
    tester,
  ) async {
    final shell = await openAim(tester);
    await shell.aim();
    expect(find.textContaining('Ukur dari tanah ke lensa'), findsOneWidget);
    await shoot(shell);
    expect((await shell.photos()).single.offset!.hasWarning, isTrue);
    await leave(shell);
  });

  testWidgets('sensor yang tidak didukung tidak menghasilkan koordinat', (
    tester,
  ) async {
    final shell = await openAim(
      tester,
      sendsFirst: false,
      prepare: (shell) =>
          shell.sensor.supportFailure = OrientationFailure.noCompass,
    );
    expect(find.text('Estimasi tidak tersedia'), findsOneWidget);
    expect(find.textContaining('tidak punya kompas'), findsOneWidget);
    // Izin tidak diminta dan kamera tidak menyala untuk fitur yang tidak ada.
    expect(shell.camera.opens, 0);
    expect(shell.location.calls, isEmpty);
    expect(shell.sensor.streams, isEmpty);
    expect(find.text('Coba lagi'), findsNothing);
    expect(find.byType(ShutterButton), findsNothing);
    // Jalan keluarnya foto GPS langsung, yang tetap bekerja.
    await shell.tapText('Catat posisi HP');
    expect(find.text('Foto Geotag'), findsOneWidget);
    await shell.shoot();
    final photo = (await shell.photos()).single;
    expect(photo.method, PhotoMethod.direct);
    expect(photo.position.latitude, -7.7);
    await shell.goBack();
  });

  testWidgets('sensor terdaftar tetapi isinya nol dianggap tidak didukung', (
    tester,
  ) async {
    final shell = await openAim(tester, sendsFirst: false);
    await shell.aim(isValid: false, count: 70);
    expect(find.text('Estimasi tidak tersedia'), findsOneWidget);
    expect(shell.sensor.active, 0);
    expect(shell.camera.opens, 0);
    expect(await count(shell.database, 'photo_points'), 0);
    await leave(shell);
  });

  testWidgets('sensor diam bisa dicoba lagi', (tester) async {
    final shell = await openAim(tester, sendsFirst: false);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.text('Sensor arah tidak merespons'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    await shell.aim();
    expect(shell.canShoot, isTrue);
    expect(shell.sensor.streams, hasLength(2));
    expect(shell.sensor.active, 1);
    await leave(shell);
  });

  testWidgets('sensor berhenti di tengah jalan mengunci rana', (tester) async {
    final shell = await openAim(tester);
    await shell.aim();
    expect(shell.canShoot, isTrue);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(shell.canShoot, isFalse);
    expect(find.textContaining('Sensor arah berhenti'), findsOneWidget);
    // Bacaan kembali: pengamatan dimulai lagi sampai cukup.
    await shell.aim();
    expect(shell.canShoot, isTrue);
    // Bacaan rusak membatalkan pengamatan.
    await shell.aim(isValid: false, count: 4);
    expect(shell.canShoot, isFalse);
    await leave(shell);
  });

  testWidgets('galat sensor mematikan kamera dan GPS', (tester) async {
    final shell = await openAim(tester);
    await shell.aim();
    shell.sensor.fail(OrientationFailure.platform);
    await tester.pump();
    await tester.pump();
    expect(find.text('Sensor arah tidak merespons'), findsOneWidget);
    expect(shell.camera.active, 0);
    expect(shell.location.isWatching, isFalse);
    await leave(shell);
  });

  testWidgets('bidikan yang salah dijelaskan dan dilarang', (tester) async {
    final shell = await openAim(tester);
    for (final (depression, message) in [
      (-5.0, 'Arahkan ke dasar objek'),
      (5.0, 'Objek terlalu jauh'),
      (85.0, 'Objek terlalu dekat'),
    ]) {
      await shell.aim(depression: depression);
      expect(find.textContaining(message), findsOneWidget);
      expect(shell.canShoot, isFalse);
    }
    await shell.aim(accuracy: OrientationAccuracy.unreliable);
    expect(find.textContaining('angka 8'), findsOneWidget);
    expect(shell.canShoot, isFalse);
    // HP yang terus berputar belum dianggap tenang.
    for (var i = 0; i < 24; i++) {
      await shell.aim(heading: 90.0 + i, count: 1);
    }
    expect(find.textContaining('Sensor belum stabil'), findsOneWidget);
    expect(shell.canShoot, isFalse);
    await leave(shell);
  });

  testWidgets('tanpa utara sebenarnya, estimasi tidak dihitung', (
    tester,
  ) async {
    final shell = await openAim(
      tester,
      prepare: (shell) => shell.sensor.north = null,
    );
    await shell.aim();
    expect(find.textContaining('utara sebenarnya'), findsOneWidget);
    expect(shell.canShoot, isFalse);
    await leave(shell);
  });

  testWidgets('HP bergerak saat memotret: fotonya dibuang', (tester) async {
    final shell = await openAim(tester);
    await shell.aim();
    final gate = shell.camera.captureGate = Completer<void>();
    await tester.tap(find.byType(ShutterButton));
    await tester.pump();
    await shell.aim(heading: 100, count: 3);
    gate.complete();
    await tester.pump();
    await shell.aim(heading: 100, count: 2);
    expect(find.textContaining('HP bergerak'), findsOneWidget);
    expect(shell.camera.discarded, ['sementara-1.jpg']);
    expect(shell.stamper.stamps, isEmpty);
    expect(await count(shell.database, 'photo_points'), 0);
    await leave(shell);
  });

  testWidgets('sensor mati saat memotret: fotonya dibuang', (tester) async {
    final shell = await openAim(tester);
    await shell.aim();
    final gate = shell.camera.captureGate = Completer<void>();
    await tester.tap(find.byType(ShutterButton));
    await tester.pump(const Duration(seconds: 1));
    gate.complete();
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('HP bergerak'), findsOneWidget);
    expect(await count(shell.database, 'photo_points'), 0);
    await leave(shell);
  });

  testWidgets('data yang dikunci tidak berubah selama memotret', (
    tester,
  ) async {
    final shell = await openAim(tester);
    await shell.aim();
    await confirmHeight(shell);
    final gate = shell.camera.captureGate = Completer<void>();
    // Tekanan berulang hanya menghasilkan satu foto.
    await tester.tap(find.byType(ShutterButton));
    await tester.tap(find.byType(ShutterButton));
    await tester.pump();
    shell.location.send(shell.fix(latitude: -7.9, longitude: 110.9));
    await shell.aim(heading: 91, count: 6);
    gate.complete();
    await tester.pump();
    await shell.aim(heading: 91, count: 3);
    final photo = (await shell.photos()).single;
    expect(shell.camera.captures, 1);
    expect(photo.offset!.device.latitude, -7.7);
    expect(photo.offset!.magneticHeading, closeTo(90, 1e-6));
    await leave(shell);
  });

  testWidgets('penyimpanan gagal, lalu diulang dengan data yang sama', (
    tester,
  ) async {
    final shell = await openAim(tester);
    await shell.aim();
    shell.repository.saveFailure = PhotoFailure.storageFull;
    await shoot(shell);
    expect(shell.capture.step, CaptureStep.unsaved);
    // HP sudah menghadap ke tempat lain saat percobaan kedua.
    await shell.aim(heading: 200, depression: 60);
    shell.repository.saveFailure = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    await shell.aim(heading: 200, depression: 60, count: 4);
    final photo = (await shell.photos()).single;
    expect(photo.offset!.magneticHeading, closeTo(90, 1e-6));
    expect(photo.offset!.depression, closeTo(30, 1e-6));
    expect(shell.camera.captures, 1);
    await leave(shell);
  });

  testWidgets('kamera dan pencetak gagal tidak meninggalkan titik', (
    tester,
  ) async {
    final shell = await openAim(tester);
    await shell.aim();
    shell.camera.captureFailure = CameraFailure.capture;
    await shoot(shell);
    expect(find.text('Foto gagal diambil. Coba lagi.'), findsOneWidget);
    shell.camera.captureFailure = null;
    shell.stamper.isBroken = true;
    await shell.aim();
    await shoot(shell);
    expect(find.textContaining('tidak bisa diolah'), findsOneWidget);
    await tester.tap(find.text('Buang foto'));
    await shell.aim(count: 2);
    expect(await count(shell.database, 'photo_points'), 0);
    await leave(shell);
  });

  testWidgets('beberapa estimasi berurutan berdiri sendiri', (tester) async {
    final shell = await openAim(tester);
    for (final heading in <double>[0, 120, 240]) {
      await shell.aim(heading: heading);
      await shoot(shell, heading: heading);
    }
    final photos = await shell.photos();
    expect(
      photos.map((photo) => photo.offset!.magneticHeading.round() % 360),
      unorderedEquals([0, 120, 240]),
    );
    expect(photos.map((photo) => photo.position).toSet(), hasLength(3));
    expect(shell.camera.opens, 1);
    expect(shell.sensor.streams, hasLength(1));
    await leave(shell);
  });

  testWidgets('sensor mati di belakang layar dan menyala lagi', (tester) async {
    final shell = await openAim(tester);
    await shell.aim();
    await shell.hide();
    expect(shell.sensor.active, 0);
    expect(shell.camera.active, 0);
    await shell.show();
    expect(shell.sensor.active, 1);
    // Bacaan lama tidak dipakai, jadi pengamatannya dimulai dari awal.
    await shell.aim(count: 4);
    expect(shell.canShoot, isFalse);
    await shell.aim();
    expect(shell.canShoot, isTrue);
    await leave(shell);
  });

  testWidgets('ditutup sebelum sensor menjawab', (tester) async {
    final shell = await openAim(tester, sendsFirst: false);
    expect(shell.sensor.active, 1);
    await leave(shell);
    // Bacaan terlambat tidak menyalakan apa pun.
    await tester.pump(const Duration(seconds: 4));
    expect(shell.camera.opens, 0);
    expect(find.byType(PhotoCapturePage), findsNothing);
  });

  testWidgets('tinggi HP diubah lewat tombol dan ketikan', (tester) async {
    final shell = await openAim(tester);
    await tester.tap(find.bySemanticsLabel('Tambah tinggi HP'));
    await shell.aim();
    expect(find.text('1,60 m'), findsOneWidget);
    await tester.tap(find.text('1,60 m'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.enterText(find.byType(TextField), '3');
    await tester.tap(find.text('Pakai tinggi ini'));
    await tester.pump();
    expect(find.textContaining('antara 0,5 dan 2,5 m'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1,2');
    await tester.tap(find.text('Pakai tinggi ini'));
    await shell.aim();
    expect(find.text('1,20 m'), findsOneWidget);
    await shoot(shell);
    expect((await shell.photos()).single.offset!.height, 1.2);
    await leave(shell);
  });

  testWidgets('hasil bisa dibuka, dipakai, dan tampil di Riwayat dan Peta', (
    tester,
  ) async {
    final shell = await openAim(tester);
    await shell.aim();
    await confirmHeight(shell);
    await shoot(shell);
    await tester.tap(find.textContaining('estimasi tersimpan'));
    await tester.pump();
    await tester.pumpAndSettle();
    // Kamera dan sensor mati selama hasil dilihat.
    expect(find.byType(PhotoDetailPage), findsOneWidget);
    expect((shell.camera.active, shell.sensor.active), (0, 0));
    expect(find.text('Posisi perangkat'), findsOneWidget);
    expect(find.text('Akurasi GPS perangkat'), findsOneWidget);
    expect(find.text('Jarak estimasi'), findsOneWidget);
    expect(find.text('Akurasi'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(shell.sensor.active, 1);
    await leave(shell);
    await shell.tapLabel('Riwayat');
    expect(find.textContaining('2,6 m ke timur'), findsOneWidget);
    await shell.tapText('Titik foto 1');
    await shell.tapText('Lihat pada peta');
    final pin = tester.widget<PhotoPin>(find.byType(PhotoPin).last);
    expect(pin.isEstimate, isTrue);
  });

  testWidgets('hasil terakhir langsung menjadi sudut bidang', (tester) async {
    final shell = await openAim(tester);
    await shell.aim();
    await shoot(shell);
    await tester.tap(find.textContaining('estimasi tersimpan'));
    await tester.pump();
    await tester.pumpAndSettle();
    await shell.tapText('Buat Bidang dari Titik Ini');
    expect(find.byType(PhotoPolygonPage), findsOneWidget);
    expect(find.byType(PhotoCapturePage, skipOffstage: false), findsNothing);
    expect((shell.camera.active, shell.sensor.active), (0, 0));
  });

  for (final (name, size, textScale) in [
    ('kecil', const Size(320, 568), 1.0),
    ('kecil huruf besar', const Size(320, 568), 2.0),
    ('mendatar', const Size(844, 390), 1.0),
    ('tablet', const Size(820, 1180), 1.0),
  ]) {
    testWidgets('layar $name tidak memotong isi', (tester) async {
      final shell = await openAim(tester, size: size, textScale: textScale);
      await shell.aim();
      expect(tester.takeException(), isNull);
      expect(find.byType(ShutterButton), findsOneWidget);
      await leave(shell);
    });
  }
}
