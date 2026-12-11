import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import 'splash_logo.dart';

// Tampilan splash: logo, bar loading, dan nama aplikasi.
class SplashView extends StatelessWidget {
  // Data yang harus dikirim saat widget dipakai.
  const SplashView({
    super.key,
    required this.progress,
    required this.onProgressShown,
    this.onRetry,
  });

  // Kemajuan pemuatan, dari 0 sampai 1.
  final double progress;

  // Dipanggil setelah gerakan bar selesai.
  final VoidCallback onProgressShown;

  // Aksi tombol coba lagi. Bernilai null jika tidak ada masalah.
  final VoidCallback? onRetry;

  // Menyusun tampilan splash.
  @override
  Widget build(BuildContext context) {
    // Atur gaya status bar selama splash tampil.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Ikon status bar gelap agar terbaca di latar putih.
      value: SystemUiOverlayStyle.dark,
      // Lapisan dasar yang memberi warna latar dan gaya teks.
      child: Material(
        // Latar putih, sama dengan splash native.
        color: AppColors.paper,
        // Tumpuk isi splash dengan posisi masing-masing.
        child: Stack(
          children: [
            // Logo tepat di tengah layar.
            const Center(child: SplashLogo()),
            // Letakkan bar mulai dari titik tengah layar.
            Align(
              alignment: Alignment.center,
              // Geser turun setengah tinggi agar tepi atasnya di titik tengah.
              child: FractionalTranslation(
                translation: const Offset(0, 0.5),
                // Beri jarak 89 dari titik tengah ke bar.
                child: Padding(
                  padding: const EdgeInsets.only(top: 89),
                  // Tampilkan bar, atau pesan jika pemuatan gagal.
                  child: onRetry == null ? _buildBar() : _buildError(),
                ),
              ),
            ),
            // Nama aplikasi hanya tampil jika tidak ada masalah.
            if (onRetry == null)
              // Tempelkan nama di bagian bawah layar.
              const Positioned(
                // Mulai dari tepi kiri.
                left: 0,
                // Sampai tepi kanan.
                right: 0,
                // Jarak 64 dari tepi bawah.
                bottom: 64,
                child: Text(
                  // Tulisan nama aplikasi.
                  'GeoMetric',
                  // Teks rata tengah.
                  textAlign: TextAlign.center,
                  // Ukuran tetap, karena nama ini bagian dari logo.
                  textScaler: TextScaler.noScaling,
                  // Gaya tulisan nama aplikasi.
                  style: TextStyle(
                    // Jenis font.
                    fontFamily: 'Poppins',
                    // Ketebalan SemiBold.
                    fontWeight: FontWeight.w600,
                    // Ukuran huruf.
                    fontSize: 22,
                    // Tinggi baris 29, ditulis sebagai kelipatan ukuran huruf.
                    height: 29 / 22,
                    // Rapatkan jarak antarhuruf.
                    letterSpacing: -1,
                    // Warna tulisan.
                    color: AppColors.ink,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Membuat bar loading.
  Widget _buildBar() {
    // Gerakkan nilai bar secara halus setiap progress berubah.
    return TweenAnimationBuilder<double>(
      // Bergerak dari nilai terakhir menuju progress terbaru.
      tween: Tween(begin: 0, end: progress),
      // Lama gerakan setengah detik.
      duration: const Duration(milliseconds: 500),
      // Pelan di awal dan akhir gerakan.
      curve: Curves.easeInOut,
      // Beri tahu pengatur splash saat gerakan selesai.
      onEnd: onProgressShown,
      // Gambar bar sesuai nilai saat ini.
      builder: (context, value, _) => SizedBox(
        // Lebar bar.
        width: 96,
        child: LinearProgressIndicator(
          // Bagian bar yang terisi.
          value: value,
          // Tinggi bar.
          minHeight: 3,
          // Ujung bar sedikit membulat.
          borderRadius: BorderRadius.circular(2),
          // Warna bagian yang terisi.
          color: AppColors.ink,
          // Warna bagian yang belum terisi.
          backgroundColor: AppColors.progressTrack,
          // Teks yang dibacakan pembaca layar.
          semanticsLabel: 'Memuat',
        ),
      ),
    );
  }

  // Membuat pesan saat pemuatan gagal.
  Widget _buildError() {
    // Susun pesan dan tombol dari atas ke bawah.
    return Column(
      // Tinggi kolom mengikuti isinya.
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pesan untuk pengguna.
        const Text('Data gagal dimuat'),
        // Tombol untuk mengulang pemuatan.
        TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
      ],
    );
  }
}
