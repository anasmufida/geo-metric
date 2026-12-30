import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/map/map_label.dart';
import '../../domain/models/parcel.dart';
import '../draft_text.dart';

// Sudut bidang dalam bentuk koordinat peta.
List<LatLng> outlineOf(Parcel parcel) => [
  for (final vertex in parcel.vertices)
    LatLng(vertex.latitude, vertex.longitude),
];

// Batas dan nama bidang tersimpan di atas peta.
class SavedParcelLayer extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const SavedParcelLayer({super.key, required this.parcels, this.onSelect});

  // Bidang yang digambar.
  final List<Parcel> parcels;

  // Aksi saat nama bidang ditekan. Jika null, nama tidak ditampilkan.
  final ValueChanged<String>? onSelect;

  // Bidang yang tampil lebih sempit dari ini tidak diberi nama.
  static const _minLabelWidth = 48.0;

  // Ruang untuk nama, cukup sampai huruf dua kali lebih besar.
  static const _labelArea = Size(280, 96);

  // Menyusun batas di bawah dan nama di atas.
  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    return Stack(
      children: [
        PolygonLayer(
          polygons: [
            for (final parcel in parcels)
              Polygon(
                points: outlineOf(parcel),
                color: AppColors.parcelFill,
                borderColor: AppColors.parcelLine,
                borderStrokeWidth: 3,
              ),
          ],
        ),
        if (onSelect case final onSelect?)
          MarkerLayer(
            markers: [
              for (final parcel in parcels)
                ?_label(parcel, camera, () => onSelect(parcel.summary.id)),
            ],
          ),
      ],
    );
  }

  // Menyusun nama di tengah bidang. Null jika bidangnya terlalu kecil.
  Marker? _label(Parcel parcel, MapCamera camera, VoidCallback onTap) {
    final bounds = LatLngBounds.fromPoints(outlineOf(parcel));
    final width =
        camera.projectAtZoom(bounds.northEast).dx -
        camera.projectAtZoom(bounds.southWest).dx;
    if (width < _minLabelWidth) return null;
    final ParcelSummary(:id, :name, :measurement) = parcel.summary;
    return Marker(
      key: ValueKey(id),
      point: bounds.center,
      width: _labelArea.width,
      height: _labelArea.height,
      child: Center(
        child: MapLabel(
          onTap: onTap,
          child: Text(
            '$name  ·  ${hectareText(measurement.area)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
