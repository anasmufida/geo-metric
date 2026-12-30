import '../../../../core/geospatial/measurement/grid_distance.dart';
import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/models/geospatial_failure.dart';
import '../../../../core/geospatial/projection/tm3_transformer.dart';
import 'draft_check.dart';
import 'parcel_corner.dart';
import 'vertex_source.dart';

// Satu sudut draf.
class DraftVertex {
  // Semua data wajib dikirim.
  const DraftVertex({
    required this.id,
    required this.position,
    required this.source,
  });

  // Identitas yang tetap sama walaupun nomor urutnya berubah.
  final int id;

  // Letak sudut. Untuk titik foto, isinya salinan saat dipilih.
  final GeographicCoordinate position;

  // Asal letak di atas.
  final VertexSource source;

  // Identitas titik foto asalnya. Null untuk sudut yang ditandai di peta.
  String? get photoId => switch (source) {
    PhotoSource(:final photoId) => photoId,
    ManualSource() => null,
  };
}

// Perubahan posisi yang masih berupa pratinjau.
class VertexEdit {
  // Semua data wajib dikirim.
  const VertexEdit({
    required this.vertexId,
    required this.position,
    required this.source,
    required this.isDragging,
  });

  // Sudut yang sedang diubah.
  final int vertexId;

  // Letak pratinjau.
  final GeographicCoordinate position;

  // Asal letak pratinjau. Baru menggantikan asal sudut setelah diterapkan.
  final VertexSource source;

  // True saat sudut diseret langsung, false saat halaman Edit posisi terbuka.
  final bool isDragging;
}

// Bidang yang sedang digambar. Setiap perubahan membuat objek baru.
class PolygonDraft {
  // Draf baru dimulai kosong.
  PolygonDraft({
    List<DraftVertex> committed = const [],
    List<List<DraftVertex>> history = const [],
    this.edit,
    this.nextId = 1,
  }) : committed = List.unmodifiable(committed),
       history = List.unmodifiable(history);

  // Sudut yang sudah diterapkan, menurut urutan batas.
  final List<DraftVertex> committed;

  // Daftar sudut sebelum setiap perubahan, untuk Urungkan.
  final List<List<DraftVertex>> history;

  // Pratinjau perubahan posisi. Null saat menggambar biasa.
  final VertexEdit? edit;

  // Identitas untuk sudut berikutnya. Tidak pernah dipakai ulang.
  final int nextId;

  // Sudut yang tampil di peta, termasuk pratinjau.
  late final List<DraftVertex> vertices = List.unmodifiable([
    for (final vertex in committed)
      if (vertex.id == edit?.vertexId)
        DraftVertex(
          id: vertex.id,
          position: edit!.position,
          source: edit!.source,
        )
      else
        vertex,
  ]);

  // Hasil pemeriksaan sudut yang tampil. Dihitung sekali untuk setiap draf.
  late final DraftCheck check = DraftCheck.of([
    for (final vertex in vertices) vertex.position,
  ]);

  // Sudut yang siap disimpan, menurut urutan batas.
  List<ParcelCorner> get corners => [
    for (final DraftVertex(:position, :source) in vertices)
      ParcelCorner(position: position, source: source),
  ];

  // Jumlah sudut yang tampil yang letaknya disalin dari foto.
  int get photoCount =>
      vertices.where((vertex) => vertex.source is PhotoSource).length;

  // Jumlah sudut yang letaknya perkiraan, bukan posisi HP.
  int get estimateCount => estimatesIn(vertices.map((v) => v.source));

  // Tanda ada perubahan yang bisa diurungkan.
  bool get canUndo => history.isNotEmpty;

  // Jarak pratinjau dari letak semula dalam meter. Null jika tidak terhitung.
  double? get movedDistance {
    final edit = this.edit;
    if (edit == null) return null;
    final origin = committed.firstWhere((v) => v.id == edit.vertexId);
    try {
      final ends = Tm3Transformer.projectVertices([
        origin.position,
        edit.position,
      ]).vertices;
      return gridDistance(ends.first, ends.last);
    } on GeospatialFailure {
      return null;
    }
  }

  // Mengganti daftar sudut dan mencatat yang lama untuk Urungkan.
  PolygonDraft commit(List<DraftVertex> next, {int? nextId}) => PolygonDraft(
    committed: next,
    history: [...history, committed],
    nextId: nextId ?? this.nextId,
  );

  // Mengganti pratinjau tanpa mengubah sudut yang sudah diterapkan.
  PolygonDraft preview(VertexEdit? edit) => PolygonDraft(
    committed: committed,
    history: history,
    edit: edit,
    nextId: nextId,
  );

  // Kembali ke daftar sudut sebelum perubahan terakhir.
  PolygonDraft undone() => PolygonDraft(
    committed: history.last,
    history: history.sublist(0, history.length - 1),
    nextId: nextId,
  );
}
