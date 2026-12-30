import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../geotag/presentation/providers/photo_providers.dart';
import '../../domain/models/photo_candidate.dart';
import '../../domain/models/polygon_draft.dart';

// Titik foto yang bisa dipilih. Data yang tidak dipakai bidang tidak diteruskan.
final photoCandidatesProvider =
    Provider.autoDispose<AsyncValue<List<PhotoCandidate>>>(
      (ref) => ref
          .watch(photoPointsProvider)
          .whenData(
            (photos) => List.unmodifiable([
              for (final photo in photos)
                PhotoCandidate(
                  photoId: photo.id,
                  number: photo.number,
                  name: photo.name,
                  position: photo.position,
                  method: photo.method,
                  accuracy: photo.accuracy,
                  capturedAt: photo.capturedAt,
                  fileName: photo.fileName,
                ),
            ]),
          ),
    );

// Draf dari titik foto di memori. Hilang saat halamannya ditutup.
final photoDraftProvider =
    NotifierProvider.autoDispose<PhotoDraftController, PolygonDraft>(
      PhotoDraftController.new,
    );

// Pemilik pilihan titik foto. Urutannya hanya mengikuti urutan menekan.
class PhotoDraftController extends Notifier<PolygonDraft> {
  // Mulai dari draf kosong.
  @override
  PolygonDraft build() => PolygonDraft();

  // Memilih titik di akhir urutan. Titik yang sudah dipilih diabaikan.
  void select(PhotoCandidate photo) {
    if (_has(photo.photoId)) return;
    state = state.commit([
      ...state.committed,
      DraftVertex(
        id: state.nextId,
        // Letaknya disalin sekarang, tidak dibaca lagi dari titik foto.
        position: photo.position,
        source: photo.asSource,
      ),
    ], nextId: state.nextId + 1);
  }

  // Melepas titik. Urutan titik lain tetap.
  void release(String photoId) {
    if (!_has(photoId)) return;
    state = state.commit([
      for (final vertex in state.committed)
        if (vertex.photoId != photoId) vertex,
    ]);
  }

  // Mengurungkan pemilihan atau pelepasan terakhir.
  void undo() {
    if (state.canUndo) state = state.undone();
  }

  // Memeriksa apakah titik sudah dipilih.
  bool _has(String photoId) =>
      state.committed.any((vertex) => vertex.photoId == photoId);
}
