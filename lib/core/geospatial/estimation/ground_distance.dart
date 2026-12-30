import 'dart:math';

import '../orientation/angles.dart';
import 'estimation_failure.dart';

// Memeriksa tinggi dan sudut sebelum dipakai dalam rumus.
void _check(double height, double depression) {
  if (!height.isFinite || height <= 0) throw EstimationFailure.invalidHeight;
  if (!depression.isFinite) throw EstimationFailure.invalidAngle;
  if (depression <= 0) throw EstimationFailure.notDownward;
  if (depression >= 90) throw EstimationFailure.vertical;
}

// Jarak mendatar dari HP ke titik di tanah datar, dalam meter.
double groundDistance({required double height, required double depression}) {
  _check(height, depression);
  return height / tan(toRadians(depression));
}

// Jarak miring dari lensa ke titik di tanah datar, dalam meter.
double slantDistance({required double height, required double depression}) {
  _check(height, depression);
  return height / sin(toRadians(depression));
}
