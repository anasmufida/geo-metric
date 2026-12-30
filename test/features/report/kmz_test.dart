import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_method.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';
import 'package:geo_metric/features/report/data/kmz/kmz_archive.dart';
import 'package:geo_metric/features/report/data/kmz/parcel_kml.dart';
import 'package:geo_metric/features/report/domain/models/report_failure.dart';
import 'package:geo_metric/features/report/domain/models/report_photo.dart';
import 'package:geo_metric/features/report/domain/models/report_snapshot.dart';
import 'package:xml/xml.dart';

import '../../core/geospatial/shapes.dart';
import '../parcel/grid_fixture.dart';
import 'report_fixture.dart';

void main() {
  XmlDocument kmlOf(ReportSnapshot report, [List<String?> images = const []]) =>
      XmlDocument.parse(buildParcelKml(report, images));

  // Pasangan bujur dan lintang di garis batas.
  List<(double, double)> ringOf(XmlDocument kml) => [
    for (final pair
        in kml
            .findAllElements('LinearRing')
            .single
            .getElement('coordinates')!
            .innerText
            .split(' '))
      if (pair.split(',') case [final longitude, final latitude])
        (double.parse(longitude), double.parse(latitude)),
  ];

  // Dua kali luas bertanda. Positif berarti berlawanan arah jarum jam.
  double turn(List<(double, double)> ring) {
    var sum = 0.0;
    final (x0, y0) = ring.first;
    for (var i = 0; i + 1 < ring.length; i++) {
      sum +=
          (ring[i].$1 - x0) * (ring[i + 1].$2 - y0) -
          (ring[i + 1].$1 - x0) * (ring[i].$2 - y0);
    }
    return sum;
  }

  group('KML', () {
    test('batas ditulis bujur dulu, lengkap, dan ditutup sekali', () {
      final kml = kmlOf(rectangleReport());
      expect(kml.rootElement.namespaceUri, kmlNamespace);
      final ring = ringOf(kml);
      expect(ring, [
        for (final p in [...gridParcel, gridParcel.first])
          (p.longitude, p.latitude),
      ]);
      expect(turn(ring), greaterThan(0));
      expect(
        kml.findAllElements('altitudeMode').single.innerText,
        'clampToGround',
      );
    });

    test('urutan searah jarum jam dibalik hanya di KML', () {
      final report = reportOf(rectangle.reversed.toList());
      final ring = ringOf(kmlOf(report));
      expect(turn(ring), greaterThan(0));
      // Sudut nomor 1 tetap menjadi awal, dan laporannya tidak berubah.
      expect(ring.first.$2, report.vertices.first.position.latitude);
      expect(samePlace(report.vertices[1].position, gridParcel[2]), isTrue);
    });

    test('ukuran tersimpan ditulis tanpa pembulatan', () {
      final report = reportOf(
        rectangle,
        sources: {
          0: const PhotoSource('x', accuracy: 3.4),
          1: const PhotoSource(null),
        },
      );
      final kml = kmlOf(report);
      final values = {
        for (final data
            in kml.findAllElements('Placemark').first.findAllElements('Data'))
          data.getAttribute('name'): data.getElement('value')!.innerText,
      };
      expect(double.parse(values['luas_m2']!), report.measurement.area);
      expect(double.parse(values['keliling_m']!), report.measurement.perimeter);
      expect(values['epsg_pengukuran'], '23835');
      // Akurasi hanya ditulis untuk sudut yang diketahui.
      final accuracies = kml
          .findAllElements('Data')
          .where((data) => data.getAttribute('name') == 'akurasi_m');
      expect(accuracies, hasLength(1));
      expect(kml.findAllElements('Point'), hasLength(4));
    });

    test('estimasi memakai letak objek dan akurasinya disebut milik HP', () {
      final report = reportOf(
        rectangle,
        sources: {
          0: const PhotoSource('x', method: PhotoMethod.offset, accuracy: 3.4),
        },
        photos: [reportPhoto(1, method: PhotoMethod.offset)],
      );
      final kml = kmlOf(report, [null]);
      final names = [
        for (final data in kml.findAllElements('Data'))
          data.getAttribute('name'),
      ];
      expect(names, isNot(contains('akurasi_m')));
      // Satu untuk sudut, satu untuk foto dokumentasi.
      expect(
        names.where((name) => name == 'akurasi_gps_perangkat_m'),
        hasLength(2),
      );
      expect(kml.toXmlString(), contains('Estimasi'));
      expect(ringOf(kml).first.$2, report.vertices.first.position.latitude);
    });

    test('nama dengan tanda khusus tetap menjadi teks', () {
      const name = '<b>A & B</b> ]]> "x" \u0000\u0008 Ñ 🌾';
      final report = rectangleReport(
        name: name,
        photos: [reportPhoto(1, name: '<script>alert(1)</script>')],
      );
      final source = buildParcelKml(report, ['files/photo_001.jpg']);
      expect(source, isNot(contains('<script>')));
      expect(source, isNot(contains('<b>')));
      final kml = XmlDocument.parse(source);
      expect(
        kml.findAllElements('name').first.innerText,
        '<b>A & B</b> ]]> "x"  Ñ 🌾',
      );
    });
  });

  group('KMZ', () {
    final image = Uint8List.fromList(List.generate(500, (i) => i % 256));
    final photos = [
      reportPhoto(1),
      reportPhoto(2, state: ReportPhotoState.missing),
      reportPhoto(3, name: '../../../rahasia.jpg'),
    ];
    final images = [image, null, image];

    test('isi arsip tepat, dan setiap gambar dirujuk', () {
      final bytes = buildKmz(rectangleReport(photos: photos), images);
      final archive = ZipDecoder().decodeBytes(bytes, verify: true);
      expect(archive.files.map((file) => file.name), [
        'doc.kml',
        'files/photo_001.jpg',
        'files/photo_003.jpg',
      ]);
      expect(archive.findFile('files/photo_003.jpg')!.readBytes(), image);
      final kml = utf8.decode(archive.findFile('doc.kml')!.readBytes()!);
      expect(kml, contains('src="files/photo_001.jpg"'));
      expect(kml, isNot(contains('photo_002')));
      expect(kml, contains('Berkas foto tidak ada'));
      // Nama berkas asli dan identitas di aplikasi tidak ikut keluar.
      expect(kml, isNot(contains(photos.first.fileName)));
    });

    test('tanpa foto hanya berisi KML', () {
      final bytes = buildKmz(rectangleReport(), const []);
      final archive = ZipDecoder().decodeBytes(bytes);
      expect(archive.files.single.name, 'doc.kml');
      expect(
        utf8.decode(archive.files.single.readBytes()!),
        isNot(contains('Foto dokumentasi')),
      );
    });

    test('pembaca dari luar aplikasi menerima arsipnya', () {
      final folder = Directory.systemTemp.createTempSync('geo_metric_kmz_');
      addTearDown(() => folder.deleteSync(recursive: true));
      final file = File('${folder.path}/uji.kmz')
        ..writeAsBytesSync(buildKmz(rectangleReport(photos: photos), images));
      final result = Process.runSync('unzip', ['-t', file.path]);
      expect(result.exitCode, 0, reason: '${result.stdout}');
    }, skip: !File('/usr/bin/unzip').existsSync());

    Uint8List zip(Map<String, String> files) {
      final archive = Archive();
      for (final MapEntry(key: name, value: text) in files.entries) {
        archive.add(ArchiveFile.string(name, text));
      }
      return ZipEncoder().encodeBytes(archive);
    }

    final valid = buildParcelKml(rectangleReport(), const []);
    for (final MapEntry(key: name, value: bytes) in {
      'bukan arsip': Uint8List.fromList([1, 2, 3]),
      'tanpa doc.kml': zip({'lain.kml': valid}),
      'XML rusak': zip({'doc.kml': '<kml>'}),
      'berkas asing': zip({'doc.kml': valid, 'files/../db.sqlite': 'x'}),
      'gambar tanpa rujukan': zip({
        'doc.kml': valid,
        'files/photo_001.jpg': 'x',
      }),
    }.entries) {
      test('$name ditolak', () {
        expect(
          () => checkKmz(bytes, vertexCount: 4),
          throwsA(ReportFailure.generationFailed),
        );
      });
    }

    test('jumlah sudut yang berbeda ditolak', () {
      expect(
        () => checkKmz(zip({'doc.kml': valid}), vertexCount: 5),
        throwsA(ReportFailure.generationFailed),
      );
      checkKmz(zip({'doc.kml': valid}), vertexCount: 4);
    });
  });
}
