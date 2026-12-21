import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../theme/app_colors.dart';
import '../basemap.dart';
import '../map_config.dart';
import '../map_load.dart';
import '../network_tiles.dart';
import '../tile_failure.dart';

// Penyusun isi di atas peta, misalnya tombol dan pesan.
typedef MapOverlayBuilder =
    Widget Function(BuildContext context, MapLoad load, VoidCallback retry);

// Peta interaktif yang dipakai bersama oleh semua halaman.
class GeoMap extends StatefulWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const GeoMap({
    super.key,
    required this.controller,
    required this.basemap,
    required this.overlay,
    this.layers = const [],
    this.initialCenter = MapConfig.initialCenter,
    this.initialZoom = MapConfig.initialZoom,
    this.onTap,
    this.createTiles = NetworkTiles.create,
    this.esriApiKey = MapConfig.esriApiKey,
  });

  // Pengendali kamera. Dibuat dan dilepas oleh halaman pemakai.
  final MapController controller;

  // Peta dasar yang diminta halaman.
  final BasemapType basemap;

  // Isi di atas peta. Tidak ikut bergerak bersama peta.
  final MapOverlayBuilder overlay;

  // Lapisan tambahan yang ikut bergerak, misalnya penanda posisi.
  final List<Widget> layers;

  // Titik tengah saat peta pertama kali tampil.
  final LatLng initialCenter;

  // Perbesaran saat peta pertama kali tampil.
  final double initialZoom;

  // Aksi saat peta diketuk sekali. Geser, cubit, dan ketuk dua kali tidak ikut.
  final ValueChanged<LatLng>? onTap;

  // Pembuat pengambil tile.
  final TileProviderFactory createTiles;

  // Kunci Esri untuk citra Esri.
  final String esriApiKey;

  // Batas tunggu tile pertama sebelum peta dianggap gagal.
  static const loadTimeout = Duration(seconds: 15);

  // Jeda setelah kegagalan pertama, memberi waktu tile lain untuk tampil.
  static const errorGrace = Duration(seconds: 1);

  // Membuat tempat menyimpan keadaan peta.
  @override
  State<GeoMap> createState() => _GeoMapState();
}

class _GeoMapState extends State<GeoMap> {
  // Peta dasar yang sedang tampil.
  late BasemapType _basemap = widget.basemap;

  // Tahap pemuatan sekarang.
  var _status = MapLoadStatus.loading;

  // Nomor pemuatan. Naik setiap ganti peta atau coba lagi.
  var _attempt = 0;

  // Penyebab kegagalan pertama pada pemuatan ini. Null jika belum ada.
  TileFailure? _failure;

  // Pengambil tile untuk pemuatan ini. Ditutup oleh TileLayer.
  late TileProvider _tiles;

  // Penghitung waktu sebelum peta dianggap gagal.
  Timer? _giveUp;

  // Mulai memuat saat widget pertama kali dibuat.
  @override
  void initState() {
    super.initState();
    _startLoading();
  }

