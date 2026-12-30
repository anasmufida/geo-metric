import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/platform/photo_image/engine_photo_resizer.dart';
import 'package:geo_metric/core/platform/photo_image/photo_resizer.dart';
import 'package:image/image.dart' as img;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('geo_metric_rsz_'));
  tearDown(() => folder.deleteSync(recursive: true));

  Future<img.Image> resize(int width, int height) async {
    final file = File(
      '${folder.path}/asli.jpg',
    )..writeAsBytesSync(img.encodeJpg(img.Image(width: width, height: height)));
    final before = file.readAsBytesSync();
    final bytes = await const EnginePhotoResizer().resize(file.path);
    // Berkas asli tidak pernah ditulis.
    expect(file.readAsBytesSync(), before);
    return img.decodeJpg(bytes)!;
  }

  test('foto besar dikecilkan tanpa mengubah perbandingan sisi', () async {
    final result = await resize(1920, 2560);
    expect((result.width, result.height), (960, 1280));
  });

  test('foto kecil tidak diperbesar', () async {
    final result = await resize(300, 200);
    expect((result.width, result.height), (300, 200));
  });

  test('berkas rusak dan berkas hilang', () async {
    final broken = File('${folder.path}/rusak.jpg')..writeAsStringSync('bukan');
    for (final path in [broken.path, '${folder.path}/tidak-ada.jpg']) {
      await expectLater(
        const EnginePhotoResizer().resize(path),
        throwsA(isA<ResizeFailure>()),
      );
    }
  });
}
