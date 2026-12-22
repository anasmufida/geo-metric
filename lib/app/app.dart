import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../features/home/home_page.dart';
import '../features/splash/splash_gate.dart';
import 'startup.dart';

// Widget paling atas, tidak menyimpan data yang berubah.
class GeoMetricApp extends StatelessWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const GeoMetricApp({super.key});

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
      theme: ThemeData(
        // Font bawaan untuk semua teks.
        fontFamily: 'Poppins',
        // Buat susunan warna dari satu warna dasar.
        colorScheme: ColorScheme.fromSeed(
          // Warna dasar aplikasi.
          seedColor: AppColors.ink,
          // Warna latar halaman.
          surface: AppColors.paper,
        ),
      ),
      // Halaman pertama dibungkus splash.
      home: SplashGate(
        // Pekerjaan yang harus selesai dulu.
        steps: startupSteps,
        // Halaman yang disusun setelah pekerjaan selesai.
        builder: (context) => const HomePage(),
      ),
    );
  }
}
