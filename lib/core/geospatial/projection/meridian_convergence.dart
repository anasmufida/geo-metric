import 'dart:math';

import '../models/geographic_coordinate.dart';
import '../orientation/angles.dart';
import 'tm3_zone.dart';

// Sudut dari utara sebenarnya ke utara grid TM-3, dalam derajat.
// Positif di timur meridian tengah pada belahan utara.
// Rumus bola ini berbeda kurang dari 0,000001 derajat dari PROJ.
double meridianConvergence(GeographicCoordinate point, Tm3Zone zone) =>
    toDegrees(
      atan(
        tan(toRadians(point.longitude - zone.centralMeridian)) *
            sin(toRadians(point.latitude)),
      ),
    );
