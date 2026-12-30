import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_method.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';
import 'package:geo_metric/features/report/data/kmz/kmz_archive.dart';
import 'package:geo_metric/features/report/data/pdf/report_pdf.dart';
import 'package:geo_metric/features/report/data/qr/qr_encoder.dart';
import 'package:geo_metric/features/report/domain/location_link.dart';
import 'package:geo_metric/features/report/domain/models/report_photo.dart';
import 'package:geo_metric/features/report/domain/models/report_snapshot.dart';
import 'package:image/image.dart' as img;

import '../../core/geospatial/shapes.dart';
import 'report_fixture.dart';
import 'report_snapshot_test.dart' show letterU;

void main() {
  // Folder untuk pemeriksaan dengan pembaca PDF di luar aplikasi.
  final evidence = Platform.environment['GEO_METRIC_EVIDENCE'];

  Future<Uint8List> build(
    String name,
    ReportSnapshot report, {
    List<Uint8List?> images = const [],
    int omittedPhotos = 0,
  }) async {
    final watch = Stopwatch()..start();
    final bytes = await buildReportPdf(
      report: report,
      images: images,
      omittedPhotos: omittedPhotos,
      qr: encodeQr(mapsLink(report.center.navigation)),
      fonts: (
        regular: await loadProjectAsset(
          'assets/fonts/poppins/Poppins-Regular.ttf',
        ),
        semiBold: await loadProjectAsset(
          'assets/fonts/poppins/Poppins-SemiBold.ttf',
        ),
      ),
    );
    if (evidence != null) {
      final pdfTime = watch.elapsedMilliseconds;
      watch.reset();
      final kmz = buildKmz(report, images);
      File('$evidence/$name.pdf').writeAsBytesSync(bytes);
      File('$evidence/$name.kmz').writeAsBytesSync(kmz);
      File('$evidence/waktu.txt').writeAsStringSync(
        '$name pdf ${pdfTime}ms ${bytes.length}B '
        'kmz ${watch.elapsedMilliseconds}ms ${kmz.length}B\n',
        mode: FileMode.append,
      );
    }
    return bytes;
  }

  // Jumlah halaman dari daftar halaman di dalam berkas.
  int pagesOf(Uint8List bytes) =>
      RegExp(r'/Type\s*/Page\b(?!s)').allMatches(latin1.decode(bytes)).length;

  // Foto buatan yang jelas arah dan perbandingan sisinya.
  Uint8List picture(int width, int height, int hue) {
    final image = img.Image(width: width, height: height);
    img.fill(image, color: img.ColorRgb8(hue, 160, 120));
    img.fillCircle(
      image,
      x: width ~/ 2,
      y: height ~/ 3,
      radius: width ~/ 6,
      color: img.ColorRgb8(250, 250, 250),
    );
    return img.encodeJpg(image, quality: 80);
  }

  test('empat titik tanpa foto muat di dua halaman', () async {
    final bytes = await build('4-titik', rectangleReport());
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(pagesOf(bytes), 2);
    // Hurufnya ditanam di dalam berkas.
    expect(latin1.decode(bytes), contains('/FontFile2'));
  });

  test('seratus titik berlanjut ke halaman berikutnya', () async {
    final report = reportOf(
      manyCorners(100),
      sources: {
        for (var i = 0; i < 100; i += 3)
          i: PhotoSource(i % 2 == 0 ? 'x$i' : null, accuracy: 3 + i / 10),
      },
    );
    expect(pagesOf(await build('100-titik', report)), greaterThan(3));
  });

  test('seribu titik tetap selesai', () async {
    final report = reportOf(manyCorners(1000));
    expect(pagesOf(await build('1000-titik', report)), greaterThan(20));
  }, timeout: const Timeout(Duration(minutes: 1)));

  test('foto tegak, mendatar, hilang, dan rusak', () async {
    final report = rectangleReport(
      photos: [
        for (var i = 1; i <= 11; i++)
          reportPhoto(
            i,
            state: switch (i) {
              3 => ReportPhotoState.missing,
              6 => ReportPhotoState.unreadable,
              _ => ReportPhotoState.available,
            },
          ),
      ],
    );
    final images = [
      for (final (index, photo) in report.photos.indexed)
        photo.isAvailable
            ? index.isEven
                  ? picture(600, 800, 20 * index)
                  : picture(800, 450, 20 * index)
            : null,
    ];
    expect(
      pagesOf(await build('11-foto', report, images: images)),
      greaterThan(3),
    );
  });

  test('sudut dan foto estimasi objek', () async {
    final report = reportOf(
      rectangle,
      sources: {
        0: const PhotoSource('x', method: PhotoMethod.offset, accuracy: 3.4),
        1: const PhotoSource(null, method: PhotoMethod.offset, accuracy: 3.4),
        2: const PhotoSource('y', accuracy: 2),
      },
      photos: [reportPhoto(1, method: PhotoMethod.offset)],
    );
    final images = [picture(600, 800, 40)];
    expect(
      pagesOf(await build('estimasi', report, images: images)),
      greaterThan(1),
    );
  });

  test('nama panjang, huruf khusus, dan bidang cekung', () async {
    final report = reportOf(
      letterU,
      name: 'Kebun Ñandú 🌾 <A & B> ${'sangat panjang ' * 8}',
      photos: [reportPhoto(1, name: 'Patok “utara” ± 3 m² ${'x' * 90}')],
    );
    await build('nama-khusus', report, images: [picture(400, 300, 90)]);
  });

  test('foto yang tidak disertakan disebutkan jumlahnya', () async {
    await build('tanpa-foto', rectangleReport(), omittedPhotos: 3);
  });

  test('bidang memanjang', () async {
    await build('memanjang', reportOf([(0, 0), (900, 0), (900, 12), (0, 12)]));
  });

  test('segitiga searah jarum jam', () async {
    await build('segitiga', reportOf(triangle.reversed.toList()));
  });
}
