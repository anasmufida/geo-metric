import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/platform/location/geolocator_location_source.dart';
import 'package:geo_metric/core/platform/location/location_failure.dart';
import 'package:geo_metric/core/platform/location/location_source.dart';
import 'package:geolocator/geolocator.dart';

// Plugin tiruan, menggantikan Android dan iOS.
class _FakePlugin extends GeolocatorPlatform {
  LocationPermission permission = LocationPermission.whileInUse;
  LocationAccuracyStatus accuracy = LocationAccuracyStatus.precise;
  Object result = _position();
  LocationSettings? settings;
  bool canOpen = true;

  @override
  Future<bool> openAppSettings() async => canOpen;

  @override
  Future<bool> openLocationSettings() async => canOpen;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async => permission;

  @override
  Future<LocationAccuracyStatus> getLocationAccuracy() async => accuracy;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
    String? requestId,
  }) async {
    settings = locationSettings;
    return switch (result) {
      final Position position => position,
      final error => throw error,
    };
  }
}

Position _position({bool hasAccuracy = true}) => Position(
  latitude: -7.7,
  longitude: 110.35,
  timestamp: DateTime.utc(2026, 12, 29, 3),
  accuracy: hasAccuracy ? 4 : 0,
  hasAccuracy: hasAccuracy,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  const source = GeolocatorLocationSource();
  late _FakePlugin plugin;
  setUp(() => GeolocatorPlatform.instance = plugin = _FakePlugin());

  test('posisi disalin tanpa mengarang akurasi dan ketinggian', () async {
    final fix = await source.currentFix(timeout: const Duration(seconds: 7));
    expect((fix.latitude, fix.longitude), (-7.7, 110.35));
    expect(fix.accuracy, 4);
    expect(fix.altitude, isNull);
    expect(fix.timestamp, DateTime.utc(2026, 12, 29, 3));
    expect(plugin.settings!.timeLimit, const Duration(seconds: 7));
    expect(plugin.settings!.accuracy, LocationAccuracy.best);

    plugin.result = _position(hasAccuracy: false);
    final unmeasured = await source.currentFix(timeout: Duration.zero);
    expect(unmeasured.accuracy, isNull);
  });

  test('Android memakai layanan bawaan, bukan dialog Google', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await source.currentFix(timeout: Duration.zero);
    expect(
      plugin.settings,
      isA<AndroidSettings>().having(
        (settings) => settings.forceLocationManager,
        'forceLocationManager',
        isTrue,
      ),
    );
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await source.currentFix(timeout: Duration.zero);
    expect(plugin.settings, isNot(isA<AndroidSettings>()));
  });

  for (final (permission, access) in const [
    (LocationPermission.whileInUse, LocationAccess.granted),
    (LocationPermission.always, LocationAccess.granted),
    (LocationPermission.denied, LocationAccess.denied),
    (LocationPermission.deniedForever, LocationAccess.deniedForever),
    (LocationPermission.unableToDetermine, LocationAccess.denied),
  ]) {
    test('izin ${permission.name} menjadi ${access.name}', () async {
      plugin.permission = permission;
      expect(await source.checkAccess(), access);
      expect(await source.requestAccess(), access);
    });
  }

  test('pengaturan yang tidak bisa dibuka dilaporkan', () async {
    await source.openAppSettings();
    await source.openLocationSettings();
    plugin.canOpen = false;
    await expectLater(
      source.openAppSettings(),
      throwsA(LocationFailure.platform),
    );
    await expectLater(
      source.openLocationSettings(),
      throwsA(LocationFailure.platform),
    );
  });

  test('lokasi perkiraan dikenali', () async {
    expect(await source.isApproximate(), isFalse);
    plugin.accuracy = LocationAccuracyStatus.reduced;
    expect(await source.isApproximate(), isTrue);
  });

  for (final (error, failure) in [
    (TimeoutException('habis'), LocationFailure.timeout),
    (const LocationServiceDisabledException(), LocationFailure.serviceOff),
    (const PermissionDeniedException('x'), LocationFailure.denied),
    (const PositionUpdateException('x'), LocationFailure.unavailable),
    (const ActivityMissingException('x'), LocationFailure.platform),
  ]) {
    test('${error.runtimeType} menjadi ${failure.name}', () async {
      plugin.result = error;
      await expectLater(
        source.currentFix(timeout: Duration.zero),
        throwsA(failure),
      );
    });
  }
}
