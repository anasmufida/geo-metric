import '../geometry/simple_polygon.dart';
import 'grid_distance.dart';

// Panjang setiap sisi dalam meter. Sisi terakhir kembali ke sudut pertama.
List<double> sideLengths(SimplePolygon polygon) {
  final vertices = polygon.vertices;
  return [
    for (var i = 0; i < vertices.length; i++)
      gridDistance(vertices[i], vertices[(i + 1) % vertices.length]),
  ];
}

// Keliling bidang dalam meter.
double polygonPerimeter(SimplePolygon polygon) =>
    sideLengths(polygon).reduce((total, side) => total + side);
