import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/map/basemap.dart';
import '../../../../core/map/map_config.dart';
import '../../../../core/map/network_tiles.dart';
import '../../../../core/map/tile_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../../shared/widgets/sheets/app_bottom_sheet.dart';
import 'home_basemap_sheet.dart';

// Keadaan pemuatan peta.
enum MapLoadStatus {
  // Belum ada tile yang tampil.
  loading,
  // Tile tampil tanpa kegagalan.
  ready,
  // Sebagian tile tampil, sebagian gagal.
  partial,
  // Tidak ada satu pun tile yang tampil.
  failed,
}

// Peta kecil di Beranda yang bisa digeser dan diperbesar.
class HomeMapPreview extends StatefulWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const HomeMapPreview({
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

  // Batas tunggu tile pertama sebelum peta dianggap gagal.
  static const loadTimeout = Duration(seconds: 15);

  // Jeda setelah kegagalan pertama, memberi waktu tile lain untuk tampil.
  static const errorGrace = Duration(seconds: 1);

  // Membuat tempat menyimpan keadaan peta.
  @override
  State<HomeMapPreview> createState() => _HomeMapPreviewState();
}

class _HomeMapPreviewState extends State<HomeMapPreview> {
  // Pengendali kamera peta. Dibuat sekali selama widget hidup.
  final _controller = MapController();

  // Peta dasar yang sedang tampil.
  var _basemap = BasemapType.openStreetMap;

  // Keadaan pemuatan sekarang.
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

  // Bersihkan penghitung waktu dan pengendali.
  @override
  void dispose() {
    _giveUp?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // Menyiapkan pemuatan baru dari awal.
  void _startLoading() {
    _attempt++;
    _failure = null;
    _status = MapLoadStatus.loading;
    _tiles = widget.createTiles();
    _giveUpAfter(HomeMapPreview.loadTimeout);
  }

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
          _giveUpAfter(HomeMapPreview.errorGrace);
        // Peta sudah tampil, jadi hanya sebagian yang gagal.
        case MapLoadStatus.ready:
          setState(() => _status = MapLoadStatus.partial);
        case MapLoadStatus.partial || MapLoadStatus.failed:
      }
    });
  }

  // Membuka pilihan peta dasar lalu menerapkan hasilnya.
  Future<void> _chooseBasemap() async {
    final chosen = await HomeBasemapSheet.show(
      context,
      options: widget.basemaps,
      selected: _basemap,
      esriApiKey: widget.esriApiKey,
    );
    // Lewati jika halaman ditutup, dibatalkan, atau pilihannya sama.
    if (!mounted || chosen == null || chosen == _basemap) return;
    // Titik tengah tetap, perbesaran diturunkan jika melewati batas peta baru.
    final camera = _controller.camera;
    _controller.move(camera.center, min(camera.zoom, chosen.maxZoom));
    setState(() {
      _basemap = chosen;
      _startLoading();
    });
  }

  // Menjelaskan sumber data peta.
  void _showCredit() {
    AppBottomSheet.show<void>(
      context: context,
      builder: (context) => AppBottomSheet(
        title: 'Sumber peta',
        description: _basemap.credit,
        primaryAction: AppButton(
          label: 'Tutup',
          onPressed: () => AppBottomSheet.close(context),
        ),
        // Alamat bisa disalin karena aplikasi belum bisa membuka browser.
        child: SelectableText(
          _basemap.creditUrl,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }

  // Menyusun peta beserta kontrol di atasnya.
  @override
  Widget build(BuildContext context) {
    // Kelengkungan bingkai peta.
    final radius = BorderRadius.circular(AppRadius.map);
    // Garis tipis digambar di atas peta.
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.muted.withValues(alpha: 0.2)),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Peta ada di lapisan paling bawah.
            Semantics(
              container: true,
              label: 'Peta ${_basemap.label}',
              child: _map(),
            ),
            // Tombol ganti peta dasar di kanan atas.
            Positioned(
              top: AppSpacing.s12,
              right: AppSpacing.s12,
              child: AppIconButton(
                icon: AppIcons.layersLinear,
                semanticLabel: 'Ganti peta dasar',
                size: AppIconButtonSize.small,
                onPressed: _chooseBasemap,
              ),
            ),
            // Pesan keadaan dan kredit di bagian bawah.
            Positioned(
              left: AppSpacing.s16,
              right: AppSpacing.s16,
              bottom: AppSpacing.s8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ?_statusBanner(),
                  _Attribution(text: _basemap.attribution, onTap: _showCredit),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Menyusun peta dan lapisan tilenya.
  Widget _map() {
    // Simpan nomor pemuatan agar kabar tile lama bisa dikenali.
    final attempt = _attempt;
    return FlutterMap(
      mapController: _controller,
      options: MapOptions(
        // Titik awal hanya dibaca saat peta pertama kali tampil.
        initialCenter: MapConfig.initialCenter,
        initialZoom: MapConfig.initialZoom,
        minZoom: MapConfig.minZoom,
        // Batas perbesaran mengikuti penyedia peta.
        maxZoom: _basemap.maxZoom,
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
      ],
    );
  }

  // Memilih pesan yang sesuai dengan keadaan peta.
  Widget? _statusBanner() => switch (_status) {
    MapLoadStatus.loading => const StatusBanner(
      tone: StatusTone.info,
      message: 'Memuat peta',
    ),
    MapLoadStatus.partial => StatusBanner(
      tone: StatusTone.warning,
      message: 'Sebagian peta gagal dimuat. $_failureMessage',
      onTap: () => setState(_startLoading),
    ),
    MapLoadStatus.failed => StatusBanner(
      tone: StatusTone.error,
      message: 'Peta gagal dimuat. $_failureMessage',
      onTap: () => setState(_startLoading),
    ),
    MapLoadStatus.ready => null,
  };

  // Saran sesuai penyebab, supaya tidak semua disebut masalah internet.
  String get _failureMessage => switch (_failure) {
    TileFailure.network => 'Periksa internet, lalu coba lagi',
    TileFailure.unauthorized => 'Kunci Esri salah atau kedaluwarsa',
    TileFailure.forbidden => 'Penyedia peta menolak akses',
    TileFailure.rateLimited => 'Permintaan terlalu banyak, coba lagi nanti',
    TileFailure.server => 'Server peta bermasalah, coba lagi nanti',
    TileFailure.unknown => 'Coba lagi',
    // Tanpa galat berarti server belum menjawab sampai batas waktu.
    TileFailure.timeout || null => 'Server terlalu lama menjawab, coba lagi',
  };
}

// Kredit sumber peta yang selalu terlihat.
class _Attribution extends StatelessWidget {
  // Teks dan aksi wajib dikirim.
  const _Attribution({required this.text, required this.onTap});

  // Kredit dari penyedia peta.
  final String text;

  // Aksi saat ditekan.
  final VoidCallback onTap;

  // Menyusun tampilan kredit.
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        // Area kosong di sekitar kapsul ikut bisa ditekan.
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          // Lebarkan area sentuh menjadi 48.
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(AppRadius.cardSmall),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s8,
              ),
              child: Text(
                text,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
