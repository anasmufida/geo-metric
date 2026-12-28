import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/map/map_config.dart';
import 'package:geo_metric/core/map/network_tiles.dart';
import 'package:geo_metric/core/map/tile_failure.dart';

// Gambar PNG 1 x 1 yang sah.
final png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9Q'
  'DwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;
  late HttpServer server;
  // Jawaban server, diganti oleh setiap tes.
  late FutureOr<void> Function(HttpRequest request) answer;
  final requests = <HttpRequest>[];

  setUpAll(() {
    // Pakai folder sementara, karena tes tidak punya folder cache HP.
    folder = Directory.systemTemp.createTempSync('geo_metric_tiles_');
    BuiltInMapCachingProvider.getOrCreateInstance(cacheDirectory: folder.path);
  });
  tearDownAll(() async {
    await BuiltInMapCachingProvider.getOrCreateInstance().destroy();
    folder.deleteSync(recursive: true);
  });
  setUp(() async {
    requests.clear();
    // Server hanya ada di komputer ini, bukan server peta publik.
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      requests.add(request);
      await answer(request);
    });
  });
  tearDown(() => server.close(force: true));

  // Memuat satu tile dan mengembalikan galatnya, atau null jika berhasil.
  Future<Object?> load({
    Duration timeout = const Duration(seconds: 5),
    int? port,
  }) async {
    final tiles = NetworkTiles.create(timeout: timeout);
    final layer = TileLayer(
      urlTemplate:
          'http://127.0.0.1:${port ?? server.port}/{z}/{y}/{x}?token={token}',
      additionalOptions: const {'token': 'kunci-rahasia'},
      tileProvider: tiles,
    );
    final result = Completer<Object?>();
    tiles
        .getImageWithCancelLoadingSupport(
          const TileCoordinates(3, 2, 5),
          layer,
          Completer<void>().future,
        )
        .resolve(ImageConfiguration.empty)
        .addListener(
          ImageStreamListener((image, _) {
            image.dispose();
            result.complete(null);
          }, onError: (error, _) => result.complete(error)),
        );
    final error = await result.future;
    await tiles.dispose();
    return error;
  }

  void reply(int status, List<int> body, {String type = 'image/png'}) {
    answer = (request) {
      request.response
        ..statusCode = status
        ..headers.set('content-type', type)
        // Server tile sungguhan selalu mengirim tanggal.
        ..headers.date = DateTime.now()
        ..add(body);
      return request.response.close();
    };
  }

  void replyError(int status, int code) => reply(
    status,
    utf8.encode('{"error":{"code":$code,"message":"Galat"}}'),
    type: 'application/json',
  );

  test('tile berhasil, urutan z, y, x dan nama aplikasi benar', () async {
    reply(200, png);
    expect(await load(), isNull);
    expect(requests.single.uri.path, '/5/2/3');
    expect(requests.single.headers.value('user-agent'), MapConfig.userAgent);
  });

  // Esri mengirim galat ini dengan status 200.
  for (final (code, failure) in const [
    (498, TileFailure.unauthorized),
    (499, TileFailure.unauthorized),
    (403, TileFailure.forbidden),
    (429, TileFailure.rateLimited),
    (500, TileFailure.server),
  ]) {
    test('status 200 berisi galat $code dikenali', () async {
      replyError(200, code);
      expect(await load(), failure);
    });
  }

  for (final (status, failure) in const [
    (401, TileFailure.unauthorized),
    (403, TileFailure.forbidden),
    (404, TileFailure.unknown),
    (429, TileFailure.rateLimited),
    (500, TileFailure.server),
  ]) {
    test('status $status dikenali', () async {
      replyError(status, status);
      expect(await load(), failure);
    });
  }

  test('pesan galat tidak disimpan sebagai tile', () async {
    replyError(200, 498);
    expect(await load(), TileFailure.unauthorized);
    reply(200, png);
    expect(await load(), isNull);
    // Permintaan kedua tetap sampai ke server.
    expect(requests, hasLength(2));
  });

  test('gambar rusak dikenali sebagai penyebab lain', () async {
    reply(200, const [1, 2, 3]);
    expect(await load(), TileFailure.unknown);
  });

  test('server mati dikenali sebagai masalah jaringan', () async {
    final port = server.port;
    await server.close(force: true);
    expect(await load(port: port), TileFailure.network);
  });

  test('batas waktu mencakup server yang diam', () async {
    answer = (_) {};
    expect(
      await load(timeout: const Duration(milliseconds: 300)),
      TileFailure.timeout,
    );
  });

  test('batas waktu mencakup isi yang berhenti di tengah', () async {
    answer = (request) async {
      request.response
        ..headers.contentLength = png.length
        ..add(png.sublist(0, 10));
      await request.response.flush();
    };
    expect(
      await load(timeout: const Duration(milliseconds: 300)),
      TileFailure.timeout,
    );
  });

  test('batas waktu menyambung dikenali', () {
    expect(
      TileFailure.from(
        const SocketException('HTTP connection timed out after 0:00:15'),
      ),
      TileFailure.timeout,
    );
  });

  test('galat tidak pernah memuat kunci', () async {
    for (final status in [200, 401, 404, 500]) {
      replyError(status, 498);
      expect('${await load()}', isNot(contains('kunci-rahasia')));
    }
  });
}
