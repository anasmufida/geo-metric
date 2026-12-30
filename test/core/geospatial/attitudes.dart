import 'dart:math';

import 'package:geo_metric/core/geospatial/orientation/device_attitude.dart';

typedef _Quaternion = (double, double, double, double);

// Perputaran angle derajat pada satu sumbu.
_Quaternion _turn(double x, double y, double z, double angle) {
  final half = angle * pi / 360;
  return (x * sin(half), y * sin(half), z * sin(half), cos(half));
}

// Menjalankan b lebih dulu, lalu a.
_Quaternion _then(_Quaternion a, _Quaternion b) {
  final (ax, ay, az, aw) = a;
  final (bx, by, bz, bw) = b;
  return (
    aw * bx + ax * bw + ay * bz - az * by,
    aw * by - ax * bz + ay * bw + az * bx,
    aw * bz + ax * by - ay * bx + az * bw,
    aw * bw - ax * bx - ay * by - az * bz,
  );
}

// Orientasi HP buatan yang membidik arah dan sudut tertentu.
// Roll memutar HP pada garis bidiknya, misalnya 90 untuk layar mendatar.
DeviceAttitude aimed({
  required double heading,
  required double depression,
  double roll = 0,
}) {
  final (x, y, z, w) = _then(
    // Menghadap ke arah yang diminta, searah jarum jam dari utara.
    _turn(0, 0, 1, -heading),
    _then(
      // Berdiri tegak, lalu menunduk.
      _turn(1, 0, 0, 90 - depression),
      _turn(0, 0, 1, roll),
    ),
  );
  return DeviceAttitude.tryParse(x, y, z, w)!;
}
