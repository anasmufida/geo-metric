import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/geospatial/geometry/simple_polygon.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/draft_check.dart';
import '../../domain/models/polygon_draft.dart';
import 'vertex_pin.dart';

// Garis, isi, dan penanda sudut draf di atas peta.
class ParcelDraftLayer extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const ParcelDraftLayer({
    super.key,
    required this.draft,
    this.isEditable = true,
    this.hasPins = true,
    this.onSelect,
    this.onDragStart,
    this.onDragMove,
    this.onDragEnd,
  });

  // Draf yang digambar.
  final PolygonDraft draft;

  // Jika false, sudut hanya ditampilkan.
  final bool isEditable;

  // Jika false, hanya garis dan isinya yang digambar.
  final bool hasPins;

  // Aksi saat sudut ditekan, dengan identitasnya.
  final ValueChanged<int>? onSelect;

  // Aksi saat sudut mulai diseret, dengan identitasnya.
  final ValueChanged<int>? onDragStart;

  // Aksi setiap sudut berpindah.
  final ValueChanged<LatLng>? onDragMove;

  // Aksi saat sudut dilepas.
  final VoidCallback? onDragEnd;

  // Tebal garis batas.
  static const _strokeWidth = 3.0;

  // Menyusun bentuk di bawah dan penanda di atas.
  @override
  Widget build(BuildContext context) {
    final points = [
      for (final DraftVertex(:position) in draft.vertices)
        LatLng(position.latitude, position.longitude),
    ];
    return Stack(
      children: [
        if (points.length > 1) _shape(points),
        if (hasPins)
          MarkerLayer(
            markers: [
              for (final (index, vertex) in draft.vertices.indexed)
                Marker(
                  // Penanda tetap sama walaupun nomor urutnya berubah.
                  key: ValueKey(vertex.id),
                  point: points[index],
                  width: VertexPin.touchSize,
                  height: VertexPin.touchSize,
                  child: _pin(index + 1, vertex.id, points[index]),
                ),
            ],
          ),
      ],
    );
  }

  // Menyusun satu penanda.
  Widget _pin(int number, int id, LatLng point) {
    final edit = draft.edit;
    // Selama satu sudut diubah, sudut lain tidak menerima sentuhan.
    final canDrag = isEditable && (edit == null || edit.vertexId == id);
    return VertexPin(
      number: number,
      point: point,
      isSelected: edit?.vertexId == id,
      onTap: isEditable && edit == null ? () => onSelect?.call(id) : null,
      onDragStart: canDrag ? () => onDragStart?.call(id) : null,
      onDragMove: onDragMove,
      onDragEnd: onDragEnd,
    );
  }

  // Menyusun isi bidang, atau garisnya saja jika belum sah.
  Widget _shape(List<LatLng> points) {
    if (draft.check is DraftMeasured) {
      return PolygonLayer(
        polygons: [
          Polygon(
            points: points,
            color: AppColors.draftFill,
            borderColor: AppColors.draftLine,
            borderStrokeWidth: _strokeWidth,
          ),
        ],
      );
    }
    // Dua titik hanya punya satu garis, tanpa sisi penutup.
    final outline = points.length > 2 ? [...points, points.first] : points;
    return PolylineLayer(
      polylines: [
        Polyline(
          points: outline,
          color: AppColors.draftLine,
          strokeWidth: _strokeWidth,
        ),
        // Dua sisi yang bermasalah diberi warna merah.
        if (draft.check case DraftRejected(
          reason: EdgeConflict(:final firstEdge, :final secondEdge),
        ))
          for (final edge in {firstEdge, secondEdge})
            Polyline(
              points: [outline[edge], outline[edge + 1]],
              color: AppColors.error,
              strokeWidth: _strokeWidth,
            ),
      ],
    );
  }
}
