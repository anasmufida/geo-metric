import 'package:flutter/material.dart';

import 'app_colors.dart';

// Kumpulan gaya teks aplikasi.
abstract final class AppTypography {
  // Nama font untuk semua teks.
  static const fontFamily = 'Poppins';

  // Daftar gaya teks yang dibaca widget lewat tema.
  static final textTheme = TextTheme(
    // Angka atau judul paling besar.
    displayLarge: _style(32, 42, FontWeight.w500, spacing: -0.85),
    // Judul besar.
    headlineLarge: _style(28, 36, FontWeight.w600, spacing: 0),
    // Judul sedang.
    headlineMedium: _style(22, 29, FontWeight.w600, spacing: -1),
    // Judul halaman dan judul sheet.
    titleLarge: _style(18, 23, FontWeight.w600),
    // Nilai penting, misalnya angka luas.
    titleMedium: _style(16, 21, FontWeight.w600),
    // Teks tab yang sedang aktif.
    titleSmall: _style(14, 18, FontWeight.w600),
    // Judul baris dan isi kolom input.
    bodyLarge: _style(14, 18, FontWeight.w500),
    // Kalimat penjelasan, jarak barisnya lebih longgar.
    bodyMedium: _style(14, 21, FontWeight.w400),
    // Keterangan kecil.
    bodySmall: _style(12, 16, FontWeight.w400),
    // Teks tombol.
    labelLarge: _style(14, 18, FontWeight.w500),
    // Teks chip dan pesan status.
    labelMedium: _style(12, 16, FontWeight.w500),
    // Teks paling kecil, misalnya koordinat di daftar foto.
    labelSmall: _style(11, 14, FontWeight.w500),
  );

  // Membuat satu gaya teks dari ukuran, tinggi baris, dan ketebalan.
  static TextStyle _style(
    double size,
    double lineHeight,
    FontWeight weight, {
    // Sebagian besar teks dirapatkan 0,25.
    double spacing = -0.25,
  }) {
    // Susun semua nilai menjadi satu gaya.
    return TextStyle(
      // Jenis font.
      fontFamily: fontFamily,
      // Ukuran huruf.
      fontSize: size,
      // Flutter meminta tinggi baris sebagai kelipatan ukuran huruf.
      height: lineHeight / size,
      // Bagi sisa ruang sama rata agar huruf tepat di tengah baris.
      leadingDistribution: TextLeadingDistribution.even,
      // Ketebalan huruf.
      fontWeight: weight,
      // Jarak antarhuruf.
      letterSpacing: spacing,
      // Warna bawaan teks.
      color: AppColors.ink,
    );
  }
}
