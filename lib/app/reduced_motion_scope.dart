import 'package:flutter/widgets.dart';

// Meneruskan pengaturan Reduce Motion iOS ke semua halaman.
class ReducedMotionScope extends StatefulWidget {
  // Isi aplikasi wajib dikirim.
  const ReducedMotionScope({super.key, required this.child});

  // Semua halaman aplikasi.
  final Widget child;

  // Hubungkan widget dengan tempat penyimpanan datanya.
  @override
  State<ReducedMotionScope> createState() => _ReducedMotionScopeState();
}

// Mendengarkan perubahan pengaturan selama aplikasi terbuka.
class _ReducedMotionScopeState extends State<ReducedMotionScope>
    with WidgetsBindingObserver {
  // Mulai mendengarkan.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  // Dipanggil saat pengaturan aksesibilitas HP berubah.
  @override
  void didChangeAccessibilityFeatures() {
    // Baca ulang pengaturannya.
    setState(() {});
  }

  // Berhenti mendengarkan.
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Meneruskan pengaturan ke bawah.
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Flutter sudah meneruskan pengaturan Android, tetapi belum untuk iOS.
    final reduceMotion = View.of(
      context,
    ).platformDispatcher.accessibilityFeatures.reduceMotion;
    return MediaQuery(
      data: media.copyWith(
        disableAnimations: media.disableAnimations || reduceMotion,
      ),
      child: widget.child,
    );
  }
}
