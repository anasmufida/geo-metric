import '../geometry/simple_polygon.dart';

// Jumlah meter persegi dalam satu hektare.
const squareMetersPerHectare = 10000.0;

// Luas bertanda dalam meter persegi memakai rumus Shoelace.
// Positif jika sudut berputar berlawanan arah jarum jam.
double signedPolygonArea(SimplePolygon polygon) {
  final vertices = polygon.vertices;
  // Hitung dari sudut pertama supaya angka besar tidak membuang digit kecil.
  final origin = vertices.first;
  var twice = 0.0;
  for (var i = 0; i < vertices.length; i++) {
    final a = vertices[i];
    final b = vertices[(i + 1) % vertices.length];
    // Perkalian silang: dua kali luas segitiga dari titik asal ke sisi ini.
    twice +=
        (a.easting - origin.easting) * (b.northing - origin.northing) -
        (b.easting - origin.easting) * (a.northing - origin.northing);
  }
  return twice / 2;
}

// Luas bidang dalam meter persegi, tidak bergantung arah putaran.
double polygonArea(SimplePolygon polygon) => signedPolygonArea(polygon).abs();

// Mengubah meter persegi menjadi hektare tanpa pembulatan.
double toHectares(double squareMeters) => squareMeters / squareMetersPerHectare;
