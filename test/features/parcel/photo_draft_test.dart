import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/geometry/simple_polygon.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/geospatial/models/geospatial_failure.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';
import 'package:geo_metric/features/parcel/domain/models/draft_check.dart';
import 'package:geo_metric/features/parcel/domain/models/photo_candidate.dart';
import 'package:geo_metric/features/parcel/domain/models/polygon_draft.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';
import 'package:geo_metric/features/parcel/presentation/photo_choice.dart';
import 'package:geo_metric/features/parcel/presentation/providers/photo_draft_provider.dart';

import '../geotag/sample_photos.dart';
import 'photo_corners.dart';

void main() {
  late ProviderContainer container;
  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    // Tetap hidup selama tes, seperti saat halaman terbuka.
    container.listen(photoDraftProvider, (_, _) {});
  });

  PolygonDraft draft() => container.read(photoDraftProvider);
  PhotoDraftController drafts() => container.read(photoDraftProvider.notifier);
  void select(List<int> numbers) {
    for (final number in numbers) {
      drafts().select(photoCandidates[number - 1]);
    }
  }

  // Nomor foto menurut urutan sudut.
  List<int> order() => [
    for (final vertex in draft().vertices)
      int.parse(vertex.photoId!, radix: 16),
  ];

  group('memilih', () {
    test('urutan mengikuti pengguna, bukan nomor foto', () {
      select([3, 1, 4, 2]);
      expect(order(), [3, 1, 4, 2]);
    });

    test('letak dan asalnya disalin saat dipilih', () {
      select([2]);
      final vertex = draft().vertices.single;
      expect(vertex.position, cornerB);
      expect(vertex.source, photoCandidates[1].asSource);
      expect((vertex.source as PhotoSource).accuracy, 3.4);
    });

    test('foto yang sama tidak masuk dua kali', () {
      select([1, 2, 1]);
      expect(order(), [1, 2]);
      drafts().undo();
      expect(order(), [1]);
    });

    test('melepas menjaga urutan yang lain', () {
      select([1, 2, 3, 4]);
      drafts().release(photoId(2));
      expect(order(), [1, 3, 4]);
      // Dipilih lagi berarti masuk di akhir.
      select([2]);
      expect(order(), [1, 3, 4, 2]);
    });

    test('urungkan mengembalikan urutan semula', () {
      select([1, 2, 3, 4]);
      drafts().release(photoId(2));
      drafts().undo();
      expect(order(), [1, 2, 3, 4]);
      for (var i = 0; i < 4; i++) {
        drafts().undo();
      }
      expect(order(), isEmpty);
      expect(draft().canUndo, isFalse);
      drafts().undo();
      expect(order(), isEmpty);
    });

    test('melepas foto yang belum dipilih tidak mencatat perubahan', () {
      drafts().release(photoId(1));
      expect(draft().canUndo, isFalse);
    });
  });

  group('ukuran', () {
    test('kurang dari tiga titik belum punya ukuran', () {
      for (var count = 0; count < 3; count++) {
        expect(
          draft().check,
          isA<DraftIncomplete>().having((c) => c.count, 'jumlah', count),
        );
        select([count + 1]);
      }
      expect(draft().check, isA<DraftMeasured>());
    });

    test('persegi 120 kali 80 meter', () {
      select([1, 2, 3, 4]);
      final measured = draft().check as DraftMeasured;
      expect(measured.zone, Tm3Zone.zone49_1);
      expect(measured.area, closeTo(9600, 1e-4));
      expect(measured.perimeter, closeTo(400, 1e-6));
    });

    test('segitiga sama dengan hasil Shapely', () {
      select([1, 2, 3]);
      final measured = draft().check as DraftMeasured;
      expect(measured.area, closeTo(4800, 1e-4));
      expect(measured.perimeter, closeTo(344.22205101726, 1e-6));
    });

    test('arah berlawanan memberi ukuran yang sama', () {
      select([4, 3, 2, 1]);
      final measured = draft().check as DraftMeasured;
      expect(measured.area, closeTo(9600, 1e-4));
      expect(measured.perimeter, closeTo(400, 1e-6));
    });

    test('urutan A, C, B, D bersilangan, lalu pulih setelah diurungkan', () {
      select([1, 3, 2, 4]);
      expect(
        draft().check,
        isA<DraftRejected>().having(
          (c) => c.reason,
          'alasan',
          isA<SelfIntersection>(),
        ),
      );
      drafts().undo();
      expect(draft().check, isA<DraftMeasured>());
    });

    PhotoCandidate at(int number, double latitude, double longitude) =>
        PhotoCandidate(
          photoId: photoId(number),
          number: number,
          name: 'Foto $number',
          position: GeographicCoordinate(
            latitude: latitude,
            longitude: longitude,
          ),
          accuracy: 3.4,
          capturedAt: sampleTime,
          fileName: '${photoId(number)}.jpg',
        );

    test('dua foto di tempat yang sama ditolak setelah dipilih', () {
      select([1, 2, 3]);
      drafts().select(at(9, cornerC.latitude, cornerC.longitude));
      expect(order(), [1, 2, 3, 9]);
      expect(draft().check, isA<DraftRejected>());
    });

    test('foto di luar Indonesia bisa dipilih tetapi tidak terukur', () {
      drafts().select(at(9, 37.42, -122.08));
      expect(
        draft().check,
        isA<DraftFailed>().having(
          (c) => c.failure,
          'alasan',
          GeospatialFailure.outsideIndonesia,
        ),
      );
    });

    test('semua titik dihitung ulang saat zonanya berganti', () {
      // Batas zona 49.1 dan 49.2 ada di bujur 111.
      drafts().select(at(1, -7.7, 111.0002));
      drafts().select(at(2, -7.7, 110.9995));
      drafts().select(at(3, -7.701, 110.9995));
      final first = draft().check as DraftMeasured;
      expect(first.zone, Tm3Zone.zone49_1);
      expect(first.crossesBoundary, isTrue);
      drafts().select(at(4, -7.701, 111.02));
      final second = draft().check as DraftMeasured;
      expect(second.zone, Tm3Zone.zone49_2);
      expect(second.area, greaterThan(first.area));
    });
  });

  group('penanda', () {
    test('foto yang dihapus tetap ada di draf dan ditandai', () {
      select([1, 2, 3]);
      final left = [
        for (final photo in photoCandidates)
          if (photo.number != 2) photo,
      ];
      final choices = photoChoices(left, draft());
      expect(choices, hasLength(4));
      final deleted = choices.singleWhere((c) => c.isDeleted);
      expect(deleted.photoId, photoId(2));
      expect(deleted.order, 2);
      expect(deleted.point.latitude, cornerB.latitude);
      // Penanda terpilih digambar setelah yang belum dipilih.
      expect([for (final c in choices) c.order], [null, 1, 2, 3]);
    });

    test('hanya penanda yang bertumpuk yang dikumpulkan', () {
      final choices = photoChoices(photoCandidates, draft());
      Offset spread(point) => Offset(
        (point.longitude - cornerA.longitude) * 1e5,
        (point.latitude - cornerA.latitude) * 1e5,
      );
      List<String> near(double distance) => [
        for (final choice in overlapping(
          choices,
          photoId(1),
          distance: distance,
          toScreen: spread,
        ))
          choice.photoId,
      ];
      expect(near(34), [photoId(1)]);
      expect(near(1000), hasLength(4));
      expect(
        overlapping(choices, 'x', distance: 34, toScreen: spread),
        isEmpty,
      );
    });
  });
}
