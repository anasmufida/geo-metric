import 'package:flutter/material.dart';

import '../core/map/map_config.dart';
import '../core/map/network_tiles.dart';
import '../core/theme/app_theme.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/splash/splash_gate.dart';
import 'reduced_motion_scope.dart';
import 'startup.dart';

// Widget paling atas, tidak menyimpan data yang berubah.
class GeoMetricApp extends StatelessWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const GeoMetricApp({super.key, this.createTiles = NetworkTiles.create});

  // Pembuat pengambil tile peta. Bisa diganti saat tes.
  final TileProviderFactory createTiles;

  // Menyusun tampilan aplikasi.
  @override
  Widget build(BuildContext context) {
    // Kerangka aplikasi: mengurus tema dan perpindahan halaman.
    return MaterialApp(
      // Nama aplikasi yang dibaca sistem.
      title: 'GeoMetric',
      // Hilangkan pita "DEBUG" di pojok layar.
      debugShowCheckedModeBanner: false,
      // Tema untuk semua halaman.
      theme: AppTheme.light,
      // Ikuti pengaturan Reduce Motion iOS di semua halaman.
      builder: (context, page) => ReducedMotionScope(child: page!),
      // Halaman pertama dibungkus splash.
      home: SplashGate(
        // Pekerjaan yang harus selesai dulu.
        steps: startupSteps,
        // Halaman yang disusun setelah pekerjaan selesai.
        builder: (context) => HomePage(createTiles: createTiles),
      ),
    );
  }
}