  // Dipanggil juga saat tab peta ditampilkan atau disembunyikan.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _followBasemap();
  }

  // Dipanggil saat halaman mengirim data baru.
  @override
  void didUpdateWidget(GeoMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    _followBasemap();
  }

  // Bersihkan penghitung waktu.
  @override
  void dispose() {
    _giveUp?.cancel();
    super.dispose();
  }

  // Mengganti peta dasar jika pilihan halaman berubah.
  void _followBasemap() {
    // Peta di tab tersembunyi menunggu, supaya tidak memakai jaringan.
    final visible = TickerMode.valuesOf(context).enabled;
    if (!visible || widget.basemap == _basemap) return;
    _afterFrame(_attempt, () {
      final next = widget.basemap;
      if (next == _basemap) return;
      // Titik tengah tetap, zoom diturunkan jika melewati batas peta baru.
      final camera = widget.controller.camera;
      widget.controller.move(camera.center, min(camera.zoom, next.maxZoom));
      setState(() {
        _basemap = next;
        _startLoading();
      });
    });
  }

  // Menyiapkan pemuatan baru dari awal.
  void _startLoading() {
    _attempt++;
    _failure = null;
    _status = MapLoadStatus.loading;
    _tiles = widget.createTiles();
    _giveUpAfter(GeoMap.loadTimeout);
  }

  // Memuat ulang setelah gagal.
  void _retry() => setState(_startLoading);

  // Tandai gagal jika sampai batas waktu belum ada tile yang tampil.
  void _giveUpAfter(Duration delay) {
    _giveUp?.cancel();
    _giveUp = Timer(
      delay,
      () => setState(() => _status = MapLoadStatus.failed),
    );
  }

  // Jalankan setelah frame selesai, karena kabar tile bisa datang saat build.
  void _afterFrame(int attempt, VoidCallback action) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        // Abaikan kabar dari peta yang sudah diganti.
        if (mounted && attempt == _attempt) action();
      })
      ..ensureVisualUpdate();
  }

  // Dipanggil saat satu tile berhasil dimuat.
  void _onTileLoaded(int attempt) {
    // Setelah ada tile tampil, kabar berikutnya tidak mengubah apa pun.
    if (_status case MapLoadStatus.ready || MapLoadStatus.partial) return;
    _afterFrame(attempt, () {
      _giveUp?.cancel();
      final next = _failure != null
          ? MapLoadStatus.partial
          : MapLoadStatus.ready;
      if (_status != next) setState(() => _status = next);
    });
  }

  // Dipanggil saat satu tile gagal dimuat.
  void _onTileError(int attempt, Object error) {
    _afterFrame(attempt, () {
      // Kegagalan berikutnya tidak mengulang hitungan waktu.
      if (_failure != null) return;
      _failure = TileFailure.from(error);
      switch (_status) {
        // Tunggu sebentar, mungkin tile lain berhasil.
        case MapLoadStatus.loading:
          _giveUpAfter(GeoMap.errorGrace);
        // Peta sudah tampil, jadi hanya sebagian yang gagal.
        case MapLoadStatus.ready:
          setState(() => _status = MapLoadStatus.partial);
        case MapLoadStatus.partial || MapLoadStatus.failed:
      }
    });
  }

  // Menyusun peta dan isi di atasnya.
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Peta ada di lapisan paling bawah.
        Semantics(
          container: true,
          label: 'Peta ${_basemap.label}',
          child: _map(),
        ),
        // Tombol dan pesan milik halaman.
        widget.overlay(context, MapLoad(_status, failure: _failure), _retry),
      ],
    );
  }

  // Menyusun peta dan lapisan tilenya.
  Widget _map() {
    // Simpan nomor pemuatan agar kabar tile lama bisa dikenali.
    final attempt = _attempt;
    return FlutterMap(
      mapController: widget.controller,
      options: MapOptions(
        // Titik awal hanya dibaca saat peta pertama kali tampil.
        initialCenter: widget.initialCenter,
        initialZoom: widget.initialZoom,
        minZoom: MapConfig.minZoom,
        // Batas perbesaran mengikuti penyedia peta.
        maxZoom: _basemap.maxZoom,
        // Kirim koordinat yang diketuk, bukan posisi jari di layar.
        onTap: switch (widget.onTap) {
          final onTap? => (_, point) => onTap(point),
          null => null,
        },
        // Warna sebelum tile tampil.
        backgroundColor: AppColors.surfaceMuted,
        // Matikan pola kotak bawaan di belakang tile.
        backgroundGridOptions: null,
        // Izinkan geser dan perbesar, tanpa memutar peta.
        interactionOptions: const InteractionOptions(
          flags:
              InteractiveFlag.drag |
              InteractiveFlag.flingAnimation |
              InteractiveFlag.pinchMove |
              InteractiveFlag.pinchZoom |
              InteractiveFlag.doubleTapZoom,
        ),
      ),
      children: [
        TileLayer(
          // Kunci baru membuang semua tile dari peta sebelumnya.
          key: ValueKey(attempt),
          urlTemplate: _basemap.tileUrl,
          // Isi {token} pada alamat, hanya untuk peta yang memerlukannya.
          additionalOptions: {
            if (_basemap.needsKey) 'token': widget.esriApiKey,
          },
          maxNativeZoom: _basemap.maxZoom.toInt(),
          tileProvider: _tiles,
          // Tile gagal yang sudah tidak terlihat boleh diminta lagi.
          evictErrorTileStrategy:
              EvictErrorTileStrategy.notVisibleRespectMargin,
          errorTileCallback: (_, error, _) => _onTileError(attempt, error),
          // Pantau tile yang berhasil tanpa mengubah tampilannya.
          tileBuilder: (_, child, tile) {
            if (tile.imageInfo != null) _onTileLoaded(attempt);
            return child;
          },
        ),
        // Lapisan milik halaman berada di atas tile.
        ...widget.layers,
      ],
    );
  }
}
