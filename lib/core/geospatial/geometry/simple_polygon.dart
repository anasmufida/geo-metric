import '../measurement/grid_distance.dart';
import '../models/projected_coordinate.dart';
import '../projection/tm3_zone.dart';
import 'segment.dart';

// Bidang yang sudah lolos pemeriksaan. Hanya bentuk ini yang bisa diukur.
class SimplePolygon {
  // Hanya pemeriksa di bawah yang boleh membuatnya.
  SimplePolygon._(List<ProjectedCoordinate> vertices)
    : vertices = List.unmodifiable(vertices);

  // Sudut sesuai urutan pengguna, tanpa mengulang sudut pertama di akhir.
  final List<ProjectedCoordinate> vertices;

  // Zona yang sama untuk semua sudut.
  Tm3Zone get zone => vertices.first.zone;

  // Dua sudut sedekat ini dianggap satu titik, dalam meter.
  // Koordinat enam angka desimal hanya membedakan sekitar 0,11 meter.
  static const vertexTolerance = 0.01;

  // Sudut sedekat ini dianggap menempel di sisi, dalam meter.
  // Jauh di atas pembulatan komputer, jauh di bawah ukuran di lapangan.
  static const edgeTolerance = 0.001;

  // Memeriksa urutan sudut. Bentuk yang salah tidak diperbaiki diam-diam.
  static PolygonCheck check(List<ProjectedCoordinate> input) {
    // Salin supaya perubahan dari pemanggil tidak ikut terbawa.
    final ring = List.of(input);
    // Buang sudut penutup jika sama persis dengan sudut pertama.
    if (ring.length > 1 && ring.first == ring.last) ring.removeLast();
    if (ring.length < 3) return InsufficientVertices(ring.length);
    // Zona diperiksa sebelum menghitung jarak apa pun.
    for (var i = 1; i < ring.length; i++) {
      if (ring[i].zone != ring.first.zone) return MixedZones(i);
    }
    // Periksa dari yang paling murah ke yang paling mahal.
    final problem =
        _findDuplicate(ring) ?? _findCollinear(ring) ?? _findContact(ring);
    return problem ?? ValidPolygon(SimplePolygon._(ring));
  }

  // Mencari dua sudut di tempat yang sama.
  static InvalidPolygon? _findDuplicate(List<ProjectedCoordinate> ring) {
    for (var i = 0; i < ring.length; i++) {
      for (var j = i + 1; j < ring.length; j++) {
        if (gridDistance(ring[i], ring[j]) > vertexTolerance) continue;
        // Sudut yang bertetangga berarti sisinya tidak punya panjang.
        if (j == i + 1) return ZeroLengthEdge(i);
        if (i == 0 && j == ring.length - 1) return ZeroLengthEdge(j);
        return DuplicateVertex(i, j);
      }
    }
    return null;
  }

  // Memeriksa apakah semua sudut berada di satu garis lurus.
  static InvalidPolygon? _findCollinear(List<ProjectedCoordinate> ring) {
    var start = ring[0];
    var end = ring[1];
    // Dua sudut terjauh memberi garis pembanding yang paling stabil.
    for (var i = 0; i < ring.length; i++) {
      for (var j = i + 1; j < ring.length; j++) {
        if (gridDistance(ring[i], ring[j]) > gridDistance(start, end)) {
          start = ring[i];
          end = ring[j];
        }
      }
    }
    final isFlat = ring.every(
      (point) => distanceToSegment(point, start, end) <= vertexTolerance,
    );
    return isFlat ? const CollinearVertices() : null;
  }

  // Mencari dua sisi yang bertemu di tempat yang tidak boleh.
  static InvalidPolygon? _findContact(List<ProjectedCoordinate> ring) {
    final count = ring.length;
    // Sentuhan disimpan dulu, karena bisa jadi ujung dari sisi yang berimpit.
    SelfTouching? touching;
    for (var i = 0; i < count; i++) {
      final a = ring[i];
      final b = ring[(i + 1) % count];
      // Sisi berikutnya boleh berbagi satu ujung, tetapi tidak berbalik arah.
      final c = ring[(i + 2) % count];
      if (distanceToSegment(c, a, b) <= edgeTolerance ||
          distanceToSegment(a, b, c) <= edgeTolerance) {
        return OverlappingEdges(i, (i + 1) % count);
      }
      for (var j = i + 2; j < count; j++) {
        // Sisi terakhir bertetangga dengan sisi pertama.
        if (i == 0 && j == count - 1) continue;
        final relation = relateSegments(
          a,
          b,
          ring[j],
          ring[(j + 1) % count],
          tolerance: edgeTolerance,
        );
        switch (relation) {
          case SegmentRelation.separate:
            continue;
          case SegmentRelation.crossing:
            return SelfIntersection(i, j);
          case SegmentRelation.touching:
            touching ??= SelfTouching(i, j);
          case SegmentRelation.overlapping:
            return OverlappingEdges(i, j);
        }
      }
    }
    return touching;
  }
}

// Hasil pemeriksaan bidang. Nomor sudut dan sisi dimulai dari nol.
// Sisi ke-i menghubungkan sudut ke-i dengan sudut berikutnya.
sealed class PolygonCheck {
  const PolygonCheck();
}

// Bidang sah dan siap diukur.
class ValidPolygon extends PolygonCheck {
  const ValidPolygon(this.polygon);

  // Bidang yang bisa diukur.
  final SimplePolygon polygon;
}

// Bidang ditolak. Setiap alasan punya kelas sendiri.
sealed class InvalidPolygon extends PolygonCheck {
  const InvalidPolygon();
}

// Sudutnya kurang dari tiga.
class InsufficientVertices extends InvalidPolygon {
  const InsufficientVertices(this.count);

  // Jumlah sudut yang diterima, tanpa sudut penutup.
  final int count;
}

// Ada sudut dari zona yang berbeda.
class MixedZones extends InvalidPolygon {
  const MixedZones(this.vertex);

  // Sudut pertama yang zonanya berbeda.
  final int vertex;
}

// Dua sudut berurutan berada di tempat yang sama.
class ZeroLengthEdge extends InvalidPolygon {
  const ZeroLengthEdge(this.edge);

  // Sisi yang tidak punya panjang.
  final int edge;
}

// Dua sudut yang tidak berurutan berada di tempat yang sama.
class DuplicateVertex extends InvalidPolygon {
  const DuplicateVertex(this.first, this.second);

  // Kedua sudut yang sama.
  final int first;
  final int second;
}

// Semua sudut berada di satu garis, jadi tidak ada luasnya.
class CollinearVertices extends InvalidPolygon {
  const CollinearVertices();
}

// Alasan yang melibatkan dua sisi.
sealed class EdgeConflict extends InvalidPolygon {
  const EdgeConflict(this.firstEdge, this.secondEdge);

  // Kedua sisi yang bermasalah.
  final int firstEdge;
  final int secondEdge;
}

// Dua sisi saling memotong.
class SelfIntersection extends EdgeConflict {
  const SelfIntersection(super.firstEdge, super.secondEdge);
}

// Sebuah sudut menempel di sisi lain.
class SelfTouching extends EdgeConflict {
  const SelfTouching(super.firstEdge, super.secondEdge);
}

// Dua sisi berimpit atau berbalik di garis yang sama.
class OverlappingEdges extends EdgeConflict {
  const OverlappingEdges(super.firstEdge, super.secondEdge);
}
