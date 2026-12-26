import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_effects.dart';
import '../icons/app_icon.dart';

// Isi satu tab navigasi.
class FloatingNavItem {
  // Kedua data wajib dikirim.
  const FloatingNavItem({required this.icon, required this.label});

  // Lokasi berkas ikon, diambil dari AppIcons.
  final String icon;

  // Nama tab untuk pembaca layar, tidak terlihat di layar.
  final String label;
}

// Navigasi bawah berbentuk kapsul yang mengambang di tengah.
class FloatingNavBar extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
  }) : assert(selectedIndex >= 0 && selectedIndex < items.length);

  // Daftar tab, berurutan dari kiri.
  final List<FloatingNavItem> items;

  // Urutan tab yang aktif, dimulai dari 0. Disimpan oleh halaman pemakai.
  final int selectedIndex;

  // Dipanggil dengan urutan tab baru, hanya saat tabnya berganti.
  final ValueChanged<int> onChanged;

  // Jarak antar tab, sama dengan jarak tab ke tepi kapsul.
  static const _gap = 2.0;

  // Menyusun tampilan navigasi.
  @override
  Widget build(BuildContext context) {
    // Lama gerakan, nol jika pengguna mengurangi gerakan.
    final duration = AppMotion.moveOf(context);
    // Tumpuk kapsul di atas latar yang memudar.
    return Stack(
      children: [
        // Latar tidak menghalangi sentuhan ke isi halaman di belakangnya.
        const Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: AppGradients.navFade),
            ),
          ),
        ),
        // Jarak bawah 20, atau lebih jika HP butuh ruang lebih besar.
        SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: AppSpacing.s20),
          child: Padding(
            // Ruang untuk latar memudar di atas kapsul.
            padding: const EdgeInsets.only(top: AppSpacing.s20),
            child: Center(
              // Tinggi mengikuti kapsul, bukan seluruh layar.
              heightFactor: 1,
              child: _capsule(duration),
            ),
          ),
        ),
      ],
    );
  }

  // Menyusun kapsul beserta semua tab.
  Widget _capsule(Duration duration) {
    // Kapsul abu.
    return DecoratedBox(
      decoration: const ShapeDecoration(
        color: AppColors.surfaceMuted,
        shape: StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_gap),
        child: Stack(
          children: [
            // Lingkaran hitam bergeser ke tab aktif.
            AnimatedPositionedDirectional(
              duration: duration,
              curve: AppMotion.enter,
              // Lewati lebar dan jarak semua tab sebelumnya.
              start: selectedIndex * (AppSizes.navTab + _gap),
              child: const SizedBox.square(
                dimension: AppSizes.navTab,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: AppColors.navActive,
                    shape: CircleBorder(),
                  ),
                ),
              ),
            ),
            // Ikon tab berada di atas lingkaran.
            Semantics(
              // Kelompokkan sebagai deretan tab untuk pembaca layar.
              role: SemanticsRole.tabBar,
              container: true,
              explicitChildNodes: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: _gap,
                children: [
                  for (final (index, item) in items.indexed)
                    _tab(item, index: index, duration: duration),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Menyusun satu tab.
  Widget _tab(
    FloatingNavItem item, {
    required int index,
    required Duration duration,
  }) {
    // Periksa apakah tab ini yang aktif.
    final selected = index == selectedIndex;
    // Beri tahu pembaca layar nama dan status tab.
    return Semantics(
      role: SemanticsRole.tab,
      // iOS belum mengenal peran tab, jadi sebut juga sebagai tombol.
      button: true,
      container: true,
      selected: selected,
      label: item.label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          // Menekan tab yang sudah aktif tidak melakukan apa pun.
          onTap: () {
            if (!selected) onChanged(index);
          },
          // Gerakan lingkaran sudah menjadi tanda, jadi lapisan tekan dimatikan.
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          customBorder: const CircleBorder(),
          child: SizedBox.square(
            dimension: AppSizes.navTab,
            child: Center(
              // Ubah warna ikon sedikit demi sedikit.
              child: TweenAnimationBuilder(
                duration: duration,
                curve: AppMotion.enter,
                tween: ColorTween(
                  end: selected ? AppColors.paper : AppColors.ink,
                ),
                builder: (context, color, _) =>
                    AppIcon(icon: item.icon, color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
