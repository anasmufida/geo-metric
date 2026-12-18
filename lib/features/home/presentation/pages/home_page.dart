import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/map/basemap.dart';
import '../../../../core/map/map_config.dart';
import '../../../../core/map/network_tiles.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_effects.dart';
import '../../../../shared/widgets/navigation/floating_nav_bar.dart';
import '../widgets/home_action_cards.dart';
import '../widgets/home_header.dart';
import '../widgets/home_map_preview.dart';
import '../widgets/home_unavailable_sheet.dart';

// Halaman pertama setelah splash.
class HomePage extends StatelessWidget {
  // Semua data peta bisa diganti saat tes.
  const HomePage({
    super.key,
    this.createTiles = NetworkTiles.create,
    this.basemaps = BasemapType.offered,
    this.esriApiKey = MapConfig.esriApiKey,
  });

  // Pembuat pengambil tile.
  final TileProviderFactory createTiles;

  // Peta dasar yang bisa dipilih.
  final List<BasemapType> basemaps;

  // Kunci Esri untuk citra Esri.
  final String esriApiKey;

  // Tinggi peta terkecil. Di bawah ini halaman digulir.
  static const _minMapHeight = 280.0;

  // Tinggi header.
  static const _headerHeight = 48.0;

  // Tab navigasi, berurutan dari kiri.
  static const _tabs = [
    FloatingNavItem(icon: AppIcons.home2Linear, label: 'Beranda'),
    FloatingNavItem(icon: AppIcons.mapLinear, label: 'Peta'),
    FloatingNavItem(icon: AppIcons.clipboardListLinear, label: 'Riwayat'),
  ];

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) {
    // Latar gradasi memenuhi seluruh layar.
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.screen),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        // Isi halaman boleh berada di belakang navigasi.
        extendBody: true,
        bottomNavigationBar: FloatingNavBar(
          items: _tabs,
          // Hanya Beranda yang sudah ada, jadi tab aktif tidak berpindah.
          selectedIndex: 0,
          onChanged: (index) =>
              showUnavailableSheet(context, _tabs[index].label),
        ),
        body: LayoutBuilder(builder: _content),
      ),
    );
  }

  // Menyusun isi halaman sesuai tinggi layar.
  Widget _content(BuildContext context, BoxConstraints constraints) {
    // Ruang yang dipakai status bar dan navigasi bawah.
    final safe = MediaQuery.paddingOf(context);
    // Jarak atas 24, atau di bawah status bar jika lebih besar.
    final top = max(safe.top + AppSpacing.s8, AppSpacing.s24);
    // Isi berhenti sebelum navigasi bawah.
    final bottom = safe.bottom + AppSpacing.s8;
    // Peta memakai sisa tinggi setelah header, kartu, dan dua jarak.
    final mapHeight =
        constraints.maxHeight -
        top -
        bottom -
        _headerHeight -
        HomeActionCards.height -
        AppSpacing.s16 * 2;
    // Halaman hanya bergulir saat isinya tidak muat.
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s16 + safe.left,
        top,
        AppSpacing.s16 + safe.right,
        bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          HomeHeader(onHelp: () => showUnavailableSheet(context, 'Bantuan')),
          // Tinggi peta harus pasti karena halaman bisa digulir.
          SizedBox(
            height: max(mapHeight, _minMapHeight),
            child: HomeMapPreview(
              createTiles: createTiles,
              basemaps: basemaps,
              esriApiKey: esriApiKey,
            ),
          ),
          HomeActionCards(
            onGeotag: () => showUnavailableSheet(context, 'Foto Geotag'),
            onParcel: () => showUnavailableSheet(context, 'Buat Bidang'),
          ),
        ],
      ),
    );
  }
}
