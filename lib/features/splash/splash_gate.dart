import 'package:flutter/material.dart';

import '../../app/startup.dart';
import 'splash_logo.dart';
import 'splash_view.dart';

// Pengatur splash: memuat data, menyusun halaman, lalu menutup splash.
class SplashGate extends StatefulWidget {
  // Data yang harus dikirim saat widget dipakai.
  const SplashGate({super.key, required this.steps, required this.builder});

  // Pekerjaan yang ditunggu splash.
  final List<StartupStep> steps;

  // Pembuat halaman pertama.
  final WidgetBuilder builder;

  // Hubungkan widget dengan tempat penyimpanan datanya.
  @override
  State<SplashGate> createState() => _SplashGateState();
}

// Menyimpan keadaan splash yang berubah-ubah.
class _SplashGateState extends State<SplashGate> {
  // Lama splash memudar.
  static const _fadeDuration = Duration(milliseconds: 300);

  // Kemajuan pemuatan, dari 0 sampai 1.
  double _progress = 0;

  // Penanda halaman pertama sudah boleh disusun.
  bool _showPage = false;

  // Penanda ada pekerjaan yang gagal.
  bool _failed = false;

  // Penanda splash sedang memudar.
  bool _fading = false;

  // Penanda splash sudah hilang.
  bool _splashGone = false;

  // Dipanggil sekali saat widget pertama kali dibuat.
  @override
  void initState() {
    // Jalankan persiapan bawaan Flutter dulu.
    super.initState();
    // Tahan splash native sampai logo siap digambar.
    WidgetsBinding.instance.deferFirstFrame();
    // Siapkan splash, lalu mulai memuat data.
    _open();
  }

  // Mengganti splash native dengan splash Flutter tanpa kedip.
  Future<void> _open() async {
    // Tunggu widget selesai disusun.
    await WidgetsBinding.instance.endOfFrame;
    // Baca berkas logo lebih dulu agar tidak muncul terlambat.
    if (mounted) await precacheImage(SplashLogo.image, context);
    // Logo siap, splash native boleh diganti.
    WidgetsBinding.instance.allowFirstFrame();
    // Tunggu sampai splash Flutter benar-benar tampil di layar.
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    // Mulai memuat data jika widget masih ada di layar.
    if (mounted) await _start();
  }

  // Menjalankan semua pekerjaan awal.
  Future<void> _start() async {
    // Jumlah langkah. Ditambah 1 untuk menyusun halaman pertama.
    final total = widget.steps.length + 1;
    // Coba jalankan, dan tangkap error jika ada.
    try {
      // Ambil pekerjaan satu per satu beserta nomor urutnya.
      for (final (index, step) in widget.steps.indexed) {
        // Tunggu pekerjaan ini selesai.
        await step();
        // Berhenti jika widget sudah dilepas dari layar.
        if (!mounted) return;
        // Majukan bar sesuai jumlah pekerjaan yang selesai.
        setState(() => _progress = (index + 1) / total);
      }
      // Bagian ini jalan jika ada pekerjaan yang gagal.
    } catch (error, stackTrace) {
      // Catat error ke log agar mudah dilacak.
      FlutterError.reportError(
        // Sertakan error dan lokasi terjadinya.
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      // Tampilkan pesan gagal di splash.
      if (mounted) setState(() => _failed = true);
      // Hentikan proses, jangan lanjut ke halaman pertama.
      return;
    }

    // Susun halaman pertama di belakang splash.
    setState(() => _showPage = true);

    // Tunggu halaman pertama selesai tergambar.
    await WidgetsBinding.instance.endOfFrame;
    // Berhenti jika widget sudah dilepas dari layar.
    if (!mounted) return;
    // Semua selesai, penuhkan bar.
    setState(() => _progress = 1);
  }

  // Mengulang pemuatan setelah gagal.
  void _retry() {
    // Perbarui tampilan ke keadaan awal.
    setState(() {
      // Hapus penanda gagal.
      _failed = false;
      // Kosongkan bar.
      _progress = 0;
    });
    // Mulai memuat lagi.
    _start();
  }

  // Dipanggil setiap gerakan bar selesai.
  void _onProgressShown() {
    // Mulai memudar hanya jika bar sudah penuh.
    if (_progress == 1) setState(() => _fading = true);
  }

  // Menyusun halaman pertama dan splash.
  @override
  Widget build(BuildContext context) {
    // Tumpuk splash di atas halaman pertama.
    return Stack(
      // Semua lapisan memenuhi layar.
      fit: StackFit.expand,
      children: [
        // Halaman pertama baru ada setelah pekerjaan selesai.
        if (_showPage)
          // Cegah pembaca layar membaca halaman yang masih tertutup.
          ExcludeSemantics(
            // Kunci agar Flutter tidak tertukar dengan lapisan splash.
            key: const ValueKey('page'),
            // Boleh dibaca setelah splash mulai memudar.
            excluding: !_fading,
            // Buat halaman pertama.
            child: widget.builder(context),
          ),
        // Lepas splash dari layar setelah hilang.
        if (!_splashGone)
          // Atur apakah splash menerima sentuhan.
          IgnorePointer(
            // Kunci agar Flutter tidak tertukar dengan lapisan halaman.
            key: const ValueKey('splash'),
            // Saat memudar, sentuhan diteruskan ke halaman di belakang.
            ignoring: _fading,
            // Ubah tingkat transparan secara halus.
            child: AnimatedOpacity(
              // 0 berarti hilang, 1 berarti terlihat penuh.
              opacity: _fading ? 0 : 1,
              // Lama perubahan.
              duration: _fadeDuration,
              // Cepat di awal, lalu melambat.
              curve: Curves.easeOut,
              // Tandai splash sudah hilang.
              onEnd: () => setState(() => _splashGone = true),
              // Tampilan splash.
              child: SplashView(
                // Kirim kemajuan ke bar.
                progress: _progress,
                // Terima kabar saat gerakan bar selesai.
                onProgressShown: _onProgressShown,
                // Kirim aksi coba lagi hanya jika gagal.
                onRetry: _failed ? _retry : null,
              ),
            ),
          ),
      ],
    );
  }
}
