import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/map/tile_failure.dart';

// Hasil yang diberikan untuk satu tile.
enum TileResult {
  loaded,
  failed,
  pending,
  offline(TileFailure.network),
  timeout(TileFailure.timeout),
  unauthorized(TileFailure.unauthorized),
  forbidden(TileFailure.forbidden),
  rateLimited(TileFailure.rateLimited),
  server(TileFailure.server);

  const TileResult([this.failure = TileFailure.unknown]);

  // Galat yang dikirim, hanya dipakai oleh hasil yang gagal.
  final TileFailure failure;
}

// Pengambil tile tiruan, tidak pernah memakai internet.
class FakeTiles extends TileProvider {
  FakeTiles(this.resultOf);

  // Semua tile berhasil.
  factory FakeTiles.loaded() => FakeTiles((_) => TileResult.loaded);

  // Menentukan hasil untuk alamat tertentu.
  final TileResult Function(String url) resultOf;

  // Alamat yang diminta peta.
  final urls = <String>[];

  bool isDisposed = false;

  static late ui.Image _image;

  // Gambar 1 x 1 dibuat sebelum tes berjalan.
  static Future<void> prepare() async {
    _image = await createTestImage(cache: false);
  }

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    final url = getTileUrl(coordinates, options);
    urls.add(url);
    return _FakeImage(resultOf(url));
  }

  @override
  Future<void> dispose() async {
    isDisposed = true;
    super.dispose();
  }
}

// Setiap objek dianggap berbeda, jadi tidak ada hasil lama di cache gambar.
class _FakeImage extends ImageProvider<_FakeImage> {
  _FakeImage(this.result);

  final TileResult result;

  @override
  Future<_FakeImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_FakeImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(switch (result) {
        TileResult.loaded => SynchronousFuture(
          ImageInfo(image: FakeTiles._image.clone()),
        ),
        TileResult.pending => Completer<ImageInfo>().future,
        _ => Future.error(result.failure),
      });
}
