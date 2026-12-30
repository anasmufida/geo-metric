import '../models/projected_coordinate.dart';
import 'simple_polygon.dart';

// Titik yang pasti berada di dalam bidang, termasuk bidang cekung.
// Bukan titik berat, dan tidak menjelaskan jalan masuk ke lahan.
ProjectedCoordinate interiorPoint(SimplePolygon polygon) {
  final vertices = polygon.vertices;
  final northings = {for (final vertex in vertices) vertex.northing}.toList()
    ..sort();
  var best = -1.0;
  var east = vertices.first.easting;
  var north = vertices.first.northing;
  for (var i = 0; i + 1 < northings.length; i++) {
    final height = northings[i + 1] - northings[i];
    // Garis di antara dua ketinggian sudut tidak pernah mengenai sudut.
    final level = northings[i] + height / 2;
    final crossings = _crossingsAt(level, vertices);
    // Setiap pasang perpotongan mengapit bagian dalam bidang.
    for (var j = 0; j + 1 < crossings.length; j += 2) {
      final width = crossings[j + 1] - crossings[j];
      // Pilih ruang yang paling lega ke dua arah. Jika sama, pakai yang awal.
      final room = width < height ? width : height;
      if (room <= best) continue;
      best = room;
      east = crossings[j] + width / 2;
      north = level;
    }
  }
  return ProjectedCoordinate(
    easting: east,
    northing: north,
    zone: polygon.zone,
  );
}

// Letak timur semua sisi yang memotong satu garis mendatar, dari barat.
List<double> _crossingsAt(double level, List<ProjectedCoordinate> vertices) {
  final found = <double>[];
  for (var i = 0; i < vertices.length; i++) {
    final a = vertices[i];
    final b = vertices[(i + 1) % vertices.length];
    if ((a.northing > level) == (b.northing > level)) continue;
    final share = (level - a.northing) / (b.northing - a.northing);
    found.add(a.easting + share * (b.easting - a.easting));
  }
  return found..sort();
}
