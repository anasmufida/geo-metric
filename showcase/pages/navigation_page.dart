import 'package:flutter/material.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/buttons/app_icon_button.dart';
import 'package:geo_metric/shared/widgets/cards/app_list_tile.dart';
import 'package:geo_metric/shared/widgets/navigation/app_tab_bar.dart';
import 'package:geo_metric/shared/widgets/navigation/app_top_bar.dart';
import 'package:geo_metric/shared/widgets/navigation/floating_nav_bar.dart';
import 'package:geo_metric/shared/widgets/sheets/confirm_sheet.dart';

import '../showcase_page.dart';

// Header, tab, dan navigasi bawah.
class NavigationPage extends StatefulWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const NavigationPage({super.key});

  // Hubungkan widget dengan tempat penyimpanan datanya.
  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

// Menyimpan tab navigasi bawah.
class _NavigationPageState extends State<NavigationPage> {
  // Urutan tab yang aktif.
  int _tab = 0;

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Isi halaman terlihat memudar di belakang navigasi.
      extendBody: true,
      bottomNavigationBar: FloatingNavBar(
        items: const [
          FloatingNavItem(icon: AppIcons.home2Linear, label: 'Beranda'),
          FloatingNavItem(icon: AppIcons.mapLinear, label: 'Peta'),
          FloatingNavItem(icon: AppIcons.clipboardListLinear, label: 'Riwayat'),
        ],
        selectedIndex: _tab,
        onChanged: (index) => setState(() => _tab = index),
      ),
      // Tumpukan halaman sendiri, meniru tab di aplikasi.
      body: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) =>
              _NavigationContent(onBack: () => Navigator.pop(context)),
        ),
      ),
    );
  }
}

// Isi halaman di dalam tab.
class _NavigationContent extends StatefulWidget {
  // Aksi kembali wajib dikirim.
  const _NavigationContent({required this.onBack});

  // Menutup halaman navigasi.
  final VoidCallback onBack;

  // Hubungkan widget dengan tempat penyimpanan datanya.
  @override
  State<_NavigationContent> createState() => _NavigationContentState();
}

// Menyimpan tab yang aktif.
class _NavigationContentState extends State<_NavigationContent> {
  // Kelompok tab yang dicoba.
  static const _tabs = [
    ['Titik Foto', 'Bidang'],
    ['Satu', 'Dua', 'Tiga'],
    ['Tab yang panjang', 'Dua', 'Tiga', 'Empat'],
  ];

  // Urutan tab aktif di setiap kelompok.
  final _selected = [0, 0, 0];

  // Menyusun isi.
  @override
  Widget build(BuildContext context) {
    return ShowcasePage(
      title: 'Navigasi',
      onBack: widget.onBack,
      children: [
        ShowcaseSection(
          title: 'AppTopBar',
          children: [
            const AppTopBar(title: 'Judul saja'),
            AppTopBar(title: 'Dengan kembali', onBack: () {}),
            AppTopBar(
              title: 'Judul panjang yang turun ke baris kedua',
              onBack: () {},
              trailing: AppIconButton(
                icon: AppIcons.questionCircleLinear,
                semanticLabel: 'Panduan',
                onPressed: () {},
              ),
            ),
          ],
        ),
        ShowcaseSection(
          title: 'AppTabBar',
          children: [
            for (final (group, tabs) in _tabs.indexed)
              AppTabBar(
                tabs: tabs,
                selectedIndex: _selected[group],
                onChanged: (index) => setState(() => _selected[group] = index),
              ),
          ],
        ),
        ShowcaseSection(
          title: 'Sheet dari dalam tab',
          note: 'Navigasi bawah harus ikut tertutup.',
          children: [
            AppButton(
              label: 'Buka sheet',
              variant: AppButtonVariant.secondary,
              onPressed: () => ConfirmSheet.show(
                context: context,
                title: 'Lanjutkan contoh?',
                description: 'Navigasi bawah tidak bisa ditekan.',
                confirmLabel: 'Lanjutkan',
              ),
            ),
          ],
        ),
        ShowcaseSection(
          title: 'Isi di belakang FloatingNavBar',
          note: 'Baris terakhir tidak boleh tertutup.',
          children: [
            for (var i = 1; i <= 8; i++) AppListTile(title: 'Baris $i dari 8'),
          ],
        ),
      ],
    );
  }
}
