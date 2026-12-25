import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/models/photo_point.dart';
import 'photo_pin.dart';

// Letak titik foto dalam bentuk koordinat peta.
LatLng pinOf(PhotoPoint photo) =>
    LatLng(photo.position.latitude, photo.position.longitude);

// Penanda titik foto di peta. Gambarnya tidak dibaca, supaya peta ringan.
class PhotoPinLayer extends StatelessWidget {
  // Semua data wajib dikirim.
  const PhotoPinLayer({
    super.key,
    required this.photos,
    required this.onSelect,
  });

  // Titik yang digambar, dari yang terbaru.
  final List<PhotoPoint> photos;

  // Aksi saat penanda ditekan, dengan identitasnya.
  final ValueChanged<String> onSelect;

  // Menyusun semua penanda. Yang terbaru digambar paling atas.
  @override
  Widget build(BuildContext context) => MarkerLayer(
    markers: [
      for (final photo in photos.reversed)
        Marker(
          key: ValueKey(photo.id),
          point: pinOf(photo),
          width: PhotoPin.touchSize,
          height: PhotoPin.touchSize,
          child: PhotoPin(
            label: '${photo.name}, penanda nomor ${photo.number}',
            badge: '${photo.number}',
            onTap: () => onSelect(photo.id),
          ),
        ),
    ],
  );
}
