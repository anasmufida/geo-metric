import 'dart:math';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/map/basemap.dart';
import '../../../../core/map/map_config.dart';
import '../../../../core/map/map_view.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_effects.dart';
import '../widgets/home_action_cards.dart';
import '../widgets/home_header.dart';
import '../widgets/home_map_preview.dart';

// Halaman pertama setelah splash.
class HomePage extends StatefulWidget {
  // Semua data peta wajib dikirim oleh kerangka aplikasi.
  const HomePage({
    super.key,
    required this.basemap,
    required this.onChooseBasemap,
    required this.createTiles,
    required this.esriApiKey,
    required this.onGeotag,
    required this.onParcel,
    required this.onHelp,
    this.savedLayers = const [],
    this.savedPoints = const [],
  });

  // Peta dasar yang sedang dipakai.
  final BasemapType basemap;

  // Aksi tombol ganti peta dasar.
  final VoidCallback onChooseBasemap;

  // Pembuat pengambil tile.
  final TileProviderFactory createTiles;

  // Kunci Esri untuk citra Esri.
  final String esriApiKey;

  // Aksi Foto Geotag.
  final VoidCallback onGeotag;

  // Aksi Buat Bidang, dengan bagian peta yang sedang dilihat.
  final ValueChanged<MapView> onParcel;

  // Aksi tombol Bantuan.
  final VoidCallback onHelp;

  // Lapisan bidang dan titik foto tersimpan.
  final List<Widget> savedLayers;

  // Letak semua data tersimpan, untuk mengarahkan peta saat dibuka.
  final List<LatLng> savedPoints;

  // Membuat tempat menyimpan bagian peta yang dilihat.
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Bagian peta terakhir. Tidak mengubah tampilan, jadi tanpa setState.
  MapView _view = (
    center: MapConfig.initialCenter,
    zoom: MapConfig.initialZoom,
  );

  // Tinggi peta terkecil. Di bawah ini halaman digulir.
  static const _minMapHeight = 280.0;

  // Tinggi header.
  static const _headerHeight = 48.0;

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) {
    // Latar gradasi memenuhi seluruh layar.
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.screen),
      child: LayoutBuilder(builder: _content),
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
          HomeHeader(onHelp: widget.onHelp),
          // Tinggi peta harus pasti karena halaman bisa digulir.
          SizedBox(
            height: max(mapHeight, _minMapHeight),
            child: HomeMapPreview(
              basemap: widget.basemap,
              onChooseBasemap: widget.onChooseBasemap,
              createTiles: widget.createTiles,
              esriApiKey: widget.esriApiKey,
              onViewChanged: (view) => _view = view,
              savedLayers: widget.savedLayers,
              savedPoints: widget.savedPoints,
            ),
          ),
          HomeActionCards(
            onGeotag: widget.onGeotag,
            onParcel: () => widget.onParcel(_view),
          ),
        ],
      ),
    );
  }
}
