import 'dart:async';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/orientation/aim_direction.dart';
import '../../../../core/geospatial/orientation/device_attitude.dart';
import '../../../../core/geospatial/orientation/spread.dart';
import '../../../../core/platform/orientation/orientation_failure.dart';
import '../../../../core/platform/orientation/orientation_sample.dart';
import '../../../../core/platform/orientation/orientation_source.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../domain/models/aim_reading.dart';
import '../../domain/models/offset_assessment.dart';
import '../../domain/models/offset_policy.dart';
import '../../domain/models/photo_offset.dart';
import 'geotag_clock.dart';
import 'geotag_location_provider.dart';
import 'lens_height_provider.dart';

// Arah bidik selama kamera Estimasi Objek terbuka.
final aimProvider = NotifierProvider.autoDispose<Aim, AimState>(Aim.new);

// Pemeriksaan semua syarat untuk ditampilkan di layar.
final offsetAssessmentProvider = Provider.autoDispose<OffsetAssessment>((ref) {
  final location = ref.watch(geotagLocationProvider);
  final height = ref.watch(lensHeightProvider);
  return OffsetAssessment.of(
    fix: location.fix,
    isApproximate: location.isApproximate,
    aim: ref.watch(aimProvider).reading,
    height: height.meters,
    isHeightChecked: height.isChecked,
    now: ref.watch(geotagClockProvider)(),
    policy: ref.watch(offsetPolicyProvider),
  );
});

// Keadaan pembaca arah.
class AimState {
  // Keadaan awal: sensor mati dan belum ada kegagalan.
  const AimState({this.reading, this.failure});

  // Arah bidik terakhir. Null jika belum ada atau sudah tidak sah.
  final AimReading? reading;

  // Alasan arah tidak bisa dibaca. Null jika sensor bekerja.
  final OrientationFailure? failure;
}

// Satu bacaan sah di dalam jendela pengamatan.
typedef _Entry = ({OrientationSample sample, Vector3 axis});

// Pemilik aliran sensor. Hanya bekerja antara start dan stop.
class Aim extends Notifier<AimState> {
  // Batas tunggu bacaan sah pertama.
  static const _firstReadingTimeout = Duration(seconds: 3);

  // Layar diperbarui paling sering sepuluh kali per detik.
  static const _publishEvery = Duration(milliseconds: 100);

  // Nomor sesi. Hasil dari sesi lama tidak dipakai.
  var _session = 0;

  // Aliran sensor yang sedang didengarkan.
  StreamSubscription<OrientationSample>? _stream;

  // Pembaruan layar berkala, sekaligus pemeriksa umur bacaan.
  Timer? _ticker;

  // Bacaan sah selama jendela pengamatan, dari yang paling lama.
  final _window = Queue<_Entry>();

  // Menunggu bacaan sah pertama. Null setelah selesai.
  Completer<void>? _first;

  // Tanda sudah ada bacaan yang isinya tidak sah.
  var _sawInvalid = false;

  // Selisih ke utara sebenarnya. Null jika belum diketahui.
  double? _declination;

  // Tanda selisih ke utara sebenarnya sedang ditanyakan.
  var _isAskingNorth = false;

  // Sensor belum menyala saat dibuat.
  @override
  AimState build() {
    ref.onDispose(_release);
    // Utara sebenarnya bergantung pada tempat, jadi menunggu GPS.
    ref.listen(geotagLocationProvider, (_, location) {
      if (location.fix case final fix?) unawaited(_findNorth(fix.position));
    });
    return const AimState();
  }

  // Memeriksa sensor lalu menunggu bacaan sah pertama.
  // Hasilnya true hanya jika arah benar-benar terbaca.
  Future<bool> start() async {
    _release();
    final session = _session;
    state = const AimState();
    final source = ref.read(orientationSourceProvider);
    try {
      await source.checkSupport();
      if (!_isCurrent(session)) return false;
      final first = _first = Completer<void>();
      _listen(session, source);
      // Sensor yang terdaftar belum tentu isinya sah.
      await first.future.timeout(
        _firstReadingTimeout,
        onTimeout: () => throw _sawInvalid
            ? OrientationFailure.emptyReadings
            : OrientationFailure.silent,
      );
      return _isCurrent(session);
    } on OrientationFailure catch (failure) {
      _fail(session, failure);
      return false;
    }
  }

  // Mematikan sensor. Bacaan lama dibuang supaya tidak terpakai nanti.
  void stop() {
    _release();
    state = const AimState();
  }

  // Memeriksa semua syarat dengan bacaan paling baru untuk satu foto.
  OffsetAssessment freeze() {
    final location = ref.read(geotagLocationProvider);
    final height = ref.read(lensHeightProvider);
    return OffsetAssessment.of(
      fix: location.fix,
      isApproximate: location.isApproximate,
      aim: _reading(),
      height: height.meters,
      isHeightChecked: height.isChecked,
      now: ref.read(geotagClockProvider)(),
      policy: _policy,
    );
  }

