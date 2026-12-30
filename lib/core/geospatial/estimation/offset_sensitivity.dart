import 'dart:math';

import '../orientation/angles.dart';

// Pergeseran jarak dalam meter jika tinggi lensa salah sejauh heightError.
// Turunan jarak terhadap tinggi adalah kotangen sudut.
double distanceShiftByHeight({
  required double depression,
  required double heightError,
}) => heightError / tan(toRadians(depression));

// Pergeseran jarak dalam meter jika sudut salah sejauh angleError derajat.
// Tandanya negatif, karena menunduk lebih dalam memperpendek jarak.
// Pendekatan garis lurus, hanya layak untuk galat yang kecil.
double distanceShiftByAngle({
  required double height,
  required double depression,
  required double angleError,
}) {
  final sine = sin(toRadians(depression));
  return -height / (sine * sine) * toRadians(angleError);
}

// Pergeseran ke samping dalam meter jika arah salah sejauh headingError.
double sidewaysShift({
  required double distance,
  required double headingError,
}) => distance * toRadians(headingError);
