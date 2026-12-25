import '../../../core/geospatial/geometry/simple_polygon.dart';
import '../../../core/geospatial/measurement/polygon_area.dart';
import '../../../core/geospatial/models/geospatial_failure.dart';
import '../domain/models/draft_check.dart';
import '../domain/models/parcel_method.dart';

// Tulisan luas, misalnya "9.598 m²".
String areaText(double squareMeters) =>
    // Satu angka desimal hanya berguna untuk nilai kecil.
    '${_number(squareMeters, squareMeters < 100 ? 1 : 0)} m²';

// Tulisan luas dalam hektare, misalnya "0,96 ha".
String hectareText(double squareMeters) {
  final hectares = toHectares(squareMeters);
  // Bidang kecil butuh empat angka supaya tidak menjadi nol.
  return '${_number(hectares, hectares < 0.1 ? 4 : 2)} ha';
}

// Tulisan panjang, misalnya "390,6 m".
String lengthText(double meters) => '${_number(meters, 1)} m';

// Tulisan satu sudut koordinat dengan enam angka desimal.
String degreeText(double degrees) => degrees.toStringAsFixed(6);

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

// Menulis angka dengan titik ribuan dan koma desimal.
String _number(double value, int decimals) {
  final parts = value.toStringAsFixed(decimals).split('.');
  final whole = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );
  // Buang nol di belakang koma, misalnya 400,0 menjadi 400.
  final fraction = parts.length > 1
      ? parts.last.replaceFirst(RegExp(r'0+$'), '')
      : '';
  return fraction.isEmpty ? whole : '$whole,$fraction';
}
