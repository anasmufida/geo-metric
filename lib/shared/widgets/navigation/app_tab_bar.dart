import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_effects.dart';

// Deretan tab sama lebar dengan pil putih yang bergeser ke tab aktif.
class AppTabBar extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const AppTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  }) : assert(selectedIndex >= 0 && selectedIndex < tabs.length);

  // Tulisan setiap tab, berurutan dari kiri.
  final List<String> tabs;

  // Urutan tab yang aktif, dimulai dari 0. Disimpan oleh halaman pemakai.
  final int selectedIndex;

  // Dipanggil dengan urutan tab baru, hanya saat tabnya berganti.
  final ValueChanged<int> onChanged;

  // Jarak pil ke tepi jalur, sama dengan jarak antar tab.
  static const _gap = AppSpacing.s4;

  // Menyusun tampilan deretan tab.
  @override
  Widget build(BuildContext context) {
    // Ambil gaya tulisan dari tema.
    final text = Theme.of(context).textTheme;
    // Lama gerakan, nol jika pengguna mengurangi gerakan.
    final duration = AppMotion.moveOf(context);
    // Baca lebar yang tersedia untuk menghitung lebar tab.
    return LayoutBuilder(
      builder: (context, constraints) {
        // Buang semua jarak, lalu bagi sisanya sama rata.
        final width =
            (constraints.maxWidth - _gap * (tabs.length + 1)) / tabs.length;
        // Jalur abu berbentuk kapsul.
        return DecoratedBox(
          decoration: const ShapeDecoration(
            color: AppColors.surfaceMuted,
            shape: StadiumBorder(),
          ),
          child: Stack(
            children: [
              // Pil putih bergeser ke tab aktif.
              AnimatedPositionedDirectional(
                duration: duration,
                curve: AppMotion.enter,
                // Lewati lebar dan jarak semua tab sebelumnya.
                start: _gap + selectedIndex * (width + _gap),
                top: _gap,
                bottom: _gap,
                width: width,
                child: const DecoratedBox(
                  decoration: ShapeDecoration(
                    color: AppColors.paper,
                    shape: StadiumBorder(),
                    shadows: AppShadows.activeTab,
                  ),
                ),
              ),
              // Tulisan tab berada di atas pil.
              Semantics(
                // Kelompokkan sebagai deretan tab untuk pembaca layar.
                role: SemanticsRole.tabBar,
                container: true,
                explicitChildNodes: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _gap),
                  child: Row(
                    spacing: _gap,
                    children: [
                      for (final (index, label) in tabs.indexed)
                        Expanded(
                          child: _tab(
                            label,
                            index: index,
                            duration: duration,
                            // Tab aktif lebih tebal dan gelap.
                            style: index == selectedIndex
                                ? text.titleSmall!
                                : text.bodyLarge!.copyWith(
                                    color: AppColors.muted,
                                  ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Menyusun satu tab.
  Widget _tab(
    String label, {
    required int index,
    required Duration duration,
    required TextStyle style,
  }) {
    // Beri tahu pembaca layar tab mana yang aktif.
    return Semantics(
      role: SemanticsRole.tab,
      // iOS belum mengenal peran tab, jadi sebut juga sebagai tombol.
      button: true,
      container: true,
      selected: index == selectedIndex,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          // Menekan tab yang sudah aktif tidak melakukan apa pun.
          onTap: () {
            if (index != selectedIndex) onChanged(index);
          },
          // Gerakan pil sudah menjadi tanda, jadi lapisan tekan dimatikan.
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            // Seluruh tinggi jalur bisa ditekan.
            constraints: const BoxConstraints(minHeight: AppSizes.field),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s8),
              child: Center(
                // Tinggi mengikuti tulisan saat huruf diperbesar.
                heightFactor: 1,
                child: AnimatedDefaultTextStyle(
                  duration: duration,
                  style: style,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
