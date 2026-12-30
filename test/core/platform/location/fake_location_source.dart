import 'dart:async';

import 'package:geo_metric/core/platform/location/location_failure.dart';
import 'package:geo_metric/core/platform/location/location_fix.dart';
import 'package:geo_metric/core/platform/location/location_source.dart';

// Posisi contoh, bukan hasil pengukuran.
LocationFix sampleFix({
  double latitude = -7.7,
  double longitude = 110.35,
  double? accuracy = 3.4,
  Duration age = Duration.zero,
}) => LocationFix(
  latitude: latitude,
  longitude: longitude,
  accuracy: accuracy,
  timestamp: DateTime.now().subtract(age),
);

// Pengambil lokasi tiruan, tidak pernah memakai GPS.
class FakeLocationSource implements LocationSource {
  bool serviceOn = true;
  bool approximate = false;

  // Izin sekarang dan izin setelah dialog dijawab.
  LocationAccess access = LocationAccess.granted;
  LocationAccess answer = LocationAccess.granted;

  // Hasil permintaan posisi, bisa posisi atau galat.
  Object result = sampleFix();

  // Jika diisi, posisi baru dikirim setelah gerbang dibuka.
  Completer<void>? gate;

  // Galat saat membuka pengaturan.
  LocationFailure? settingsFailure;

  // Urutan panggilan yang diterima.
  final calls = <String>[];

  int count(String call) => calls.where((name) => name == call).length;

  @override
  Future<bool> isServiceOn() async {
    calls.add('service');
    return serviceOn;
  }

  @override
  Future<LocationAccess> checkAccess() async {
    calls.add('check');
    return access;
  }

  @override
  Future<LocationAccess> requestAccess() async {
    calls.add('request');
    return access = answer;
  }

  @override
  Future<bool> isApproximate() async => approximate;

  @override
  Future<LocationFix> currentFix({required Duration timeout}) async {
    calls.add('fix');
    await gate?.future;
    return switch (result) {
      final LocationFix fix => fix,
      final failure => throw failure,
    };
  }

  // Aliran posisi. Tes mengirim posisi lewat send.
  StreamController<LocationFix>? stream;

  // Tanda GPS sedang didengarkan.
  bool get isWatching => stream?.hasListener ?? false;

  void send(LocationFix fix) => stream!.add(fix);

  @override
  Stream<LocationFix> watchFixes() {
    calls.add('watch');
    return (stream = StreamController<LocationFix>(sync: true)).stream;
  }

  @override
  Future<void> openAppSettings() async {
    calls.add('app settings');
    if (settingsFailure case final failure?) throw failure;
  }

  @override
  Future<void> openLocationSettings() async {
    calls.add('location settings');
    if (settingsFailure case final failure?) throw failure;
  }
}
