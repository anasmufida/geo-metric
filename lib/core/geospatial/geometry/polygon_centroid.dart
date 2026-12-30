import '../models/projected_coordinate.dart';
import 'simple_polygon.dart';

// Titik berat luas bidang. Pada bidang cekung bisa berada di luar bidang.
ProjectedCoordinate polygonCentroid(SimplePolygon polygon) {
  final vertices = polygon.vertices;
  // Hitung dari sudut pertama supaya angka besar tidak membuang digit kecil.
  final origin = vertices.first;
  var twice = 0.0;
  var east = 0.0;
  var north = 0.0;
  for (var i = 0; i < vertices.length; i++) {
    final a = vertices[i];
    final b = vertices[(i + 1) % vertices.length];
    final ax = a.easting - origin.easting;
    final ay = a.northing - origin.northing;
    final bx = b.easting - origin.easting;
    final by = b.northing - origin.northing;
    // Bobot segitiga tetap bertanda supaya bagian cekung ikut dikurangi.
    final cross = ax * by - bx * ay;
    twice += cross;
    // Titik berat segitiga adalah jumlah ketiga sudut dibagi tiga.
    east += (ax + bx) * cross;
    north += (ay + by) * cross;
  }
  return ProjectedCoordinate(
    // Kembalikan pergeseran asal di akhir.
    easting: origin.easting + east / (3 * twice),
    northing: origin.northing + north / (3 * twice),
    zone: polygon.zone,
  );
}
