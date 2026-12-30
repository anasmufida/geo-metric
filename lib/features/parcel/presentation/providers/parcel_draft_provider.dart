import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../domain/models/photo_candidate.dart';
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
        source: vertex.source,
        isDragging: isDragging,
      ),
    );
  }

  // Memindahkan pratinjau. Letak yang benar-benar berpindah tidak lagi
  // berasal dari foto, sedangkan letak semula tetap memakai asalnya.
  void moveTo(GeographicCoordinate position) {
    final edit = state.edit;
    if (edit == null || edit.position == position) return;
    final origin = _origin(edit);
    state = state.preview(
      VertexEdit(
        vertexId: edit.vertexId,
        position: position,
        source: origin.position == position
            ? origin.source
            : const ManualSource(),
        isDragging: edit.isDragging,
      ),
    );
  }

  // Menempelkan pratinjau ke titik foto. Hanya sudut terpilih yang berubah.
  // Foto yang sudah dipakai sudut lain ditolak.
  void snapTo(PhotoCandidate photo) {
    final edit = state.edit;
    if (edit == null) return;
    final isUsed = state.committed.any(
      (vertex) => vertex.id != edit.vertexId && vertex.photoId == photo.photoId,
    );
    if (isUsed) return;
    state = state.preview(
      VertexEdit(
        vertexId: edit.vertexId,
        // Letaknya disalin sekarang, tidak dibaca lagi dari titik foto.
        position: photo.position,
        source: photo.asSource,
        isDragging: false,
      ),
    );
  }

  // Mengembalikan pratinjau yang dicatat sebelum memilih foto.
  void restoreEdit(VertexEdit edit) {
    if (state.edit?.vertexId == edit.vertexId) state = state.preview(edit);
  }

  // Sudut sebelum pratinjau.
  DraftVertex _origin(VertexEdit edit) =>
      state.committed.firstWhere((vertex) => vertex.id == edit.vertexId);

  // Menerapkan seretan langsung. Seretan di Edit posisi menunggu tombolnya.
  void endDrag() {
    if (state.edit?.isDragging ?? false) applyEdit();
  }

  // Menerapkan pratinjau sebagai satu perubahan.
  void applyEdit() {
    final edit = state.edit;
    if (edit == null) return;
    final origin = _origin(edit);
    // Letak dan asal yang tidak berubah tidak perlu diurungkan.
    state = origin.position == edit.position && origin.source == edit.source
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
