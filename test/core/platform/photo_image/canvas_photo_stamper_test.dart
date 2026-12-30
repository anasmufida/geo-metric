import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/platform/photo_image/canvas_photo_stamper.dart';
import 'package:geo_metric/core/platform/photo_image/photo_stamper.dart';
import 'package:image/image.dart' as img;

import '../../../shared/widgets/widget_tester_helper.dart';

// Baris contoh, bukan hasil pengukuran.
const lines = <StampLine>[
  (text: 'GPS langsung   ± 3 m', style: StampStyle.status),
  (text: '-7.700000, 110.350000', style: StampStyle.main),
  (text: 'TM-3 49.1   E 293768   N 648519 m', style: StampStyle.detail),
  (text: '29 Des 2026, 08.12 WIB', style: StampStyle.detail),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFont);

  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('geo_metric_cap_'));
  tearDown(() => folder.deleteSync(recursive: true));

  // Foto buatan: kiri atas merah, kanan atas hijau, bawah biru.
  String photo(int width, int height, {int? orientation, bool gps = false}) {
    final image = img.Image(width: width, height: height);
    for (final pixel in image) {
      if (pixel.y >= height / 2) {
        pixel.setRgb(0, 0, 255);
      } else if (pixel.x < width / 2) {
        pixel.setRgb(255, 0, 0);
      } else {
        pixel.setRgb(0, 255, 0);
      }
    }
    if (orientation != null) image.exif.imageIfd.orientation = orientation;
    if (gps) image.exif.gpsIfd.data[1] = img.IfdValueAscii('S');
    final file = File('${folder.path}/$width-$height-$orientation.jpg');
    file.writeAsBytesSync(img.encodeJpg(image, quality: 95));
    return file.path;
  }

  Future<(StampedImage, img.Image)> stamp(String path) async {
    final result = await const CanvasPhotoStamper().stamp(path, lines);
    final image = img.decodeJpg(result.bytes)!;
    expect((image.width, image.height), (result.width, result.height));
    return (result, image);
  }

  // Warna yang paling kuat di satu titik.
  String colorAt(img.Image image, double x, double y) {
    final pixel = image.getPixel(
      (image.width * x).round(),
      (image.height * y).round(),
    );
    final values = {'merah': pixel.r, 'hijau': pixel.g, 'biru': pixel.b};
    return (values.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
        .first
        .key;
  }

  test('keterangan benar-benar masuk ke piksel foto', () async {
    final (_, image) = await stamp(photo(600, 800));
    expect((image.width, image.height), (600, 800));
    // Bagian atas tidak berubah dan tidak tercermin.
    expect(colorAt(image, 0.1, 0.1), 'merah');
    expect(colorAt(image, 0.9, 0.1), 'hijau');
    // Tepi panel gelap, sedangkan tulisannya terang.
    final edge = image.getPixel(40, 760);
    expect(edge.luminance, lessThan(80));
    var bright = 0;
    for (var y = 600; y < 780; y++) {
      for (var x = 40; x < 560; x++) {
        if (image.getPixel(x, y).luminance > 200) bright++;
      }
    }
    expect(bright, greaterThan(500));
  });

  test('foto mendatar memakai panel di kiri bawah', () async {
    final (_, image) = await stamp(photo(800, 600));
    expect((image.width, image.height), (800, 600));
    expect(image.getPixel(40, 560).luminance, lessThan(80));
    // Sisi kanan bawah tetap bagian foto.
    expect(colorAt(image, 0.95, 0.9), 'biru');
  });

  test('arah EXIF ditegakkan, lalu EXIF dibuang', () async {
    // Nilai 6 berarti foto harus diputar 90 derajat searah jarum jam.
    final path = photo(800, 600, orientation: 6, gps: true);
    final (result, image) = await stamp(path);
    expect((image.width, image.height), (600, 800));
    // Setelah diputar, biru di kiri, merah di kanan atas.
    expect(colorAt(image, 0.1, 0.1), 'biru');
    expect(colorAt(image, 0.9, 0.1), 'merah');
    final exif = img.decodeJpgExif(result.bytes);
    expect(exif?.imageIfd.hasOrientation ?? false, isFalse);
    expect(exif?.gpsIfd.isEmpty ?? true, isTrue);
  });

  test('foto besar diperkecil dengan perbandingan tetap', () async {
    final (result, _) = await stamp(photo(3000, 4000));
    expect((result.width, result.height), (1920, 2560));
  });

  test('foto besar yang diputar EXIF tetap berbanding benar', () async {
    final (result, _) = await stamp(photo(4000, 3000, orientation: 6));
    expect((result.width, result.height), (1920, 2560));
  });

  test('foto kecil tidak diperbesar', () async {
    final (result, _) = await stamp(photo(300, 400));
    expect((result.width, result.height), (300, 400));
  });

  test('berkas rusak, kosong, atau hilang ditolak', () async {
    final broken = File('${folder.path}/rusak.jpg')
      ..writeAsBytesSync(Uint8List.fromList([0xFF, 0xD8, 0, 1, 2]));
    final empty = File('${folder.path}/kosong.jpg')..createSync();
    for (final path in [broken.path, empty.path, '${folder.path}/tidak ada']) {
      await expectLater(
        const CanvasPhotoStamper().stamp(path, lines),
        throwsA(isA<StampFailure>()),
      );
    }
  });
}
