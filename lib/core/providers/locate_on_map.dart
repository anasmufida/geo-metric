import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../platform/location/location_failure.dart';
import 'current_location_provider.dart';
import 'current_location_state.dart';

// Alur tombol lokasi yang sama untuk semua halaman berpeta.
// Posisinya dipakai bersama, tetapi setiap halaman punya pengendali sendiri.
mixin LocateOnMap<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  // Pengendali kamera peta. Dibuat sekali selama halaman hidup.
  final mapController = MapController();

  // Pemantau aplikasi masuk ke belakang layar dan kembali.
  late final AppLifecycleListener _lifecycle;

  // Tanda halaman sedang tampil, bukan di tab tersembunyi.
  var _isVisible = true;

  // Tanda pengguna masih melihat halaman sejak tombol lokasi ditekan.
  var _isWatching = false;

  // Tindakan halaman setelah posisi baru ditampilkan.
  void onLocated() {}

  // Menawarkan pengaturan. Hasilnya true jika pengguna setuju.
  Future<bool> askSettings(LocationFailure failure);

  // Mulai memantau aplikasi.
  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _isWatching = false,
      // Izin dan umur posisi bisa berubah selama aplikasi ditinggalkan.
      onResume: () {
        // Cukup halaman yang tampil, supaya pemeriksaan tidak ganda.
        if (_isVisible) ref.read(currentLocationProvider.notifier).refresh();
      },
    );
  }

  // Dipanggil juga saat pengguna berpindah tab.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isVisible = TickerMode.valuesOf(context).enabled;
    if (!_isVisible) _isWatching = false;
  }

  // Lepaskan pemantau dan pengendali.
  @override
  void dispose() {
    _lifecycle.dispose();
    mapController.dispose();
    super.dispose();
  }

  // Mencari posisi, lalu menampilkannya jika halaman masih dilihat.
  Future<void> locate() async {
    _isWatching = true;
    final located = await ref.read(currentLocationProvider.notifier).locate();
    // Jangan menggerakkan peta setelah pengguna meninggalkan halaman.
    if (!mounted || !_isWatching) return;
    if (located != null) {
      showOnMap(located);
      onLocated();
      return;
    }
    // Masalah yang hanya selesai di pengaturan dijelaskan lewat sheet.
    if (ref.read(currentLocationProvider) case LocationFailed(
      :final failure,
    ) when failure.needsSettings) {
      await offerSettings(failure);
    }
  }

  // Menggeser peta halaman ini ke posisi. Perbesaran tidak diubah.
  void showOnMap(LocatedFix located) {
    mapController.move(
      LatLng(located.fix.latitude, located.fix.longitude),
      mapController.camera.zoom,
    );
  }

  // Menawarkan pengaturan dan membukanya hanya jika disetujui.
  Future<void> offerSettings(LocationFailure failure) async {
    final isAccepted = await askSettings(failure);
    if (!mounted || !isAccepted) return;
    await ref.read(currentLocationProvider.notifier).openSettings(failure);
  }

  // Tindakan saat pesan lokasi ditekan. Null selama masih mencari.
  VoidCallback? noticeAction(CurrentLocationState location) =>
      switch (location) {
        // Buka penjelasan pengaturan, atau langsung coba lagi.
        LocationFailed(:final failure) =>
          failure.needsSettings ? () => offerSettings(failure) : locate,
        _ => null,
      };
}
