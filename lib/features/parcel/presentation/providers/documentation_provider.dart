import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/documentation_photo.dart';
import '../../domain/models/documentation_scan.dart';
import '../../domain/models/draft_check.dart';
import '../../domain/models/parcel_failure.dart';
import '../../domain/models/parcel_method.dart';
import '../../domain/models/polygon_draft.dart';
import 'parcel_draft_provider.dart';
import 'parcel_providers.dart';
import 'photo_draft_provider.dart';

// Draf yang sedang dibuat dengan cara tertentu.
final _draftProvider = Provider.autoDispose.family<PolygonDraft, ParcelMethod>(
  (ref, method) => switch (method) {
    ParcelMethod.manual => ref.watch(parcelDraftProvider),
    ParcelMethod.photo => ref.watch(photoDraftProvider),
  },
);

// Foto yang boleh dipilih untuk draf. Dihitung ulang setiap draf atau foto
// berubah, jadi tidak pernah memakai bentuk yang lama.
final draftScanProvider = Provider.autoDispose
    .family<AsyncValue<DocumentationScan>, ParcelMethod>((ref, method) {
      final draft = ref.watch(_draftProvider(method));
      return ref.watch(photoCandidatesProvider).whenData((photos) {
        final check = draft.check;
        // Bentuk yang belum sah belum punya bagian dalam.
        if (check is! DraftMeasured) throw ParcelFailure.invalidBoundary;
        return DocumentationScan.of(
          vertices: [for (final vertex in draft.vertices) vertex.position],
          zone: check.zone,
          photos: photos,
        );
      });
    });

// Foto yang boleh dipilih untuk bidang tersimpan, memakai zona yang tersimpan.
final parcelScanProvider = Provider.autoDispose
    .family<AsyncValue<DocumentationScan>, String>((ref, id) {
      final saved = ref.watch(parcelProvider(id));
      final linked = ref.watch(documentationProvider(id));
      final photos = ref.watch(photoCandidatesProvider);
      // Kegagalan salah satunya tidak ditampilkan sebagai daftar kosong.
      for (final value in [saved, linked, photos]) {
        if (value case AsyncError(:final error, :final stackTrace)) {
          return AsyncError(error, stackTrace);
        }
        if (!value.hasValue) return const AsyncLoading();
      }
      return photos.whenData((photos) {
        final parcel = saved.requireValue;
        if (parcel == null) throw ParcelFailure.notFound;
        return DocumentationScan.of(
          vertices: parcel.vertices,
          zone: parcel.summary.measurement.zone,
          photos: photos,
          linkedIds: {
            for (final DocumentationPhoto(:photoId) in linked.requireValue)
              photoId,
          },
        );
      });
    });

// Foto yang ditandai pengguna untuk draf, belum disimpan.
final documentationChoiceProvider = NotifierProvider.autoDispose
    .family<DocumentationChoiceController, Set<String>, ParcelMethod>(
      DocumentationChoiceController.new,
    );

// Pemilik tanda foto dokumentasi satu draf.
class DocumentationChoiceController extends Notifier<Set<String>> {
  // Cara membuat bidang wajib dikirim.
  DocumentationChoiceController(this._method);

  // Cara bidang dibuat.
  final ParcelMethod _method;

  // Mulai kosong. Pilihan dibuang saat batas yang diterapkan berubah,
  // karena foto yang tadinya di dalam bisa menjadi di luar.
  @override
  Set<String> build() {
    ref.listen(_draftProvider(_method), (before, after) {
      if (before != null && !_hasSameOutline(before, after)) state = const {};
    });
    return const {};
  }

  // Mengganti seluruh pilihan.
  void choose(Set<String> photoIds) => state = Set.unmodifiable(photoIds);

  // Membandingkan letak semua sudut menurut urutannya.
  static bool _hasSameOutline(PolygonDraft before, PolygonDraft after) {
    final a = before.committed;
    final b = after.committed;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].position != b[i].position) return false;
    }
    return true;
  }
}

// Pilihan yang masih berlaku. Foto yang sudah dihapus tidak ikut.
final chosenDocumentationProvider = Provider.autoDispose
    .family<Set<String>, ParcelMethod>((ref, method) {
      final chosen = ref.watch(documentationChoiceProvider(method));
      if (chosen.isEmpty) return const {};
      final scan = ref.watch(draftScanProvider(method)).value;
      return {
        for (final DocumentationCandidate(:photo)
            in scan?.candidates ?? const <DocumentationCandidate>[])
          if (chosen.contains(photo.photoId)) photo.photoId,
      };
    });
