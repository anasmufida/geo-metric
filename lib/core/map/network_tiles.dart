import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';

import 'map_config.dart';
import 'tile_failure.dart';

// Pengambil tile dari internet dengan batas waktu dan penyebab galat yang jelas.
class NetworkTiles extends NetworkTileProvider {
  // Constructor internal. Pemakai memanggil NetworkTiles.create.
  NetworkTiles._({required this.timeout, required super.cachingProvider})
    : super(
        headers: {'User-Agent': MapConfig.userAgent},
        // Balasan gagal dianggap gagal, walau isinya berupa gambar.
        attemptDecodeOfHttpErrorResponses: false,
      );

  // Batas waktu satu tile, dari meminta sampai gambarnya siap.
  final Duration timeout;

  // Membuat pengambil tile. Batas waktu bisa dipendekkan saat tes.
  static NetworkTiles create({
    Duration timeout = MapConfig.tileTimeout,
  }) => HttpOverrides.runWithHttpOverrides(
    () => NetworkTiles._(
      timeout: timeout,
      cachingProvider: _CheckedCache(
        // Simpan tile sesuai masa berlaku yang dikirim server.
        BuiltInMapCachingProvider.getOrCreateInstance(
          maxCacheSize: MapConfig.cacheSize,
        ),
      ),
    ),
    // Aturan ini hanya berlaku untuk pengambil tile, bukan seluruh aplikasi.
    _TileHttpOverrides(timeout),
  );

  // Membungkus setiap gambar tile agar galatnya aman dan jelas.
  @override
  ImageProvider getImageWithCancelLoadingSupport(
    TileCoordinates coordinates,
    TileLayer options,
    Future<void> cancelLoading,
  ) => _GuardedTileImage(
    super.getImageWithCancelLoadingSupport(coordinates, options, cancelLoading),
    timeout,
  );
}

// Memberi batas waktu menyambung, agar sambungan macet segera dilepas.
class _TileHttpOverrides extends HttpOverrides {
  // Batas waktu wajib dikirim.
  _TileHttpOverrides(this.timeout);

  // Batas waktu menyambung ke server.
  final Duration timeout;

  // Membuat klien HTTP dengan batas waktu.
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)..connectionTimeout = timeout;
}

// Cache yang menolak pesan galat. Esri mengirim galat dengan status 200,
// jadi isinya harus diperiksa sebelum disimpan sebagai gambar.
class _CheckedCache implements MapCachingProvider {
  // Cache asli wajib dikirim.
  const _CheckedCache(this._cache);

  // Cache bawaan flutter_map.
  final MapCachingProvider _cache;

  // Ikuti kemampuan cache asli.
  @override
  bool get isSupported => _cache.isSupported;

  // Pembacaan tidak diubah.
  @override
  Future<CachedMapTile?> getTile(String url) => _cache.getTile(url);

  // Bukan async, supaya galat langsung menghentikan pemuatan tile ini.
  @override
  Future<void> putTile({
    required String url,
    required CachedMapTileMetadata metadata,
    Uint8List? bytes,
  }) {
    final code = bytes == null ? null : _errorCodeOf(bytes);
    if (code != null) throw TileFailure.fromCode(code);
    return _cache.putTile(url: url, metadata: metadata, bytes: bytes);
  }

  // Membaca kode dari {"error":{"code":498}}. Hasilnya null untuk gambar.
  static int? _errorCodeOf(Uint8List bytes) {
    // Gambar tidak pernah diawali kurung kurawal.
    if (bytes.isEmpty || bytes.first != 0x7B) return null;
    try {
      return switch (jsonDecode(utf8.decode(bytes))) {
        {'error': {'code': final int code}} => code,
        _ => 0,
      };
    } on FormatException {
      // Bukan gambar dan bukan JSON yang utuh.
      return 0;
    }
  }
}

// Gambar tile yang dibatasi waktu dan galatnya tidak memuat URL.
class _GuardedTileImage extends ImageProvider<_GuardedTileImage> {
  // Kedua data wajib dikirim.
  const _GuardedTileImage(this._image, this._timeout);

  // Gambar asli dari flutter_map. Cache memori tetap diurus olehnya.
  final ImageProvider _image;

  // Batas waktu keseluruhan.
  final Duration _timeout;

  // Pembungkus ini memakai dirinya sendiri sebagai kunci.
  @override
  Future<_GuardedTileImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  // Lewati cache memori, karena gambar asli sudah disimpan di sana.
  @override
  void resolveStreamForKey(
    ImageConfiguration configuration,
    ImageStream stream,
    _GuardedTileImage key,
    ImageErrorListener handleError,
  ) {
    final loading = _load(configuration);
    final completer = OneFrameImageStreamCompleter(loading);
    // Tahan sampai pemuatan selesai, walau tile sudah keluar layar.
    final handle = completer.keepAlive();
    loading.then((_) => handle.dispose(), onError: (_) => handle.dispose());
    stream.setCompleter(completer);
  }

  // Menunggu gambar asli, paling lama selama batas waktu.
  Future<ImageInfo> _load(ImageConfiguration configuration) {
    final result = Completer<ImageInfo>();
    final stream = _image.resolve(configuration);
    late final ImageStreamListener listener;
    // Tetap mendengarkan setelah batas waktu lewat. Galat yang terlambat tidak
    // boleh dicetak Flutter, karena teksnya bisa memuat kunci.
    listener = ImageStreamListener(
      (image, _) {
        stream.removeListener(listener);
        // Gambar yang terlambat langsung dilepas dari memori.
        result.isCompleted ? image.dispose() : result.complete(image);
      },
      onError: (error, _) {
        stream.removeListener(listener);
        if (!result.isCompleted) result.completeError(TileFailure.from(error));
      },
    );
    stream.addListener(listener);
    // Hitung waktu dari permintaan sampai gambar siap.
    final timer = Timer(_timeout, () {
      if (!result.isCompleted) result.completeError(TileFailure.timeout);
    });
    return result.future.whenComplete(timer.cancel);
  }
}
