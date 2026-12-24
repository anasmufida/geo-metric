import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_typography.dart';

// Tema aplikasi: menyambungkan token ke widget bawaan Flutter.
abstract final class AppTheme {
  // Tema terang, satu-satunya tema aplikasi.
  static final light = ThemeData(
    // Font bawaan untuk semua teks.
    fontFamily: AppTypography.fontFamily,
    // Gaya teks menurut perannya.
    textTheme: AppTypography.textTheme,
    // Susunan warna menurut perannya.
    colorScheme: _colorScheme,
    // Warna latar halaman.
    scaffoldBackgroundColor: AppColors.paper,
    // Tampilan bawaan ikon.
    iconTheme: const IconThemeData(
      // Warna ikon.
      color: AppColors.ink,
      // Ukuran ikon.
      size: AppSizes.iconLarge,
    ),
    // Tampilan garis pemisah.
    dividerTheme: const DividerThemeData(
      // Warna garis.
      color: AppColors.divider,
      // Tebal garis.
      thickness: 1,
      // Ruang yang dipakai garis, dibuat sama dengan tebalnya.
      space: 1,
    ),
    // Tampilan bar dan lingkaran loading.
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      // Warna bagian yang terisi.
      color: AppColors.ink,
      // Warna jalur bar.
      linearTrackColor: AppColors.surfaceMuted,
    ),
    // Tampilan tombol berisi warna.
    filledButtonTheme: FilledButtonThemeData(style: _filledButton),
    // Tampilan tombol teks.
    textButtonTheme: TextButtonThemeData(style: _textButton),
    // Tampilan kolom input.
    inputDecorationTheme: _input,
    // Tampilan sheet dari bawah layar.
    bottomSheetTheme: const BottomSheetThemeData(
      // Warna dasar sheet.
      backgroundColor: AppColors.paper,
      // Warna gelap di belakang sheet.
      modalBarrierColor: AppColors.scrim,
      // Sheet tidak memakai bayangan.
      elevation: 0,
      // Bayangan juga mati saat sheet menutupi layar.
      modalElevation: 0,
      // Bentuk sudut sheet.
      shape: RoundedRectangleBorder(
        // Keempat sudut membulat karena sheet mengambang.
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sheet)),
      ),
    ),
  );

  // Warna yang dibaca widget bawaan Flutter.
  static final _colorScheme = ColorScheme.fromSeed(
    // Warna dasar untuk peran yang tidak diisi sendiri.
    seedColor: AppColors.ink,
    // Peran sisanya dibuat abu-abu agar tidak muncul warna asing.
    dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
    // Warna tombol utama.
    primary: AppColors.ink,
    // Warna teks di atas tombol utama.
    onPrimary: AppColors.paper,
    // Warna aksen untuk ikon.
    secondary: AppColors.accent,
    // Warna teks di atas aksen.
    onSecondary: AppColors.ink,
    // Warna kesalahan dan tindakan hapus.
    error: AppColors.error,
    // Warna teks di atas warna kesalahan.
    onError: AppColors.paper,
    // Warna dasar halaman dan kartu.
    surface: AppColors.paper,
    // Warna teks utama.
    onSurface: AppColors.ink,
    // Warna teks pendukung.
    onSurfaceVariant: AppColors.muted,
    // Warna latar input dan tombol kedua.
    surfaceContainerHighest: AppColors.surfaceMuted,
    // Warna garis tipis.
    outlineVariant: AppColors.divider,
    // Warna gelap di belakang sheet.
    scrim: AppColors.scrim,
  );

  // Gaya tombol berisi warna.
  static final _filledButton = FilledButton.styleFrom(
    // Warna tombol.
    backgroundColor: AppColors.ink,
    // Warna teks dan ikon tombol.
    foregroundColor: AppColors.paper,
    // Warna tombol saat tidak bisa ditekan.
    disabledBackgroundColor: AppColors.disabled,
    // Warna teks saat tidak bisa ditekan.
    disabledForegroundColor: AppColors.muted,
    // Ukuran terkecil. Lebarnya diatur oleh pemakai tombol.
    minimumSize: const Size(AppSizes.button, AppSizes.button),
    // Jarak teks ke sisi kiri dan kanan.
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
    // Bentuk kapsul.
    shape: const StadiumBorder(),
    // Gaya tulisan tombol.
    textStyle: AppTypography.textTheme.labelLarge,
    // Ukuran ikon di dalam tombol.
    iconSize: AppSizes.iconMedium,
  );

  // Gaya tombol teks, misalnya Batal.
  static final _textButton = TextButton.styleFrom(
    // Warna tulisan.
    foregroundColor: AppColors.ink,
    // Warna tulisan saat tidak bisa ditekan.
    disabledForegroundColor: AppColors.muted,
    // Ukuran terkecil agar mudah ditekan.
    minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
    // Jarak teks ke sisi kiri dan kanan.
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
    // Bentuk kapsul.
    shape: const StadiumBorder(),
    // Gaya tulisan tombol.
    textStyle: AppTypography.textTheme.labelLarge,
  );

  // Gaya kolom input.
  static final _input = InputDecorationThemeData(
    // Beri warna latar pada kolom.
    filled: true,
    // Pilih warna latar menurut keadaan kolom.
    fillColor: WidgetStateColor.resolveWith(
      // Kolom nonaktif lebih gelap dari kolom biasa.
      (states) => states.contains(WidgetState.disabled)
          ? AppColors.disabled
          : AppColors.surfaceMuted,
    ),
    // Buang jarak tambahan bawaan Flutter.
    isDense: true,
    // Teks 18 ditambah jarak 15 di atas dan bawah menjadi tinggi 48.
    // Flutter menambah 4 di kiri dan kanan, jadi 12 menghasilkan jarak 16.
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s12,
      vertical: 15,
    ),
    // Gaya contoh isian.
    hintStyle: AppTypography.textTheme.bodyLarge?.copyWith(
      // Warna lebih pudar dari isi sebenarnya.
      color: AppColors.muted,
      // Huruf lebih tipis dari isi sebenarnya.
      fontWeight: FontWeight.w400,
    ),
    // Gaya pesan kesalahan.
    errorStyle: AppTypography.textTheme.labelMedium?.copyWith(
      // Warna kesalahan.
      color: AppColors.error,
    ),
    // Kolom biasa tanpa garis tepi.
    border: _inputBorder(null),
    // Kolom aktif tanpa garis tepi.
    enabledBorder: _inputBorder(null),
    // Kolom nonaktif tanpa garis tepi.
    disabledBorder: _inputBorder(null),
    // Garis gelap saat kolom sedang diisi.
    focusedBorder: _inputBorder(AppColors.ink),
    // Garis merah saat isi kolom salah.
    errorBorder: _inputBorder(AppColors.error),
    // Garis tetap merah saat isi yang salah sedang diperbaiki.
    focusedErrorBorder: _inputBorder(AppColors.error),
  );

  // Membuat bentuk tepi kolom input. Warna null berarti tanpa garis.
  static OutlineInputBorder _inputBorder(Color? color) {
    // Bentuk kapsul dengan garis sesuai warna.
    return OutlineInputBorder(
      // Sudut membulat penuh.
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.pill)),
      // Garis setebal 1,5, atau tidak digambar sama sekali.
      borderSide: color == null
          ? BorderSide.none
          : BorderSide(color: color, width: 1.5),
    );
  }
}
