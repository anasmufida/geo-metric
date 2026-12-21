import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'location_failure.dart';
import 'location_fix.dart';
import 'location_source.dart';

// Pengambil lokasi memakai plugin geolocator.
// Hanya berkas ini yang boleh mengenal tipe milik plugin.
class GeolocatorLocationSource implements LocationSource {
  // Tidak menyimpan data, jadi bisa const.
  const GeolocatorLocationSource();

  // Baca status layanan dari sistem.
  @override
  Future<bool> isServiceOn() => _guard(Geolocator.isLocationServiceEnabled);

  // Baca izin tanpa dialog.
  @override
  Future<LocationAccess> checkAccess() =>
      _guard(() async => _accessOf(await Geolocator.checkPermission()));

  // Minta izin lewat dialog sistem.
  @override
  Future<LocationAccess> requestAccess() =>
      _guard(() async => _accessOf(await Geolocator.requestPermission()));

  // Lokasi perkiraan disebut reduced oleh plugin.
  @override
  Future<bool> isApproximate() => _guard(
    () async =>
        await Geolocator.getLocationAccuracy() ==
        LocationAccuracyStatus.reduced,
  );

  // Minta satu posisi dengan ketelitian terbaik.
  @override
  Future<LocationFix> currentFix({required Duration timeout}) =>
      _guard(() async {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: _settings(timeout),
        );
        return _fixOf(position);
      });

  // Dengarkan posisi sampai pendengarnya berhenti.
  @override
  Stream<LocationFix> watchFixes() => Geolocator.getPositionStream(
    locationSettings: _settings(null),
  ).map(_fixOf).handleError((Object error) => throw _failureOf(error));

  // Memindahkan isi posisi dari tipe plugin.
  static LocationFix _fixOf(Position position) => LocationFix(
    latitude: position.latitude,
    longitude: position.longitude,
    timestamp: position.timestamp,
    // Plugin mengisi 0 jika tidak diukur, jadi periksa tandanya dulu.
    accuracy: position.hasAccuracy ? position.accuracy : null,
    altitude: position.hasAltitude ? position.altitude : null,
  );

  // Buka halaman izin aplikasi.
  @override
  Future<void> openAppSettings() => _open(Geolocator.openAppSettings);

  // Buka halaman lokasi HP.
  @override
  Future<void> openLocationSettings() => _open(Geolocator.openLocationSettings);

  // Membuka pengaturan. Sistem mengembalikan false jika tidak bisa dibuka.
  static Future<void> _open(Future<bool> Function() action) async {
    if (!await _guard(action)) throw LocationFailure.platform;
  }

  // Menyusun pengaturan pencarian. Tanpa batas waktu, posisi terus dikirim.
  static LocationSettings _settings(Duration? timeout) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: timeout,
        // Satu posisi per detik cukup untuk orang yang berjalan kaki.
        // Pencarian sekali tetap memakai jeda bawaan plugin.
        intervalDuration: timeout == null ? const Duration(seconds: 1) : null,
        // Pakai layanan bawaan Android. Layanan Google menampilkan dialog
        // sendiri, dan penolakannya terbaca seolah lokasi HP mati.
        forceLocationManager: true,
      );
    }
    return LocationSettings(
      accuracy: LocationAccuracy.best,
      timeLimit: timeout,
    );
  }

  // Mengubah izin plugin menjadi izin aplikasi.
  static LocationAccess _accessOf(LocationPermission permission) =>
      switch (permission) {
        LocationPermission.whileInUse ||
        LocationPermission.always => LocationAccess.granted,
        LocationPermission.deniedForever => LocationAccess.deniedForever,
        LocationPermission.denied ||
        LocationPermission.unableToDetermine => LocationAccess.denied,
      };

  // Mengubah semua galat plugin menjadi penyebab yang dikenal aplikasi.
  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Exception catch (error) {
      throw _failureOf(error);
    }
  }

  // Mencocokkan galat plugin dengan penyebab yang dikenal aplikasi.
  static LocationFailure _failureOf(Object error) => switch (error) {
    TimeoutException() => LocationFailure.timeout,
    LocationServiceDisabledException() => LocationFailure.serviceOff,
    PermissionDeniedException() => LocationFailure.denied,
    PositionUpdateException() => LocationFailure.unavailable,
    _ => LocationFailure.platform,
  };
}
