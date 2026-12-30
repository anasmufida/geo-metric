import '../../../../core/geospatial/estimation/estimation_failure.dart';
import '../../../../core/geospatial/estimation/ground_distance.dart';
import '../../../../core/geospatial/estimation/offset_estimate.dart';
import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/orientation/angles.dart';
import 'aim_reading.dart';
import 'device_fix.dart';
import 'offset_policy.dart';
import 'photo_offset.dart';

// Kesimpulan mutu, dari yang paling baik ke yang paling ketat.
enum OffsetStatus {
  // Semua syarat terpenuhi.
  valid,
  // Boleh dipakai, tetapi ada yang perlu diperhatikan.
  warning,
  // Belum bisa, cukup ditunggu atau dikalibrasi.
  waiting,
  // Bidikan atau tingginya harus diubah.
  invalid,
}

// Hal yang ditemukan saat memeriksa. Yang ditulis lebih dulu lebih mendesak.
enum OffsetIssue {
  // Tinggi lensa di luar rentang yang masuk akal.
  badHeight(OffsetStatus.invalid),
  // Belum ada bacaan arah, atau bacaannya sudah lama.
  noAim(OffsetStatus.waiting),
  staleAim(OffsetStatus.waiting),
  // Kompas perlu dikalibrasi.
  compassUnreliable(OffsetStatus.waiting),
  compassErrorTooLarge(OffsetStatus.waiting),
  // Kamera mendatar atau ke atas.
  notDownward(OffsetStatus.invalid),
  // Kamera terlalu menunduk.
  tooSteep(OffsetStatus.invalid),
  // Objek terlalu jauh, menurut sudut atau menurut jaraknya.
  tooFar(OffsetStatus.invalid),
  // HP masih bergerak.
  unstable(OffsetStatus.waiting),
  // Posisi HP belum ada, sudah lama, atau hanya perkiraan.
  noPosition(OffsetStatus.waiting),
  stalePosition(OffsetStatus.waiting),
  approximatePosition(OffsetStatus.waiting),
  // Selisih ke utara sebenarnya belum diketahui.
  noTrueNorth(OffsetStatus.waiting),
  // Letak HP atau objek di luar wilayah kerja.
  outsideArea(OffsetStatus.invalid),
  // Tinggi lensa masih nilai awal.
  heightUnchecked(OffsetStatus.warning),
  // Mutu kompas rendah, galatnya besar, atau tidak diketahui.
  compassLow(OffsetStatus.warning),
  compassErrorLarge(OffsetStatus.warning),
  compassUnknown(OffsetStatus.warning),
  // Objek cukup jauh, sehingga sudut kecil sangat berpengaruh.
  far(OffsetStatus.warning),
  // Akurasi GPS buruk.
  weakPosition(OffsetStatus.warning);

  // Setiap temuan membawa akibatnya.
  const OffsetIssue(this.status);

  // Akibat temuan ini.
  final OffsetStatus status;
}

// Hasil pemeriksaan semua syarat pada satu saat.
class OffsetAssessment {
  // Dibuat lewat factory di bawah.
  const OffsetAssessment._({
    required this.issues,
    required this.distance,
    required this.offset,
    required this.target,
  });

  // Memeriksa semua syarat sekaligus. Yang paling ketat menentukan hasilnya.
  factory OffsetAssessment.of({
    required DeviceFix? fix,
    required bool isApproximate,
    required AimReading? aim,
    required double height,
    required bool isHeightChecked,
    required DateTime now,
    OffsetPolicy policy = const OffsetPolicy(),
  }) {
    final issues = <OffsetIssue>{
      if (!policy.acceptsHeight(height))
        OffsetIssue.badHeight
      else if (!isHeightChecked)
        OffsetIssue.heightUnchecked,
      if (aim == null) OffsetIssue.noAim else ..._aimIssues(aim, now, policy),
      ..._positionIssues(fix, isApproximate, now),
    };
    // Jarak tetap ditampilkan walaupun arahnya belum siap.
    double? distance;
    if (aim != null && !issues.contains(OffsetIssue.badHeight)) {
      try {
        distance = groundDistance(height: height, depression: aim.depression);
        if (aim.depression < policy.minDepression ||
            distance > policy.maxDistance) {
          issues.add(OffsetIssue.tooFar);
        } else if (aim.depression < policy.clearDepression ||
            distance > policy.clearDistance) {
          issues.add(OffsetIssue.far);
        }
      } on EstimationFailure {
        // Sudutnya sudah dilaporkan sebagai temuan.
      }
    }
    PhotoOffset? offset;
    GeographicCoordinate? target;
    if (fix != null && aim != null && !issues.any(_isBlocking)) {
      try {
        final estimate = _estimate(fix, aim, height);
        target = estimate.target;
        offset = _record(
          fix,
          aim,
          height,
          estimate,
          hasWarning: issues.isNotEmpty,
        );
      } on EstimationFailure {
        issues.add(OffsetIssue.outsideArea);
      }
    }
    return OffsetAssessment._(
      issues: Set.unmodifiable(
        issues.toList()..sort((a, b) => a.index.compareTo(b.index)),
      ),
      distance: distance,
      offset: offset,
      target: target,
    );
  }

