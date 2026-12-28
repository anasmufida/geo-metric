import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/geometry/simple_polygon.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/geospatial/models/geospatial_failure.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_transformer.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';
import 'package:geo_metric/features/parcel/domain/models/draft_check.dart';
import 'package:geo_metric/features/parcel/domain/models/polygon_draft.dart';
import 'package:geo_metric/features/parcel/presentation/providers/parcel_draft_provider.dart';

import '../../core/geospatial/shapes.dart';

GeographicCoordinate degrees(double latitude, double longitude) =>
    GeographicCoordinate(latitude: latitude, longitude: longitude);

// Bidang contoh di Sleman. Ukurannya sudah dihitung dengan PROJ.
final sleman = [
  degrees(-7.7, 110.35),
  degrees(-7.7, 110.351088),
  degrees(-7.700723, 110.351088),
  degrees(-7.700723, 110.35),
];

// Bentuk dalam meter di zona 49.1, diubah menjadi derajat.
List<GeographicCoordinate> meters(List<(double, double)> points) => [
  for (final point in ring(points, east: 293768, north: 1498518))
    Tm3Transformer.unproject(point),
];

void main() {
  late ProviderContainer container;
  setUp(() {
    container = ProviderContainer.test();
    // Halaman yang terbuka menjaga draf tetap hidup.
    container.listen(parcelDraftProvider, (_, _) {});
  });

  PolygonDraft draft() => container.read(parcelDraftProvider);
  ParcelDraftController drafts() =>
      container.read(parcelDraftProvider.notifier);
  void addAll(List<GeographicCoordinate> points) =>
      points.forEach(drafts().add);
  List<int> ids() => [for (final vertex in draft().vertices) vertex.id];
  DraftMeasured measured() => draft().check as DraftMeasured;
  InvalidPolygon reason() => (draft().check as DraftRejected).reason;

  // Memindahkan satu sudut dan menerapkannya.
  void move(int id, GeographicCoordinate position) => drafts()
    ..openEditor(id)
    ..moveTo(position)
    ..applyEdit();

  // Menghapus satu sudut.
  void remove(int id) => drafts()
    ..openEditor(id)
    ..removeSelected();

  group('perubahan draf', () {
    test('mulai kosong tanpa angka ukuran', () {
      expect(draft().vertices, isEmpty);
      expect(draft().canUndo, isFalse);
      expect((draft().check as DraftIncomplete).count, 0);
    });

    test('titik disimpan menurut urutan tanpa diubah', () {
      addAll(sleman);
      expect([for (final v in draft().vertices) v.position], sleman);
      expect(ids(), [1, 2, 3, 4]);
    });

    test('draf lama tidak ikut berubah', () {
      addAll(sleman.take(2).toList());
      final old = draft();
      drafts().add(sleman[2]);
      expect(old.vertices, hasLength(2));
      expect(() => old.vertices.clear(), throwsUnsupportedError);
    });

    test('tekanan ganda di tempat yang sama tidak menambah titik', () {
      addAll([sleman[0], sleman[0]]);
      expect(draft().vertices, hasLength(1));
    });

    test('identitas tetap setelah titik lain dihapus', () {
      addAll(sleman);
      remove(2);
      expect(ids(), [1, 3, 4]);
      expect(draft().edit, isNull);
      // Identitas yang sudah dihapus tidak dipakai lagi.
      drafts().add(degrees(-7.7003, 110.3495));
      expect(ids(), [1, 3, 4, 5]);
    });

    test('memindah titik menjaga identitas dan urutan', () {
      addAll(sleman);
      move(2, degrees(-7.6999, 110.3512));
      expect(ids(), [1, 2, 3, 4]);
      expect(draft().vertices[1].position, degrees(-7.6999, 110.3512));
    });

    test('pratinjau yang dibatalkan kembali ke letak semula', () {
      addAll(sleman);
      drafts()
        ..openEditor(2)
        ..moveTo(degrees(-7.69, 110.36));
      expect(draft().vertices[1].position, isNot(sleman[1]));
      expect(draft().committed[1].position, sleman[1]);
      drafts().cancelEdit();
      expect(draft().vertices[1].position, sleman[1]);
      expect(draft().history, hasLength(4));
    });

    test('selama satu titik diubah, perubahan lain ditolak', () {
      addAll(sleman);
      drafts()
        ..openEditor(2)
        ..add(degrees(-7.71, 110.36))
        ..startDrag(3)
        ..undo();
      expect(draft().edit!.vertexId, 2);
      expect(draft().vertices, hasLength(4));
    });

    test('seretan di Edit posisi menunggu tombol Terapkan', () {
      addAll(sleman);
      drafts()
        ..openEditor(2)
        ..startDrag(2)
        ..moveTo(degrees(-7.6999, 110.3512))
        ..endDrag();
      expect(draft().edit, isNotNull);
      expect(draft().committed[1].position, sleman[1]);
    });

    test('jarak geseran dihitung dalam meter', () {
      addAll(meters(rectangle));
      drafts()
        ..startDrag(2)
        ..moveTo(meters([(117, 4)]).single);
      // Segitiga 3-4-5.
      expect(draft().movedDistance, closeTo(5, 1e-6));
    });

    test('draf hilang saat halaman ditutup', () async {
      final page = ProviderContainer.test();
      final listener = page.listen(parcelDraftProvider, (_, _) {});
      page.read(parcelDraftProvider.notifier).add(sleman.first);
      listener.close();
      await page.pump();
      expect(page.read(parcelDraftProvider).vertices, isEmpty);
    });
  });

  group('urungkan', () {
    test('mengembalikan penambahan satu per satu', () {
      addAll(sleman);
      drafts()
        ..undo()
        ..undo();
      expect(ids(), [1, 2]);
      drafts()
        ..undo()
        ..undo()
        ..undo();
      expect(draft().vertices, isEmpty);
      expect(draft().canUndo, isFalse);
    });

    test('satu seretan panjang diurungkan sekali', () {
      addAll(sleman);
      drafts().startDrag(3);
      for (var step = 1; step <= 60; step++) {
        drafts().moveTo(degrees(-7.700723 - step * 1e-6, 110.351088));
      }
      drafts().endDrag();
      expect(draft().vertices[2].position, isNot(sleman[2]));
      drafts().undo();
      expect(draft().vertices[2].position, sleman[2]);
      expect(ids(), [1, 2, 3, 4]);
    });

    test('mengembalikan titik yang dihapus ke urutannya', () {
      addAll(sleman);
      remove(2);
      drafts().undo();
      expect(ids(), [1, 2, 3, 4]);
      expect(draft().vertices[1].position, sleman[1]);
    });

    test('posisi yang tidak berubah tidak dicatat', () {
      addAll(sleman);
      move(2, sleman[1]);
      expect(draft().history, hasLength(4));
    });
  });

  group('ukuran', () {
    test('belum ada sebelum tiga titik', () {
      for (final (index, point) in sleman.take(2).indexed) {
        drafts().add(point);
        expect((draft().check as DraftIncomplete).count, index + 1);
      }
    });

    test('bidang Sleman sama dengan hitungan PROJ', () {
      addAll(sleman);
      expect(measured().zone, Tm3Zone.zone49_1);
      expect(measured().crossesBoundary, isFalse);
      expect(measured().area, closeTo(9597.775340, 1e-5));
      expect(measured().perimeter, closeTo(399.984085, 1e-5));
    });

    test('bentuk sintetis kembali ke ukuran aslinya', () {
      for (final (shape, area, perimeter) in [
        (rectangle, 9600.0, 400.0),
        (triangle, 4800.0, 344.2220510186),
        (letterC, 5200.0, 560.0),
      ]) {
        for (final points in [shape, shape.reversed.toList()]) {
          final check = DraftCheck.of(meters(points)) as DraftMeasured;
          // Galat bolak-balik proyeksi jauh di bawah satu milimeter.
          expect(check.area, closeTo(area, 1e-4));
          expect(check.perimeter, closeTo(perimeter, 1e-6));
        }
      }
    });

    test('ikut berubah saat titik ditambah, digeser, dan dihapus', () {
      addAll(meters(triangle));
      expect(measured().area, closeTo(4800, 1e-4));
      move(3, meters([(120, 80)]).single);
      drafts().add(meters([(0, 80)]).single);
      expect(measured().area, closeTo(9600, 1e-4));
      drafts()
        ..startDrag(3)
        ..moveTo(meters([(120, 160)]).single);
      // Pratinjau sudah memakai bentuk yang baru.
      expect(measured().area, closeTo(14400, 1e-4));
      drafts().endDrag();
      remove(3);
      expect(measured().area, closeTo(4800, 1e-4));
    });

    test('hilang saat bidang menjadi tidak sah', () {
      addAll(sleman);
      move(3, degrees(-7.6995, 110.3505));
      expect(draft().check, isA<DraftRejected>());
      drafts().undo();
      expect(draft().check, isA<DraftMeasured>());
      remove(4);
      remove(3);
      expect(draft().check, isA<DraftIncomplete>());
    });

    test('dihitung sekali untuk setiap draf', () {
      addAll(sleman);
      expect(identical(draft().check, draft().check), isTrue);
    });

    test('semua titik pindah zona bersama', () {
      // Lebar sekitar 1,1 km, tepat di sekitar bujur 111.
      addAll([
        degrees(-7.70, 110.990),
        degrees(-7.70, 110.999),
        degrees(-7.71, 110.999),
      ]);
      expect(measured().zone, Tm3Zone.zone49_1);
      drafts().add(degrees(-7.71, 110.990));
      move(2, degrees(-7.70, 111.020));
      move(3, degrees(-7.71, 111.020));
      expect(measured().zone, Tm3Zone.zone49_2);
      expect(measured().crossesBoundary, isTrue);
      // Hasilnya sama dengan menggambar dari awal, tanpa sisa zona lama.
      final fresh =
          DraftCheck.of([for (final v in draft().vertices) v.position])
              as DraftMeasured;
      expect(measured().area, fresh.area);
    });
  });

  group('validasi', () {
    test('batas bersilangan menyebut kedua sisi', () {
      addAll(meters([(0, 0), (120, 80), (120, 0), (0, 80)]));
      final conflict = reason() as SelfIntersection;
      expect((conflict.firstEdge, conflict.secondEdge), (0, 2));
    });

    test('setiap bentuk salah punya alasan sendiri', () {
      final cases = <(List<(double, double)>, TypeMatcher<InvalidPolygon>)>[
        ([(0, 0), (60, 0), (120, 0)], isA<CollinearVertices>()),
        (
          [(0, 0), (50, 0), (50, 50), (0, 0), (-50, 50)],
          isA<DuplicateVertex>(),
        ),
        ([(0, 0), (90, 0), (90, 50), (45, 0), (0, 50)], isA<SelfTouching>()),
        ([(0, 0), (120, 0), (60, 0), (60, 80)], isA<OverlappingEdges>()),
      ];
      for (final (points, matcher) in cases) {
        final check = DraftCheck.of(meters(points));
        expect((check as DraftRejected).reason, matcher);
      }
    });

    test('titik terakhir yang sama dengan titik pertama ditolak', () {
      addAll(sleman);
      move(4, sleman[0]);
      expect((reason() as ZeroLengthEdge).edge, 3);
    });

    test('titik di luar Indonesia langsung diketahui', () {
      drafts().add(degrees(35.6, 139.7));
      expect(
        (draft().check as DraftFailed).failure,
        GeospatialFailure.outsideIndonesia,
      );
    });

    test('bidang yang terlalu lebar ditolak', () {
      addAll([degrees(-2, 105), degrees(-2, 115), degrees(-3, 110)]);
      expect(
        (draft().check as DraftFailed).failure,
        GeospatialFailure.outsideZoneReach,
      );
    });

    test('bentuk salah menjadi sah setelah titiknya digeser', () {
      final bowTie = meters([(0, 0), (120, 80), (120, 0), (0, 80)]);
      addAll(bowTie);
      expect(draft().check, isA<DraftRejected>());
      move(2, bowTie[2]);
      move(3, bowTie[1]);
      expect(measured().area, closeTo(9600, 1e-4));
    });
  });
}
