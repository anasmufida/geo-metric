import 'dart:math';

import 'angles.dart';
import 'device_attitude.dart';

// Arah bidik kamera: seberapa menunduk dan menghadap ke mana.
class AimDirection {
  // Dibuat lewat factory di bawah.
  const AimDirection._({required this.depression, required this.heading});

  // Menghitung dari vektor arah kamera. Panjang vektornya tidak berpengaruh.
  factory AimDirection.of(Vector3 axis) {
    final (:east, :north, :up) = axis;
    final horizontal = sqrt(east * east + north * north);
    return AimDirection._(
      depression: toDegrees(atan2(-up, horizontal)),
      // Bidikan yang hampir tegak tidak punya arah mendatar.
      heading: horizontal < _minHorizontal
          ? null
          : normalizeHeading(toDegrees(atan2(east, north))),
    );
  }

  // Menghitung satu arah dari beberapa bacaan dengan merata-ratakan
  // vektornya. Arah 359 dan 1 derajat jadi tidak dirata-rata menjadi 180.
  factory AimDirection.mean(Iterable<Vector3> axes) {
    var east = 0.0;
    var north = 0.0;
    var up = 0.0;
    var count = 0;
    for (final axis in axes) {
      east += axis.east;
      north += axis.north;
      up += axis.up;
      count++;
    }
    return AimDirection.of((
      east: east / count,
      north: north / count,
      up: up / count,
    ));
  }

  // Panjang mendatar terkecil, setara sekitar 1 derajat dari tegak lurus.
  static const _minHorizontal = 0.02;

  // Sudut dari garis mendatar dalam derajat. Positif ke arah tanah.
  final double depression;

  // Arah searah jarum jam dari utara. Null jika bidikan hampir tegak.
  final double? heading;
}
