import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';

import '../map_scale.dart';

// Menghitung skala setiap kamera bergerak. Tampilannya dari halaman.
class MapScaleBuilder extends StatelessWidget {
  // Pengendali peta dan penyusun tampilan wajib dikirim.
  const MapScaleBuilder({
    super.key,
    required this.controller,
    required this.builder,
  });

  // Pengendali peta yang skalanya dihitung.
  final MapController controller;

  // Penyusun tampilan skala.
  final Widget Function(MapScale scale) builder;

  // Garis terpanjang yang boleh digambar.
  static const _maxWidth = 64.0;

  // Mendengarkan kamera, lalu menyusun ulang skala.
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: controller.mapEventStream,
      builder: (context, _) {
        // Skala dihitung di garis lintang tengah layar.
        final camera = controller.camera;
        return builder(
          MapScale.fit(
            latitude: camera.center.latitude,
            zoom: camera.zoom,
            maxWidth: _maxWidth,
          ),
        );
      },
    );
  }
}
