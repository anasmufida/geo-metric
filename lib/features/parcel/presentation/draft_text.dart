import '../../../core/geospatial/geometry/simple_polygon.dart';
import '../../../core/geospatial/models/geospatial_failure.dart';
import '../domain/models/draft_check.dart';
import '../domain/models/parcel_method.dart';

export '../../../core/text/measure_text.dart'
    show areaText, degreeText, hectareText, lengthText;

// Membaca derajat yang diketik. Null jika bukan angka atau melewati batas.
double? parseDegrees(String text, {required double limit}) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value.abs() <= limit ? value : null;
}

// Pesan saat draf tidak bisa diukur. Null jika tidak ada masalah.
// Sarannya mengikuti cara bidang dibuat.
String? problemText(
  DraftCheck check, {
  ParcelMethod method = ParcelMethod.manual,
}) => switch (check) {
  DraftIncomplete() || DraftMeasured() => null,
  DraftFailed(:final failure) => switch (failure) {
    GeospatialFailure.outsideIndonesia =>
      'Ada titik di luar wilayah Indonesia yang didukung.',
    GeospatialFailure.outsideZoneReach =>
      'Bidang terlalu lebar untuk diukur dalam satu zona.',
    _ => 'Koordinat titik tidak bisa dihitung.',
  },
  DraftRejected(:final reason) => switch (reason) {
    ZeroLengthEdge() ||
    DuplicateVertex() => 'Ada dua titik di tempat yang sama.',
    CollinearVertices() => 'Semua titik segaris, jadi bidang belum punya luas.',
    SelfIntersection() => switch (method) {
      ParcelMethod.manual =>
        'Garis batas bersilangan. Geser salah satu titiknya.',
      ParcelMethod.photo =>
        'Garis batas bersilangan. Pilih titik berurutan mengelilingi bidang.',
    },
    SelfTouching() => 'Ada titik yang menempel di garis batas lain.',
    OverlappingEdges() => 'Ada dua garis batas yang berimpit.',
    MixedZones() || InsufficientVertices() => 'Bidang tidak bisa dihitung.',
  },
};
