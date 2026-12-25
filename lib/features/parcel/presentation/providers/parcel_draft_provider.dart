import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../domain/models/polygon_draft.dart';
import '../../domain/models/vertex_source.dart';

// Draf bidang di memori. Hilang saat halaman Gambar Manual ditutup.
final parcelDraftProvider =
    NotifierProvider.autoDispose<ParcelDraftController, PolygonDraft>(
      ParcelDraftController.new,
    );

// Pemilik draf dan semua perubahan yang boleh dilakukan padanya.
class ParcelDraftController extends Notifier<PolygonDraft> {
  // Mulai dari draf kosong.
  @override
  PolygonDraft build() => PolygonDraft();

  // Menambah sudut di akhir urutan.
  void add(GeographicCoordinate position) {
    if (state.edit != null) return;
    // Tekanan ganda di tempat yang persis sama bukan sudut baru.
    if (state.committed.lastOrNull?.position == position) return;
    state = state.commit([
      ...state.committed,
      DraftVertex(
        id: state.nextId,
        position: position,
        source: const ManualSource(),
      ),
    ], nextId: state.nextId + 1);
  }

  // Membuka Edit posisi untuk satu sudut.
  void openEditor(int vertexId) => _begin(vertexId, isDragging: false);

  // Mulai menyeret. Di dalam Edit posisi, pratinjau yang ada diteruskan.
  void startDrag(int vertexId) => _begin(vertexId, isDragging: true);

  // Memulai pratinjau dari letak sekarang.
  void _begin(int vertexId, {required bool isDragging}) {
    if (state.edit != null) return;
    final vertex = state.committed
        .where((vertex) => vertex.id == vertexId)
        .firstOrNull;
    if (vertex == null) return;
    state = state.preview(
      VertexEdit(
        vertexId: vertexId,
        position: vertex.position,
        isDragging: isDragging,
      ),
    );
  }

  // Memindahkan pratinjau.
  void moveTo(GeographicCoordinate position) {
    final edit = state.edit;
    if (edit == null || edit.position == position) return;
    state = state.preview(
      VertexEdit(
        vertexId: edit.vertexId,
        position: position,
        isDragging: edit.isDragging,
      ),
    );
  }

  // Menerapkan seretan langsung. Seretan di Edit posisi menunggu tombolnya.
  void endDrag() {
    if (state.edit?.isDragging ?? false) applyEdit();
  }

  // Menerapkan pratinjau sebagai satu perubahan.
  void applyEdit() {
    final edit = state.edit;
    if (edit == null) return;
    final origin = state.committed.firstWhere((v) => v.id == edit.vertexId);
    // Posisi yang tidak berubah tidak perlu diurungkan.
    state = origin.position == edit.position
        ? state.preview(null)
        : state.commit(state.vertices);
  }

  // Membuang pratinjau. Sudut kembali ke letak semula.
  void cancelEdit() {
    if (state.edit != null) state = state.preview(null);
  }

  // Menghapus sudut yang sedang dipilih.
  void removeSelected() {
    final edit = state.edit;
    if (edit == null) return;
    state = state.commit([
      for (final vertex in state.committed)
        if (vertex.id != edit.vertexId) vertex,
    ]);
  }

  // Mengurungkan perubahan terakhir.
  void undo() {
    if (state.edit == null && state.canUndo) state = state.undone();
  }
}
