import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

// Fungsi pertama yang dijalankan saat aplikasi dibuka.
void main() {
  // Tampilkan widget utama, dengan penyimpan keadaan bersama di luarnya.
  runApp(const ProviderScope(child: GeoMetricApp()));
}
