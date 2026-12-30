import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/geometry/simple_polygon.dart';
import 'package:geo_metric/core/geospatial/models/geospatial_failure.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';
import 'package:geo_metric/features/parcel/domain/models/draft_check.dart';
import 'package:geo_metric/features/parcel/presentation/draft_text.dart';

void main() {
  test('angka memakai titik ribuan dan koma desimal', () {
    expect(areaText(9600), '9.600 m²');
    expect(areaText(1234567.8), '1.234.568 m²');
    expect(areaText(123.4), '123 m²');
    expect(areaText(12.34), '12,3 m²');
    expect(hectareText(9600), '0,96 ha');
    expect(hectareText(50), '0,005 ha');
    expect(lengthText(400), '400 m');
    expect(lengthText(390.62), '390,6 m');
    expect(lengthText(1250), '1.250 m');
    expect(degreeText(-7.7), '-7.700000');
  });

  test('derajat menerima koma dan menolak angka yang salah', () {
    expect(parseDegrees('-7,7', limit: 90), -7.7);
    expect(parseDegrees(' 110.35 ', limit: 180), 110.35);
    for (final text in ['', '-', '1.2.3', '90.1', 'NaN', 'Infinity']) {
      expect(parseDegrees(text, limit: 90), isNull, reason: text);
    }
  });

  test('setiap masalah punya pesan yang sesuai', () {
    expect(problemText(const DraftIncomplete(2)), isNull);
    expect(
      problemText(
        const DraftMeasured(
          zone: Tm3Zone.zone49_1,
          crossesBoundary: false,
          area: 1,
          perimeter: 4,
        ),
      ),
      isNull,
    );
    final messages = [
      const DraftRejected(DuplicateVertex(0, 2)),
      const DraftRejected(CollinearVertices()),
      const DraftRejected(SelfIntersection(0, 2)),
      const DraftRejected(SelfTouching(0, 2)),
      const DraftRejected(OverlappingEdges(0, 1)),
      const DraftFailed(GeospatialFailure.outsideIndonesia),
      const DraftFailed(GeospatialFailure.outsideZoneReach),
      const DraftFailed(GeospatialFailure.invalidLatitude),
    ].map(problemText).toList();
    expect(messages, everyElement(isNotNull));
    expect(messages.toSet(), hasLength(messages.length));
    // Hanya persilangan yang disebut bersilangan.
    expect(messages.where((m) => m!.contains('bersilangan')), hasLength(1));
  });
}
