import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/constants/app_icons.dart';

// Tempat semua tes dijalankan.
void main() {
  // Siapkan lingkungan tes agar aset bisa dibaca.
  TestWidgetsFlutterBinding.ensureInitialized();

  // Tes semua ikon ikut dibawa aplikasi.
  test('setiap ikon terdaftar bisa dibaca dari aset aplikasi', () async {
    // Periksa ikon satu per satu.
    for (final path in AppIcons.all) {
      // Baca isi berkas, gagal jika berkas tidak ada.
      final svg = await rootBundle.loadString(path);
      // Pastikan kanvasnya masih 24 x 24.
      expect(svg, contains('viewBox="0 0 24 24"'), reason: path);
      // Pastikan warnanya bisa diganti dari kode.
      expect(svg, contains('currentColor'), reason: path);
    }
  });

  // Tes daftar ikon sama dengan isi folder.
  test('tidak ada SVG yang belum terdaftar', () {
    // Kumpulkan semua SVG di folder ikon.
    final files = [
      for (final file in Directory('assets/icons').listSync(recursive: true))
        if (file.path.endsWith('.svg')) file.path,
    ];
    // Pastikan isinya sama, urutan boleh berbeda.
    expect(files, unorderedEquals(AppIcons.all));
  });

  // Tes tidak ada berkas kembar.
  test('tidak ada ikon yang isinya sama', () {
    // Ambil isi semua berkas. Set membuang isi yang kembar.
    final contents = {
      for (final path in AppIcons.all) File(path).readAsStringSync(),
    };
    // Pastikan tidak ada yang terbuang.
    expect(contents, hasLength(AppIcons.all.length));
  });

  // Tes ikon dua tingkat kepekatan masih utuh.
  test('ikon duotone punya bagian setengah transparan', () {
    // Pilih ikon duotone saja.
    final duotone = AppIcons.all.where((path) => path.contains('duotone'));
    // Pastikan ikonnya memang ada.
    expect(duotone, isNotEmpty);
    // Periksa ikon satu per satu.
    for (final path in duotone) {
      // Pastikan bagian yang lebih pudar tidak hilang.
      expect(File(path).readAsStringSync(), contains('opacity=".5"'));
    }
  });
}
