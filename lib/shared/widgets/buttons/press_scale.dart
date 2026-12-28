import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../../../core/theme/app_effects.dart';

// Mengecilkan widget saat ditekan, lalu memantulkannya kembali saat dilepas.
class PressScale extends StatefulWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const PressScale({super.key, this.scale = 0.96, required this.builder});

  // Ukuran saat ditekan. Nilai 0,96 berarti 96% dari ukuran asli.
  final double scale;

  // Pembuat isi. Pencatat status harus dipasang ke tombol di dalamnya.
  final Widget Function(WidgetStatesController states) builder;

  // Menyiapkan tempat menyimpan animasi.
  @override
  State<PressScale> createState() => _PressScaleState();
}

// Menyimpan animasi selama widget tampil.
class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  // Posisi animasi: 0 ukuran asli, 1 ukuran terkecil. Boleh lewat batas.
  late final _controller = AnimationController.unbounded(vsync: this);

  // Pencatat status tombol, misalnya sedang ditekan.
  final _states = WidgetStatesController();

  // Status tekan terakhir.
  bool _pressed = false;

  // Berjalan sekali saat widget dibuat.
  @override
  void initState() {
    super.initState();
    // Jalankan pemeriksaan setiap status tombol berubah.
    _states.addListener(_onStatesChanged);
  }

  // Memilih gerakan sesuai status tombol.
  void _onStatesChanged() {
    // Baca apakah tombol sedang ditekan.
    final pressed = _states.value.contains(WidgetState.pressed);
    // Abaikan perubahan status lain, misalnya fokus.
    if (pressed == _pressed) return;
    // Simpan status baru.
    _pressed = pressed;
    // Mengecil saat ditekan.
    if (pressed) {
      _shrink();
      // Kembali saat dilepas, kecuali gerakan mengecil belum selesai.
    } else if (!_controller.isAnimating) {
      _release();
    }
  }

  // Mengecilkan widget.
  Future<void> _shrink() async {
    // Jangan bergerak jika pengguna meminta gerakan dikurangi.
    if (AppMotion.isReduced(context)) return;
    // Tunggu sampai mencapai ukuran terkecil.
    await _controller.animateTo(
      1,
      duration: AppMotion.press,
      curve: Curves.easeOut,
    );
    // Ketukan cepat sudah dilepas lebih dulu, jadi langsung pantulkan.
    if (!_pressed) _release();
  }

  // Mengembalikan ukuran dengan pantulan.
  void _release() {
    // Tidak perlu bergerak jika ukurannya sudah asli.
    if (_controller.value == 0) return;
    // Tarik dari posisi sekarang ke ukuran asli dengan pegas.
    _controller.animateWith(
      SpringSimulation(
        AppMotion.release,
        _controller.value,
        0,
        0,
        // Berhenti tepat di ukuran asli.
        snapToEnd: true,
      ),
    );
  }

  // Berjalan saat widget dibuang.
  @override
  void dispose() {
    // Hentikan animasi.
    _controller.dispose();
    // Lepas pencatat status.
    _states.dispose();
    super.dispose();
  }

  // Menyusun tampilan.
  @override
  Widget build(BuildContext context) {
    // Ubah ukuran gambar saja, tata letak di sekitarnya tidak ikut bergeser.
    return ScaleTransition(
      // Ubah posisi 0 sampai 1 menjadi ukuran 1 sampai ukuran terkecil.
      scale: Tween<double>(begin: 1, end: widget.scale).animate(_controller),
      // Pasang pencatat status ke tombol di dalamnya.
      child: widget.builder(_states),
    );
  }
}
