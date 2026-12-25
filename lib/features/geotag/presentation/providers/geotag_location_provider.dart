import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/location/location_failure.dart';
import '../../../../core/platform/location/location_fix.dart';
import '../../../../core/platform/location/location_source.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../domain/models/device_fix.dart';
import 'geotag_clock.dart';

// Posisi HP khusus sesi kamera, terpisah dari posisi di Beranda dan Peta.
final geotagLocationProvider =
    NotifierProvider.autoDispose<GeotagLocation, GeotagLocationState>(
      GeotagLocation.new,
    );

// Keadaan GPS selama kamera terbuka.
class GeotagLocationState {
  // Keadaan awal: belum ada posisi dan belum ada kegagalan.
  const GeotagLocationState({
    this.fix,
    this.isFresh = false,
    this.isApproximate = false,
    this.failure,
  });

  // Posisi terakhir dari sesi ini. Null jika belum ada.
  final DeviceFix? fix;

  // Tanda posisi masih cukup baru untuk dicatat.
  final bool isFresh;

  // Tanda pengguna hanya mengizinkan lokasi perkiraan.
  final bool isApproximate;

  // Kegagalan terakhir. Null jika GPS bekerja atau masih mencari.
  final LocationFailure? failure;

  // Tanda foto boleh diambil sekarang.
  bool get isReady => fix != null && isFresh && !isApproximate;
}

// Pemilik aliran posisi. Hanya bekerja antara start dan stop.
class GeotagLocation extends Notifier<GeotagLocationState> {
  // Posisi yang mulai lama diminta ulang sebelum melewati batas umur.
  static const _refreshAfter = Duration(seconds: 3);

  // Batas tunggu satu permintaan tambahan.
  static const _singleTimeout = Duration(seconds: 20);

  // Nomor sesi. Hasil dari sesi lama tidak dipakai.
  var _session = 0;

  // Aliran posisi yang sedang didengarkan.
  StreamSubscription<LocationFix>? _stream;

  // Pemeriksa umur posisi setiap detik.
  Timer? _ticker;

  // Tanda permintaan tambahan sedang berjalan.
  var _isRequesting = false;

  // Belum menyalakan GPS saat dibuat.
  @override
  GeotagLocationState build() {
    ref.onDispose(_release);
    return const GeotagLocationState();
  }

  // Memeriksa izin lalu mulai mendengarkan. Memulai ulang jika sudah berjalan.
  // Dialog izin hanya tampil jika mayAsk true.
  Future<void> start({bool mayAsk = true}) async {
    _release();
    final session = _session;
    // Posisi sesi sebelumnya tidak dibawa.
    state = const GeotagLocationState();
    final source = ref.read(locationSourceProvider);
    try {
      if (!await source.isServiceOn()) throw LocationFailure.serviceOff;
      var access = await source.checkAccess();
      if (access == LocationAccess.denied && mayAsk && _isCurrent(session)) {
        access = await source.requestAccess();
      }
      if (access == LocationAccess.denied) throw LocationFailure.denied;
      if (access == LocationAccess.deniedForever) {
        throw LocationFailure.deniedForever;
      }
      final isApproximate = await source.isApproximate();
      // Kamera sudah ditutup selama izin diperiksa.
      if (!_isCurrent(session)) return;
      state = GeotagLocationState(isApproximate: isApproximate);
      _stream = source.watchFixes().listen(
        (fix) => _accept(session, fix, FixSource.stream),
        onError: (Object error) => _fail(session, error),
      );
      _ticker = Timer.periodic(
        const Duration(seconds: 1),
        (_) => _checkAge(session),
      );
      // Permintaan pertama tidak menunggu detak berikutnya.
      unawaited(_requestSingle(session));
    } on LocationFailure catch (failure) {
      _fail(session, failure);
    }
  }

  // Mematikan GPS. Posisi lama dibuang supaya tidak terpakai nanti.
  void stop() {
    _release();
    state = const GeotagLocationState();
  }

  // Mengunci posisi untuk satu foto. Null jika belum boleh dipakai.
  DeviceFix? lock() {
    final fix = state.fix;
    final isFresh = fix?.isFreshAt(ref.read(geotagClockProvider)()) ?? false;
    return isFresh && !state.isApproximate ? fix : null;
  }

  // Tanda sesi ini masih berjalan dan pemiliknya masih ada.
  bool _isCurrent(int session) => session == _session && ref.mounted;

  // Lepaskan aliran dan penghitung waktu, lalu batalkan hasil yang terlambat.
  void _release() {
    _session++;
    _stream?.cancel();
    _stream = null;
    _ticker?.cancel();
    _ticker = null;
    _isRequesting = false;
  }

  // Menerima posisi yang sah dan lebih baru dari yang sudah ada.
  void _accept(int session, LocationFix raw, FixSource source) {
    if (!_isCurrent(session)) return;
    final now = ref.read(geotagClockProvider)();
    final fix = DeviceFix.tryParse(
      latitude: raw.latitude,
      longitude: raw.longitude,
      accuracy: raw.accuracy,
      measuredAt: raw.timestamp,
      receivedAt: now,
      source: source,
    );
    final last = state.fix;
    if (fix == null) {
      // Posisi rusak tidak menimpa posisi sah yang masih ada.
      if (last == null) _fail(session, LocationFailure.invalid);
      return;
    }
    if (last != null && fix.measuredAt.isBefore(last.measuredAt)) return;
    state = GeotagLocationState(
      fix: fix,
      isFresh: fix.isFreshAt(now),
      isApproximate: state.isApproximate,
    );
  }

  // Mencatat kegagalan. Posisi terakhir tetap ada, tetapi umurnya berjalan.
  void _fail(int session, Object error) {
    if (!_isCurrent(session)) return;
    state = GeotagLocationState(
      fix: state.fix,
      isFresh: state.isFresh,
      isApproximate: state.isApproximate,
      failure: error is LocationFailure ? error : LocationFailure.platform,
    );
  }

  // Menandai posisi lama dan meminta yang baru sebelum batasnya lewat.
  void _checkAge(int session) {
    if (!_isCurrent(session)) return;
    final now = ref.read(geotagClockProvider)();
    final fix = state.fix;
    if (fix != null && fix.isFreshAt(now) != state.isFresh) {
      state = GeotagLocationState(
        fix: fix,
        isFresh: !state.isFresh,
        isApproximate: state.isApproximate,
        failure: state.failure,
      );
    }
    // HP yang diam bisa berhenti mengirim posisi lewat aliran.
    if (fix == null || fix.ageAt(now) >= _refreshAfter) {
      unawaited(_requestSingle(session));
    }
  }

  // Meminta satu posisi tambahan. Tidak pernah berjalan dua sekaligus.
  Future<void> _requestSingle(int session) async {
    if (_isRequesting) return;
    _isRequesting = true;
    try {
      final fix = await ref
          .read(locationSourceProvider)
          .currentFix(timeout: _singleTimeout);
      _accept(session, fix, FixSource.single);
    } on LocationFailure catch (failure) {
      // Selama posisi masih baru, kegagalan tambahan tidak perlu ditampilkan.
      if (_isCurrent(session) && !state.isFresh) _fail(session, failure);
    } finally {
      if (session == _session) _isRequesting = false;
    }
  }
}
