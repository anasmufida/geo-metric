import 'dart:math';

import '../models/geographic_coordinate.dart';
import '../models/geospatial_failure.dart';
import '../models/projected_coordinate.dart';
import '../orientation/angles.dart';
import '../projection/meridian_convergence.dart';
import '../projection/tm3_transformer.dart';
import '../projection/tm3_zone.dart';
import 'estimation_failure.dart';
import 'ground_distance.dart';

// Perkiraan letak titik di tanah yang dibidik kamera.
// Bukan hasil GPS, dan hanya berlaku jika tanahnya datar.
class OffsetEstimate {
  // Dibuat lewat factory di bawah.
  const OffsetEstimate._({
    required this.distance,
    required this.convergence,
    required this.gridHeading,
    required this.device,
    required this.projectedTarget,
    required this.target,
  });

  // Menghitung letak objek dari letak HP, tinggi lensa, dan arah bidik.
  // Arahnya wajib dari utara sebenarnya, bukan dari utara magnetik.
  factory OffsetEstimate.compute({
    required GeographicCoordinate device,
    required double height,
    required double depression,
    required double trueHeading,
  }) {
    if (!trueHeading.isFinite) throw EstimationFailure.invalidAngle;
    final distance = groundDistance(height: height, depression: depression);
    try {
      // HP dan objek selalu memakai zona yang sama, yaitu zona HP.
      final zone = Tm3Zone.forCoordinate(device);
      final origin = Tm3Transformer.project(device, zone);
      final convergence = meridianConvergence(device, zone);
      final gridHeading = normalizeHeading(trueHeading - convergence);
      final angle = toRadians(gridHeading);
      // Jarak tanah dianggap sama dengan jarak grid. Bedanya paling besar
      // 2,5 mm untuk jarak 10 meter.
      final end = ProjectedCoordinate(
        easting: origin.easting + distance * sin(angle),
        northing: origin.northing + distance * cos(angle),
        zone: zone,
      );
      final target = Tm3Transformer.unproject(end);
      // Objek yang jatuh di luar wilayah kerja ditolak.
      Tm3Zone.forCoordinate(target);
      return OffsetEstimate._(
        distance: distance,
        convergence: convergence,
        gridHeading: gridHeading,
        device: origin,
        projectedTarget: end,
        target: target,
      );
    } on GeospatialFailure {
      throw EstimationFailure.outsideArea;
    }
  }

  // Jarak mendatar dalam meter.
  final double distance;

  // Sudut dari utara sebenarnya ke utara grid, dalam derajat.
  final double convergence;

  // Arah dari utara grid, dalam derajat.
  final double gridHeading;

  // Letak HP dalam meter TM-3.
  final ProjectedCoordinate device;

  // Letak objek dalam meter TM-3.
  final ProjectedCoordinate projectedTarget;

  // Letak objek dalam derajat WGS84, tanpa pembulatan.
  final GeographicCoordinate target;

  // Zona yang dipakai untuk menghitung.
  Tm3Zone get zone => device.zone;
}