  // Memeriksa bacaan sensor.
  static Iterable<OffsetIssue> _aimIssues(
    AimReading aim,
    DateTime now,
    OffsetPolicy policy,
  ) sync* {
    final age = now.difference(aim.measuredAt);
    if (age > policy.maxReadingAge) yield OffsetIssue.staleAim;
    switch (aim.quality) {
      case CompassQuality.unreliable:
        yield OffsetIssue.compassUnreliable;
      case CompassQuality.low:
        yield OffsetIssue.compassLow;
      case CompassQuality.unknown:
        yield OffsetIssue.compassUnknown;
      case CompassQuality.medium || CompassQuality.high:
        break;
    }
    if (aim.headingError case final error?) {
      if (error > policy.maxHeadingError) {
        yield OffsetIssue.compassErrorTooLarge;
      } else if (error > policy.clearHeadingError) {
        yield OffsetIssue.compassErrorLarge;
      }
    }
    if (!aim.depression.isFinite || aim.depression <= 0) {
      yield OffsetIssue.notDownward;
    } else if (aim.depression > policy.maxDepression ||
        aim.magneticHeading == null) {
      yield OffsetIssue.tooSteep;
    }
    if (!aim.isStable) yield OffsetIssue.unstable;
    if (aim.declination == null) yield OffsetIssue.noTrueNorth;
  }

  // Memeriksa posisi HP.
  static Iterable<OffsetIssue> _positionIssues(
    DeviceFix? fix,
    bool isApproximate,
    DateTime now,
  ) sync* {
    if (isApproximate) yield OffsetIssue.approximatePosition;
    if (fix == null) {
      yield OffsetIssue.noPosition;
      return;
    }
    if (!fix.isFreshAt(now)) yield OffsetIssue.stalePosition;
    if (fix.isWeak) yield OffsetIssue.weakPosition;
  }

  // Tanda temuan yang melarang memotret.
  static bool _isBlocking(OffsetIssue issue) =>
      issue.status.index > OffsetStatus.warning.index;

  // Arah dari utara sebenarnya. Deklinasi hanya ditambahkan di sini.
  static double _trueHeading(AimReading aim) =>
      normalizeHeading(aim.magneticHeading! + aim.declination!);

  // Menghitung letak objek.
  static OffsetEstimate _estimate(
    DeviceFix fix,
    AimReading aim,
    double height,
  ) => OffsetEstimate.compute(
    device: fix.position,
    height: height,
    depression: aim.depression,
    trueHeading: _trueHeading(aim),
  );

  // Menyusun catatan yang akan disimpan bersama foto.
  static PhotoOffset _record(
    DeviceFix fix,
    AimReading aim,
    double height,
    OffsetEstimate estimate, {
    required bool hasWarning,
  }) => PhotoOffset(
    device: fix.position,
    height: height,
    depression: aim.depression,
    distance: estimate.distance,
    magneticHeading: aim.magneticHeading!,
    declination: aim.declination!,
    trueHeading: _trueHeading(aim),
    convergence: estimate.convergence,
    gridHeading: estimate.gridHeading,
    zone: estimate.zone,
    quality: aim.quality,
    headingError: aim.headingError,
    aimedAt: aim.measuredAt,
    hasWarning: hasWarning,
    version: PhotoOffset.currentVersion,
  );

  // Semua temuan, dari yang paling mendesak. Kosong berarti tidak ada.
  final Set<OffsetIssue> issues;

  // Jarak mendatar dalam meter. Null jika sudutnya tidak bisa dihitung.
  final double? distance;

  // Catatan estimasi. Null jika belum boleh dipakai.
  final PhotoOffset? offset;

  // Letak objek. Null jika belum boleh dipakai.
  final GeographicCoordinate? target;

  // Kesimpulan dari temuan yang paling ketat.
  OffsetStatus get status => issues.fold(
    OffsetStatus.valid,
    (worst, issue) => issue.status.index > worst.index ? issue.status : worst,
  );

  // Temuan yang ditampilkan: paling ketat dulu, lalu paling mendesak.
  OffsetIssue? get mainIssue {
    if (issues.isEmpty) return null;
    // Sudut dan tinggi yang salah tidak akan membaik dengan menunggu.
    return issues.firstWhere((issue) => issue.status == status);
  }

  // Tanda foto estimasi boleh diambil sekarang.
  bool get canCapture => offset != null;
}
