import 'dart:async';
import 'dart:typed_data';

import 'package:geo_metric/core/platform/photo_image/photo_stamper.dart';

// Pencetak tiruan. Mencatat tulisan tanpa mengolah gambar.
class FakePhotoStamper implements PhotoStamper {
  bool isBroken = false;
  Completer<void>? gate;
  final paths = <String>[];
  final stamps = <List<StampLine>>[];

  @override
  Future<StampedImage> stamp(String path, List<StampLine> lines) async {
    paths.add(path);
    stamps.add(lines);
    await gate?.future;
    if (isBroken) throw const StampFailure();
    return (bytes: Uint8List.fromList([1, 2, 3]), width: 30, height: 40);
  }
}
