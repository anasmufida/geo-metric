import 'package:flutter/material.dart';
import 'package:geo_metric/app/reduced_motion_scope.dart';
import 'package:geo_metric/core/theme/app_theme.dart';
import 'package:geo_metric/shared/widgets/cards/app_list_tile.dart';
import 'package:geo_metric/shared/widgets/inputs/app_check_row.dart';
import 'package:geo_metric/shared/widgets/navigation/app_tab_bar.dart';

import 'pages/buttons_page.dart';
import 'pages/cards_page.dart';
import 'pages/feedback_page.dart';
import 'pages/foundation_page.dart';
import 'pages/icons_page.dart';
import 'pages/inputs_page.dart';
import 'pages/map_widgets_page.dart';
import 'pages/navigation_page.dart';
import 'pages/sheets_page.dart';
import 'showcase_page.dart';

// Semua halaman showcase beserta judul dan isinya.
const showcasePages = <(String, String, Widget)>[
  ('Fondasi', 'Warna, huruf, jarak, sudut, bayangan', FoundationPage()),
  ('Ikon', 'Semua ikon Solar lokal', IconsPage()),
  ('Tombol', 'AppButton, AppIconButton, AppChip', ButtonsPage()),
  ('Kartu', 'AppCard, AppListTile', CardsPage()),
  ('Input', 'AppTextField, AppCheckRow', InputsPage()),
  ('Navigasi', 'AppTopBar, AppTabBar, FloatingNavBar', NavigationPage()),
  ('Sheet', 'AppBottomSheet, ConfirmSheet, OptionSheet', SheetsPage()),
  ('Status', 'StatusBanner, kosong, gagal, memuat', FeedbackPage()),
  ('Peta', 'MapLabel, MapFooter', MapWidgetsPage()),
];

// Aplikasi kecil untuk melihat dan mencoba semua komponen.
class ShowcaseApp extends StatefulWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const ShowcaseApp({super.key});

  // Hubungkan widget dengan tempat penyimpanan datanya.
  @override
  State<ShowcaseApp> createState() => _ShowcaseAppState();
}

// Menyimpan pengaturan percobaan.
class _ShowcaseAppState extends State<ShowcaseApp> {
  // Pilihan pembesaran huruf. Null berarti mengikuti HP.
  static const _scales = <double?>[null, 1.5, 2];

  // Urutan pilihan huruf yang aktif.
  int _scaleIndex = 0;

  // Penanda gerakan dikurangi dari showcase.
  bool _reduceMotion = false;

  // Menyusun aplikasi.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GeoMetric Showcase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Terapkan pengaturan percobaan ke semua halaman.
      builder: (context, page) => ReducedMotionScope(
        child: Builder(
          builder: (context) {
            final media = MediaQuery.of(context);
            final scale = _scales[_scaleIndex];
            return MediaQuery(
              data: media.copyWith(
                textScaler: scale == null ? null : TextScaler.linear(scale),
                // Pengaturan HP tetap berlaku.
                disableAnimations: media.disableAnimations || _reduceMotion,
              ),
              child: page!,
            );
          },
        ),
      ),
      home: Builder(
        builder: (context) => ShowcasePage(
          title: 'Showcase',
          children: [
            // Pengaturan percobaan.
            ShowcaseSection(
              title: 'Pengaturan',
              children: [
                AppTabBar(
                  tabs: const ['Sistem', '1,5x', '2x'],
                  selectedIndex: _scaleIndex,
                  onChanged: (index) => setState(() => _scaleIndex = index),
                ),
                AppCheckRow(
                  label: 'Kurangi gerakan',
                  value: _reduceMotion,
                  onChanged: (value) => setState(() => _reduceMotion = value),
                ),
              ],
            ),
            // Daftar halaman.
            ShowcaseSection(
              title: 'Komponen',
              children: [
                for (final (title, subtitle, page) in showcasePages)
                  AppListTile(
                    title: title,
                    subtitle: subtitle,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => page),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
