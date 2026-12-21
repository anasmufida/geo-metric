import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

// Menggeser dan memperbesar peta sampai semua titik terlihat.
void fitPoints(
  MapController controller,
  List<LatLng> points, {
  required EdgeInsets padding,
  required double maxZoom,
}) {
  // Peta pendek tetap menyisakan sepertiga tinggi untuk titiknya.
  final limit = controller.camera.nonRotatedSize.height / 3;
  controller.fitCamera(
    CameraFit.coordinates(
      coordinates: points,
      padding: padding.copyWith(
        top: min(padding.top, limit),
        bottom: min(padding.bottom, limit),
      ),
      maxZoom: maxZoom,
    ),
  );
}
