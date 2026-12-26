import 'dart:ui';

import 'package:latlong2/latlong.dart';

import '../domain/models/photo_candidate.dart';
import '../domain/models/polygon_draft.dart';

// Satu penanda yang bisa dipilih atau dilepas.
class PhotoChoice {
  // Semua data wajib dikirim.
  const PhotoChoice({
    required this.photoId,
    required this.name,
    required this.point,
    required this.order,
    required this.isDeleted,
  });

  // Identitas titik foto.
  final String photoId;

  // Nama beserta nomor penandanya di peta.
  final String name;

  // Letak penanda.
  final LatLng point;

  // Urutan sudut mulai dari 1. Null jika belum dipilih.
  final int? order;

  // Tanda titik fotonya dihapus setelah dipilih.
  final bool isDeleted;

  // Keterangan pilihan untuk sheet dan pembaca layar.
  String get status => switch (order) {
    null => 'Belum dipilih',
    final order when isDeleted => 'Titik $order, fotonya sudah dihapus',
    final order => 'Titik $order',
  };
}

// Menggabungkan titik foto yang ada dengan isi draf.
// Titik terpilih berada di akhir, supaya digambar paling atas.
List<PhotoChoice> photoChoices(
  List<PhotoCandidate> candidates,
  PolygonDraft draft,
) {
  final names = {
    for (final photo in candidates)
      photo.photoId: '${photo.name} (nomor ${photo.number})',
  };
  final chosen = {for (final vertex in draft.vertices) vertex.photoId};
  return [
    // Daftarnya dari yang terbaru, jadi dibalik supaya yang terbaru di atas.
    for (final photo in candidates.reversed)
      if (!chosen.contains(photo.photoId))
        PhotoChoice(
          photoId: photo.photoId,
          name: names[photo.photoId]!,
          point: LatLng(photo.position.latitude, photo.position.longitude),
          order: null,
          isDeleted: false,
        ),
    for (final (index, vertex) in draft.vertices.indexed)
      if (vertex.photoId case final photoId?)
        PhotoChoice(
          photoId: photoId,
          name: names[photoId] ?? 'Titik foto yang dihapus',
          // Letak dari draf, sama dengan sudut yang akan disimpan.
          point: LatLng(vertex.position.latitude, vertex.position.longitude),
          order: index + 1,
          isDeleted: !names.containsKey(photoId),
        ),
  ];
}

// Mengumpulkan pilihan yang penandanya bertumpuk dengan yang ditekan.
// Yang tampil paling atas berada di urutan pertama.
List<PhotoChoice> overlapping(
  List<PhotoChoice> choices,
  String photoId, {
  required double distance,
  required Offset Function(LatLng point) toScreen,
}) {
  final tapped = choices.where((c) => c.photoId == photoId).firstOrNull;
  if (tapped == null) return const [];
  final center = toScreen(tapped.point);
  return [
    for (final choice in choices.reversed)
      if ((toScreen(choice.point) - center).distance < distance) choice,
  ];
}
