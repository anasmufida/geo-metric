import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/location/location_failure.dart';
import '../platform/location/location_source.dart';
import 'current_location_state.dart';
import 'infrastructure_providers.dart';

// Posisi pengguna untuk semua halaman berpeta.
// Dibuang saat tidak ada halaman yang memakainya.
final currentLocationProvider =
    NotifierProvider.autoDispose<CurrentLocation, CurrentLocationState>(
      CurrentLocation.new,
    );

// Pemilik pencarian posisi. Hanya bekerja saat diminta.
class CurrentLocation extends Notifier<CurrentLocationState> {
  // Batas tunggu satu posisi.
  static const timeout = Duration(seconds: 20);

  // Posisi yang diukur lebih awal dari ini dianggap lama.
  static const oldAfter = Duration(minutes: 1);

  // Penghitung waktu sampai posisi terakhir dianggap lama.
  Timer? _aging;

  // Belum mencari apa pun saat halaman dibuka.
  @override
  CurrentLocationState build() {
    ref.onDispose(() => _aging?.cancel());
    return const LocationIdle();
  }

  // Mencari satu posisi. Hasilnya null jika gagal atau sudah berjalan.
  Future<LocatedFix?> locate() async {
    // Abaikan tekanan berulang selama pencarian berjalan.
    if (state is LocationLoading) return null;
    state = LocationLoading(state.last);
    try {
      final located = await _request(ref.read(locationSourceProvider));
      // Halaman sudah dibuang, jadi hasilnya tidak dipakai.
      if (!ref.mounted) return null;
      state = LocationReady(located);
      _watchAge(located);
      return located;
    } on LocationFailure catch (failure) {
      if (ref.mounted) state = LocationFailed(failure, state.last);
      return null;
    }
  }

  // Memeriksa layanan dan izin, lalu mengambil satu posisi.
  Future<LocatedFix> _request(LocationSource source) async {
    final requestedAt = DateTime.now();
    if (!await source.isServiceOn()) throw LocationFailure.serviceOff;
    var access = await source.checkAccess();
    // Dialog izin tidak ditampilkan jika halamannya sudah dibuang.
    if (access == LocationAccess.denied && ref.mounted) {
      access = await source.requestAccess();
    }
    switch (access) {
      case LocationAccess.denied:
        throw LocationFailure.denied;
      case LocationAccess.deniedForever:
        throw LocationFailure.deniedForever;
      case LocationAccess.granted:
    }
    final isApproximate = await source.isApproximate();
    final fix = await source.currentFix(timeout: timeout);
    if (!fix.isValid) throw LocationFailure.invalid;
    return LocatedFix(
      fix: fix,
      isApproximate: isApproximate,
      // Bandingkan waktu ukur dengan waktu tombol ditekan.
      isOld: requestedAt.difference(fix.timestamp) > oldAfter,
    );
  }

  // Menandai posisi sebagai lama tepat saat batas umurnya lewat.
  void _watchAge(LocatedFix located) {
    _aging?.cancel();
    if (located.isOld) return;
    final age = DateTime.now().difference(located.fix.timestamp);
    _aging = Timer(oldAfter - age, () => state = state.aged);
  }

  // Memeriksa ulang setelah aplikasi dibuka kembali, tanpa mencari posisi.
  Future<void> refresh() async {
    // Penghitung waktu bisa berhenti selama HP tidur.
    if (state.last case final last?) {
      final age = DateTime.now().difference(last.fix.timestamp);
      if (age > oldAfter && !last.isOld) state = state.aged;
    }
    await _refreshAccess();
  }

  // Menghapus pesan izin atau layanan yang sudah diperbaiki pengguna.
  Future<void> _refreshAccess() async {
    final failed = state;
    // Hanya masalah izin dan layanan yang bisa selesai di pengaturan.
    if (failed is! LocationFailed ||
        !(failed.failure.needsSettings ||
            failed.failure == LocationFailure.denied)) {
      return;
    }
    final source = ref.read(locationSourceProvider);
    try {
      final isReady =
          await source.isServiceOn() &&
          await source.checkAccess() == LocationAccess.granted;
      // Jangan menimpa pencarian baru yang dimulai selama pemeriksaan.
      if (!isReady || !ref.mounted) return;
      if (state case LocationFailed(
        :final failure,
        :final last,
      ) when failure == failed.failure) {
        state = LocationIdle(last);
      }
    } on LocationFailure {
      // Pesan lama tetap tampil jika pemeriksaan gagal.
      return;
    }
  }

  // Membuka pengaturan yang sesuai dengan penyebab kegagalan.
  Future<void> openSettings(LocationFailure cause) async {
    final source = ref.read(locationSourceProvider);
    try {
      await (cause == LocationFailure.serviceOff
          ? source.openLocationSettings()
          : source.openAppSettings());
    } on LocationFailure catch (failure) {
      if (ref.mounted) state = LocationFailed(failure, state.last);
    }
  }
}