  // Memastikan HP tetap membidik arah yang sama selama memotret.
  // Sensor yang berhenti dianggap bergeser, karena tidak bisa dibuktikan.
  bool heldStill(PhotoOffset offset, {required DateTime requestedAt}) {
    final now = ref.read(geotagClockProvider)();
    // Kelonggaran untuk waktu pengiriman bacaan ke aplikasi.
    final maxGap = _policy.maxReadingAge * 2;
    if (_window.isEmpty ||
        _ageOf(_window.last, now) > maxGap ||
        // Bacaan yang dikunci harus sezaman dengan perintah memotret.
        requestedAt.difference(offset.aimedAt) > maxGap) {
      return false;
    }
    return _window
        .where((entry) => !entry.sample.measuredAt.isBefore(offset.aimedAt))
        .every((entry) {
          final direction = AimDirection.of(entry.axis);
          return !_policy.hasMoved(
            fromDepression: offset.depression,
            toDepression: direction.depression,
            fromHeading: offset.magneticHeading,
            toHeading: direction.heading,
          );
        });
  }

  // Batas yang berlaku.
  OffsetPolicy get _policy => ref.read(offsetPolicyProvider);

  // Umur satu bacaan.
  static Duration _ageOf(_Entry entry, DateTime now) =>
      now.difference(entry.sample.measuredAt);

  // Tanda sesi ini masih berjalan dan pemiliknya masih ada.
  bool _isCurrent(int session) => session == _session && ref.mounted;

  // Lepaskan sensor dan penghitung waktu, lalu batalkan hasil terlambat.
  void _release() {
    _session++;
    _stream?.cancel();
    _stream = null;
    _ticker?.cancel();
    _ticker = null;
    _window.clear();
    _sawInvalid = false;
    _declination = null;
    _isAskingNorth = false;
    // Pemanggil yang masih menunggu dilanjutkan, lalu melihat sesinya usai.
    if (_first case final first? when !first.isCompleted) first.complete();
    _first = null;
  }

  // Mendengarkan sensor dan memperbarui layar secara berkala.
  void _listen(int session, OrientationSource source) {
    _stream = source.watch().listen(
      (sample) => _accept(session, sample),
      onError: (Object error) => _fail(
        session,
        error is OrientationFailure ? error : OrientationFailure.platform,
      ),
      // Aliran tidak pernah berakhir selama sensor bekerja.
      onDone: () => _fail(session, OrientationFailure.platform),
    );
    _ticker = Timer.periodic(_publishEvery, (_) {
      if (_isCurrent(session)) state = AimState(reading: _reading());
    });
  }

  // Menerima satu bacaan.
  void _accept(int session, OrientationSample sample) {
    if (!_isCurrent(session)) return;
    final attitude = sample.attitude;
    if (attitude == null) {
      // Bacaan rusak membatalkan pengamatan yang sedang berjalan.
      _sawInvalid = true;
      _window.clear();
      return;
    }
    // Bacaan yang datang terlambat tidak menimpa yang lebih baru.
    if (_window.isNotEmpty &&
        !sample.measuredAt.isAfter(_window.last.sample.measuredAt)) {
      return;
    }
    _window.add((sample: sample, axis: attitude.cameraAxis));
    final oldest = sample.measuredAt.subtract(_policy.window);
    while (_window.first.sample.measuredAt.isBefore(oldest)) {
      _window.removeFirst();
    }
    if (_first case final first? when !first.isCompleted) first.complete();
  }

  // Mencatat kegagalan dan mematikan sensor.
  void _fail(int session, OrientationFailure failure) {
    if (!_isCurrent(session)) return;
    _release();
    state = AimState(failure: failure);
  }

  // Merata-ratakan jendela pengamatan. Null jika belum ada bacaan.
  AimReading? _reading() {
    if (_window.isEmpty) return null;
    final direction = AimDirection.mean([
      for (final entry in _window) entry.axis,
    ]);
    final last = _window.last.sample;
    return AimReading(
      depression: direction.depression,
      magneticHeading: direction.heading,
      declination: _declination,
      quality: switch (last.accuracy) {
        OrientationAccuracy.unknown => CompassQuality.unknown,
        OrientationAccuracy.unreliable => CompassQuality.unreliable,
        OrientationAccuracy.low => CompassQuality.low,
        OrientationAccuracy.medium => CompassQuality.medium,
        OrientationAccuracy.high => CompassQuality.high,
      },
      headingError: last.headingError,
      measuredAt: last.measuredAt,
      isStable: _isStable(),
    );
  }

  // Memeriksa goyangan selama jendela pengamatan.
  // Tenang tidak berarti benar: kompas bisa diam di arah yang salah.
  bool _isStable() {
    final policy = _policy;
    if (_window.length < policy.minReadings) return false;
    final span = _window.last.sample.measuredAt.difference(
      _window.first.sample.measuredAt,
    );
    if (span < policy.minWindowSpan) return false;
    final directions = [
      for (final entry in _window) AimDirection.of(entry.axis),
    ];
    final headings = [for (final direction in directions) ?direction.heading];
    return headings.length == directions.length &&
        linearSpread([for (final d in directions) d.depression]) <=
            policy.maxDepressionSpread &&
        headingSpread(headings) <= policy.maxHeadingSpread;
  }

  // Menanyakan utara sebenarnya sekali untuk setiap sesi.
  Future<void> _findNorth(GeographicCoordinate position) async {
    if (_stream == null || _declination != null || _isAskingNorth) return;
    final session = _session;
    _isAskingNorth = true;
    final declination = await ref
        .read(orientationSourceProvider)
        .declination(
          latitude: position.latitude,
          longitude: position.longitude,
        );
    if (!_isCurrent(session)) return;
    // Jika belum ada jawaban, ditanyakan lagi pada posisi berikutnya.
    _isAskingNorth = false;
    _declination = declination;
  }
}
