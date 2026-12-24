import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../map/basemap.dart';

// Peta dasar pilihan pengguna, dipakai bersama oleh semua halaman peta.
// Tidak disimpan, jadi kembali ke awal saat aplikasi dibuka lagi.
final basemapProvider = NotifierProvider<SelectedBasemap, BasemapType>(
  SelectedBasemap.new,
);

// Pemilik pilihan peta dasar.
class SelectedBasemap extends Notifier<BasemapType> {
  // Pilihan awal.
  @override
  BasemapType build() => BasemapType.openStreetMap;

  // Mengganti pilihan.
  void select(BasemapType type) => state = type;
}
