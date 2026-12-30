import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_transformer.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_method.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';
import 'package:geo_metric/features/report/domain/models/report_failure.dart';
import 'package:geo_metric/features/report/domain/models/report_photo.dart';
import 'package:geo_metric/features/report/domain/models/report_snapshot.dart';
import 'package:geo_metric/features/report/report_text.dart';

import '../../core/geospatial/shapes.dart';
import '../parcel/grid_fixture.dart';
import 'report_fixture.dart';

void main() {
  test('persegi panjang 120 kali 80 meter', () {
    final report = rectangleReport();
    expect(report.measurement.area, closeTo(9600, 1e-4));
    expect(report.measurement.perimeter, closeTo(400, 1e-5));
    expect([for (final v in report.vertices) v.number], [1, 2, 3, 4]);
    for (final (index, side) in [120, 80, 120, 80].indexed) {
      expect(report.vertices[index].sideLength, closeTo(side, 1e-5));
    }
    final sum = report.vertices.fold(0.0, (sum, v) => sum + v.sideLength);
    expect(sum, closeTo(report.measurement.perimeter, 1e-9));
    // Pusat (60, 40) dari sudut A.
    final center = Tm3Transformer.project(
      report.center.centroid,
      Tm3Zone.zone49_1,
    );
    expect(center.easting, closeTo(293860, 1e-4));
    expect(center.northing, closeTo(648640, 1e-4));
    expect(report.center.isCentroidInside, isTrue);
    expect(report.center.navigation, report.center.centroid);
    expect(report.warnings, isEmpty);
  });

  test('letak yang tersimpan tidak dibulatkan', () {
    final report = rectangleReport();
    for (final (index, vertex) in report.vertices.indexed) {
      expect(samePlace(vertex.position, gridParcel[index]), isTrue);
    }
  });

  test('urutan terbalik memberi ukuran dan pusat yang sama', () {
    final a = rectangleReport();
    final b = reportOf(rectangle.reversed.toList());
    expect(b.measurement.area, closeTo(a.measurement.area, 1e-6));
    expect(
      b.center.centroid.latitude,
      closeTo(a.center.centroid.latitude, 1e-12),
    );
    // Nomor sudut mengikuti urutan tersimpan.
    expect(samePlace(b.vertices.first.position, gridParcel[3]), isTrue);
  });

  test('bidang cekung memakai titik pengganti dan menyebutkannya', () {
    final report = reportOf(letterU);
    expect(report.center.isCentroidInside, isFalse);
    expect(report.center.navigation, isNot(report.center.centroid));
    expect(report.warnings, contains(ReportWarning.centroidOutside));
    expect(navigationText(report), 'Titik di dalam bidang');
  });

  group('akurasi asal', () {
    test('rata-rata hanya dari foto, dan jumlahnya disebut', () {
      final report = reportOf(
        rectangle,
        sources: {
          0: const PhotoSource('x', accuracy: 2),
          2: const PhotoSource('y', accuracy: 4),
        },
      );
      expect(report.meanAccuracy, 3);
      expect(meanAccuracyText(report), 'GPS rata-rata ± 3 m (2 titik)');
      expect(sourceAccuracyText(report.vertices[1].source), 'Manual');
    });

    test('yang tidak diketahui tidak dihitung sebagai nol', () {
      final report = reportOf(
        rectangle,
        sources: {
          0: const PhotoSource('x', accuracy: 2),
          1: const PhotoSource(null),
        },
      );
      expect(report.meanAccuracy, isNull);
      expect(report.warnings, {
        ReportWarning.sourceDeleted,
        ReportWarning.accuracyUnknown,
      });
      expect(sourceAccuracyText(report.vertices[1].source), 'Tidak diketahui');
      expect(sourceText(report.vertices[1].source), 'Foto dihapus');
    });

    test('estimasi objek tidak ikut rata-rata dan disebutkan', () {
      const deleted = PhotoSource(
        null,
        method: PhotoMethod.offset,
        accuracy: 9,
      );
      const kept = PhotoSource('y', method: PhotoMethod.offset, accuracy: 8);
      final report = reportOf(
        rectangle,
        sources: {0: const PhotoSource('x', accuracy: 2), 1: kept, 2: deleted},
      );
      expect(report.meanAccuracy, 2);
      expect(report.estimateCount, 2);
      expect(meanAccuracyText(report), 'GPS rata-rata ± 2 m (1 titik)');
      expect(report.warnings, {
        ReportWarning.sourceDeleted,
        ReportWarning.estimateUsed,
      });
      expect(sourceText(kept), 'Estimasi');
      expect(sourceText(deleted), 'Estimasi, foto dihapus');
      expect(sourceAccuracyText(kept), 'Tidak diukur');
    });

    test('semua sudut estimasi: tidak ada akurasi GPS batas', () {
      final report = reportOf(
        rectangle,
        sources: {
          for (var i = 0; i < 4; i++)
            i: const PhotoSource('x', method: PhotoMethod.offset, accuracy: 3),
        },
      );
      expect(report.meanAccuracy, isNull);
      expect(meanAccuracyText(report), 'Tanpa akurasi GPS');
      expect(report.warnings, {ReportWarning.estimateUsed});
    });

    test('bidang manual tidak punya akurasi GPS', () {
      expect(rectangleReport().meanAccuracy, isNull);
      expect(meanAccuracyText(rectangleReport()), 'Tanpa akurasi GPS');
    });
  });

  group('data yang tidak bisa dilaporkan', () {
    void rejects(ReportFailure failure, ReportSnapshot Function() build) =>
        expect(build, throwsA(failure));

    test('versi rumus lain', () {
      rejects(
        ReportFailure.unsupportedVersion,
        () => ReportSnapshot.of(
          parcel: savedParcel(rectangle, version: 'lama'),
          photos: const [],
          generatedAt: reportTime,
        ),
      );
    });

    test('batas yang bersilangan', () {
      rejects(
        ReportFailure.invalidGeometry,
        () => ReportSnapshot.of(
          parcel: savedParcel([(0, 0), (100, 100), (100, 0), (0, 90)]),
          photos: const [],
          generatedAt: reportTime,
        ),
      );
    });

    for (final (name, area, perimeter) in [
      ('keliling', 0.0, 0.01),
      ('luas', 1.0, 0.0),
    ]) {
      test('$name tersimpan yang tidak cocok dengan batas', () {
        rejects(
          ReportFailure.measurementMismatch,
          () => ReportSnapshot.of(
            parcel: savedParcel(
              rectangle,
              areaError: area,
              perimeterError: perimeter,
            ),
            photos: const [],
            generatedAt: reportTime,
          ),
        );
      });
    }

    test('selisih pembulatan masih diterima dan angkanya tidak diganti', () {
      final parcel = savedParcel(
        rectangle,
        areaError: 0.01,
        perimeterError: 0.0001,
      );
      final report = ReportSnapshot.of(
        parcel: parcel,
        photos: const [],
        generatedAt: reportTime,
      );
      expect(report.measurement, same(parcel.summary.measurement));
    });
  });

  test('daftar foto baru tidak mengubah batas', () {
    final report = rectangleReport(photos: [reportPhoto(1)]);
    final other = report.withPhotos([
      reportPhoto(1, state: ReportPhotoState.missing),
    ]);
    expect(other.vertices, same(report.vertices));
    expect(other.warnings, {ReportWarning.photoUnavailable});
    expect(report.warnings, isEmpty);
    expect(() => report.photos.clear(), throwsUnsupportedError);
    expect(() => report.vertices.clear(), throwsUnsupportedError);
  });

  test('bidang di zona lain memakai zona tersimpannya', () {
    // Letak contoh berada di dekat batas zona, tetapi zonanya tetap 49.1.
    final report = rectangleReport();
    expect(gridText(report), 'TM-3 49.1 · EPSG:23835');
    expect(report.vertices.first.projected.zone, Tm3Zone.zone49_1);
    expect(report.vertices.first.position, isA<GeographicCoordinate>());
  });
}

// Bentuk U yang pusatnya di luar.
const letterU = [
  (0.0, 0.0), (90.0, 0.0), (90.0, 90.0), (80.0, 90.0), //
  (80.0, 10.0), (10.0, 10.0), (10.0, 90.0), (0.0, 90.0),
];
