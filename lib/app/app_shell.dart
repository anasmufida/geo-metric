import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../core/constants/app_icons.dart';
import '../core/map/basemap.dart';
import '../core/map/map_config.dart';
import '../core/map/map_view.dart';
import '../core/map/network_tiles.dart';
import '../core/providers/basemap_provider.dart';
import '../core/theme/app_effects.dart';
import '../features/geotag/domain/models/photo_point.dart';
import '../features/geotag/presentation/pages/photo_capture_page.dart';
import '../features/geotag/presentation/pages/photo_detail_page.dart';
import '../features/geotag/presentation/providers/photo_providers.dart';
import '../features/geotag/presentation/widgets/geotag_mode_sheet.dart';
import '../features/geotag/presentation/widgets/photo_pin_layer.dart';
import '../features/home/presentation/pages/guide_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/history/presentation/pages/history_page.dart';
import '../features/map/presentation/pages/map_page.dart';
import '../features/parcel/domain/models/parcel_method.dart';
import '../features/parcel/domain/models/vertex_source.dart';
import '../features/parcel/presentation/pages/parcel_detail_page.dart';
import '../features/parcel/presentation/pages/parcel_digitize_page.dart';
import '../features/parcel/presentation/pages/photo_polygon_page.dart';
import '../features/parcel/presentation/providers/parcel_providers.dart';
import '../features/parcel/presentation/widgets/parcel_method_sheet.dart';
import '../features/parcel/presentation/widgets/saved_parcel_layer.dart';
import '../features/report/presentation/pages/report_page.dart';
import '../features/report/presentation/widgets/export_sheet.dart';
import '../shared/widgets/navigation/floating_nav_bar.dart';
import '../shared/widgets/sheets/option_sheet.dart';

// Kerangka aplikasi: navigasi bawah dan halaman setiap tab.
class AppShell extends ConsumerStatefulWidget {
  // Data peta bisa diganti saat tes.
  const AppShell({
    super.key,
    this.createTiles = NetworkTiles.create,
    this.basemaps = BasemapType.offered,
    this.esriApiKey = MapConfig.esriApiKey,
  });

  // Pembuat pengambil tile untuk semua peta.
  final TileProviderFactory createTiles;

  // Peta dasar yang muncul di pilihan.
  final List<BasemapType> basemaps;

  // Kunci Esri untuk citra Esri.
  final String esriApiKey;

  // Membuat tempat menyimpan tab aktif.
  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  // Urutan tab di navigasi bawah.
  static const _tabs = [
    FloatingNavItem(icon: AppIcons.home2Linear, label: 'Beranda'),
    FloatingNavItem(icon: AppIcons.mapLinear, label: 'Peta'),
    FloatingNavItem(icon: AppIcons.clipboardListLinear, label: 'Riwayat'),
  ];

  // Nomor tab Beranda.
  static const _home = 0;

  // Nomor tab Peta.
  static const _map = 1;

  // Nomor tab Riwayat.
  static const _history = 2;

  // Perbesaran untuk membedakan sudut lahan di sekitar satu titik foto.
  static const _cornerZoom = 17.0;

  // Tab yang sedang tampil.
  var _index = _home;

  // Halaman baru dibuat saat tabnya pertama kali dibuka.
  final _opened = {_home};

  // Titik yang diminta tampil di Peta. Null jika belum pernah diminta.
  List<LatLng>? _focus;

  // Tanda panel Posisi saya sedang terbuka.
  var _isPositionOpen = false;

  // Tanda sebuah alur sedang berjalan, supaya tidak terbuka dua kali.
  var _isFlowOpen = false;

  // Kategori Riwayat yang sedang tampil.
  var _category = HistoryCategory.photos;

  // Tanda penanda titik foto tampil di Peta.
  var _arePhotosVisible = true;

  // Berpindah tab.
  void _selectTab(int index) {
    setState(() {
      _index = index;
      _opened.add(index);
    });
  }

  // Menutup lapisan paling atas saat tombol kembali HP ditekan.
  void _goBack() {
    setState(() {
      if (_index == _map && _isPositionOpen) {
        // Tutup panel dulu, halaman Peta tetap tampil.
        _isPositionOpen = false;
      } else {
        // Dari tab lain, kembali ke Beranda.
        _index = _home;
      }
    });
  }

  // Membuka tab Riwayat di kategori tertentu.
  void _openHistory(HistoryCategory category) {
    _category = category;
    _selectTab(_history);
  }

  // Memilih peta dasar untuk semua peta.
  Future<void> _chooseBasemap() async {
    final selected = await OptionSheet.show(
      context,
      title: 'Peta dasar',
      options: [
        for (final type in widget.basemaps)
          SheetOption(
            value: type,
            label: type.label,
            unavailableReason: type.unavailableReason(widget.esriApiKey),
          ),
      ],
      selected: ref.read(basemapProvider),
    );
    // Null berarti sheet ditutup tanpa menekan Terapkan.
    if (selected == null || !mounted) return;
    ref.read(basemapProvider.notifier).select(selected);
  }

  // Memilih cara membuat bidang, lalu membuka halamannya.
  Future<void> _createParcel(MapView view) async {
    if (_isFlowOpen) return;
    _isFlowOpen = true;
    final method = await ParcelMethodSheet.show(context);
    if (!mounted || method == null) {
      _isFlowOpen = false;
      return;
    }
    await switch (method) {
      ParcelMethod.manual => _runParcelPage(_openDigitizer(view)),
      ParcelMethod.photo => _chooseCorners(view),
    };
  }

  // Membuat bidang yang sudut pertamanya titik foto yang sedang dibuka.
  Future<void> _createFromPhoto(PhotoPoint photo) async {
    if (_isFlowOpen) return;
    _isFlowOpen = true;
    await _chooseCorners((
      center: pinOf(photo),
      zoom: _cornerZoom,
    ), firstPhotoId: photo.id);
  }

  // Membuat bidang di sekitar titik foto terbaru.
  Future<void> _createFromPhotos() async {
    final newest = ref.read(photoPointsProvider).value?.firstOrNull;
    if (_isFlowOpen || newest == null) return;
    _isFlowOpen = true;
    // Peta dibuka selebar kawasan, lalu mendekat ke titik di sekitarnya.
    await _chooseCorners((center: pinOf(newest), zoom: MapConfig.initialZoom));
  }

  // Membuka penjelasan aplikasi. Tombol mulainya membuka pilihan foto.
  Future<void> _openGuide() async {
    if (!_canOpenPage) return;
    var wantsPhotos = false;
    await _push<void>(
      (_) => GuidePage(
        onStart: () {
          wantsPhotos = true;
          _closePages();
        },
      ),
    );
    if (wantsPhotos && mounted) await _takePhotos();
  }

  // Membuka pemilihan titik foto, atau kamera jika titiknya belum cukup.
  Future<void> _chooseCorners(MapView view, {String? firstPhotoId}) async {
    var needsPhotos = false;
    await _runParcelPage(
      _push(
        (basemap) => PhotoPolygonPage(
          start: view,
          firstPhotoId: firstPhotoId,
          basemap: basemap,
          onChooseBasemap: _chooseBasemap,
          createTiles: widget.createTiles,
          esriApiKey: widget.esriApiKey,
          onGeotag: () {
            needsPhotos = true;
            _closePages();
          },
        ),
      ),
    );
    if (needsPhotos && mounted) await _takePhotos();
  }

  // Menunggu halaman pembuat bidang, lalu menampilkan bidang barunya.
  Future<void> _runParcelPage(Future<String?> page) async {
    final savedId = await page;
    _isFlowOpen = false;
    if (savedId == null || !mounted) return;
    // Halaman asal, misalnya Detail titik foto, ikut ditutup.
    _closePages();
    // Bidang yang tersimpan langsung ditampilkan dari database.
    _openDetail(savedId, isJustSaved: true);
  }

  // Menutup semua halaman di atas tab.
  void _closePages() {
    final shell = ModalRoute.of(context);
    Navigator.of(
      context,
      rootNavigator: true,
    ).popUntil((route) => route == shell || route.isFirst);
  }

  // Memilih letak yang dicatat, lalu membuka kamera.
  Future<void> _takePhotos() async {
    if (_isFlowOpen) return;
    _isFlowOpen = true;
    final method = await GeotagModeSheet.show(context);
    // Titik yang dipilih menjadi sudut pertama bidang, dari halaman hasil.
    PhotoPoint? corner;
    // Tanda pengguna ingin langsung menyusun bidang.
    var wantsParcel = false;
    if (mounted && method != null) {
      await _push<void>(
        (_) => PhotoCapturePage(
          method: method,
          onOpenPhotos: () =>
              _leavePage(_history, category: HistoryCategory.photos),
          onOpenPhoto: (id) => _showPhoto(
            id,
            onCreateParcel: (photo) {
              corner = photo;
              _closePages();
            },
          ),
          onCreateParcel: () {
            wantsParcel = true;
            _closePages();
          },
        ),
      );
    }
    _isFlowOpen = false;
    if (!mounted) return;
    if (corner case final photo?) {
      await _createFromPhoto(photo);
    } else if (wantsParcel) {
      await _createFromPhotos();
    }
  }

  // Membuka satu titik foto di atas semua tab.
  void _openPhoto(String id) {
    if (_canOpenPage) _showPhoto(id);
  }

  // Membuka satu titik foto di atas halaman yang sedang tampil.
  Future<void> _showPhoto(
    String id, {
    ValueChanged<PhotoPoint>? onCreateParcel,
  }) => _push<void>(
    (_) => PhotoDetailPage(
      photoId: id,
      onOpenMap: _showPhotoOnMap,
      onCreateParcel: onCreateParcel ?? _createFromPhoto,
    ),
  );

  // Menampilkan letak satu titik foto di tab Peta.
  void _showPhotoOnMap(PhotoPoint photo) {
    // Titik yang dicari harus terlihat walaupun sebelumnya disembunyikan.
    _arePhotosVisible = true;
    _leavePage(_map, focus: [pinOf(photo)]);
  }

  // Tekanan ganda tidak membuka dua halaman.
  bool get _canOpenPage =>
      mounted && (ModalRoute.of(context)?.isCurrent ?? true);

  // Membuka halaman Gambar Manual di atas semua tab.
  // Hasilnya identitas bidang baru, atau null jika tidak disimpan.
  Future<String?> _openDigitizer(MapView view) => _push(
    (basemap) => ParcelDigitizePage(
      start: view,
      basemap: basemap,
      onChooseBasemap: _chooseBasemap,
      createTiles: widget.createTiles,
      esriApiKey: widget.esriApiKey,
    ),
  );

  // Membuka satu bidang tersimpan di atas semua tab.
  void _openDetail(String id, {bool isJustSaved = false}) {
    if (!_canOpenPage) return;
    _push<void>(
      (basemap) => ParcelDetailPage(
        parcelId: id,
        isJustSaved: isJustSaved,
        basemap: basemap,
        createTiles: widget.createTiles,
        esriApiKey: widget.esriApiKey,
        onOpenMap: (parcel) => _leavePage(_map, focus: outlineOf(parcel)),
        onOpenHistory: () =>
            _leavePage(_history, category: HistoryCategory.parcels),
        onOpenPhoto: _showPhoto,
        onOpenReport: () => _push<void>((_) => ReportPage(parcelId: id)),
        onExport: () => ExportSheet.show(context, parcelId: id),
      ),
    );
  }

  // Menutup halaman penuh, lalu menampilkan tab yang dipilih.
  void _leavePage(int tab, {List<LatLng>? focus, HistoryCategory? category}) {
    _closePages();
    setState(() {
      _focus = focus ?? _focus;
      _category = category ?? _category;
      if (tab == _map) _isPositionOpen = false;
    });
    _selectTab(tab);
  }

  // Menampilkan halaman penuh dengan pergantian yang halus.
  Future<T?> _push<T>(Widget Function(BasemapType basemap) build) {
    final duration = AppMotion.dissolveOf(context);
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<T>(
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        // Halaman lama memudar ke halaman baru.
        transitionsBuilder: (_, animation, _, page) =>
            FadeTransition(opacity: animation, child: page),
        // Ikuti peta dasar yang dipilih selama halaman terbuka.
        pageBuilder: (_, _, _) =>
            Consumer(builder: (_, ref, _) => build(ref.watch(basemapProvider))),
      ),
    );
  }

  // Menyusun semua tab dan navigasi bawah.
  @override
  Widget build(BuildContext context) {
    final basemap = ref.watch(basemapProvider);
    return PopScope(
      // Aplikasi hanya tertutup dari Beranda.
      canPop: _index == _home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        // Isi halaman terlihat di belakang navigasi bawah.
        extendBody: true,
        bottomNavigationBar: FloatingNavBar(
          items: _tabs,
          selectedIndex: _index,
          onChanged: _selectTab,
        ),
        // Semua tab tetap hidup, hanya satu yang digambar.
        body: IndexedStack(
          index: _index,
          sizing: StackFit.expand,
          children: [
            _tab(_home, _homePage(basemap)),
            // Urutan anak harus tetap, jadi tab yang belum dibuka dikosongkan.
            _opened.contains(_map)
                ? _tab(_map, _mapPage(basemap))
                : const SizedBox.shrink(),
            if (_opened.contains(_history))
              _tab(
                _history,
                HistoryPage(
                  category: _category,
                  onCategoryChanged: (category) =>
                      setState(() => _category = category),
                  onOpenPhoto: _openPhoto,
                  onOpenParcel: _openDetail,
                  onGeotag: _takePhotos,
                  onOpenMap: () => _selectTab(_map),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Menyusun Beranda beserta bidang dan titik foto yang tersimpan.
  Widget _homePage(BasemapType basemap) => Consumer(
    builder: (_, ref, _) {
      final parcels = ref.watch(savedParcelsProvider).value ?? const [];
      final photos = ref.watch(photoPointsProvider).value ?? const [];
      // Foto yang sudah menjadi sudut cukup diwakili bidangnya, supaya nama
      // bidang tidak tertutup di peta yang kecil.
      final corners = {
        for (final parcel in parcels)
          for (final corner in parcel.corners)
            if (corner.source case PhotoSource(:final photoId?)) photoId,
      };
      final loose = [
        for (final photo in photos)
          if (!corners.contains(photo.id)) photo,
      ];
      return HomePage(
        basemap: basemap,
        onChooseBasemap: _chooseBasemap,
        createTiles: widget.createTiles,
        esriApiKey: widget.esriApiKey,
        onGeotag: _takePhotos,
        onParcel: _createParcel,
        onHelp: _openGuide,
        savedLayers: [
          if (parcels.isNotEmpty)
            SavedParcelLayer(parcels: parcels, onSelect: _openDetail),
          // Pilihan menyembunyikan titik di Peta juga berlaku di sini.
          if (loose.isNotEmpty && _arePhotosVisible)
            PhotoPinLayer(photos: loose, onSelect: _openPhoto),
        ],
        savedPoints: [
          for (final parcel in parcels) ...outlineOf(parcel),
          for (final photo in photos) pinOf(photo),
        ],
      );
    },
  );

  // Menyusun halaman Peta beserta bidang dan titik foto yang tersimpan.
  Widget _mapPage(BasemapType basemap) => Consumer(
    builder: (_, ref, _) {
      final saved = ref.watch(savedParcelsProvider);
      final parcels = saved.hasError ? null : saved.value;
      final savedPhotos = ref.watch(photoPointsProvider);
      final photos = savedPhotos.hasError ? null : savedPhotos.value;
      return MapPage(
        basemap: basemap,
        onChooseBasemap: _chooseBasemap,
        createTiles: widget.createTiles,
        esriApiKey: widget.esriApiKey,
        isPositionOpen: _isPositionOpen,
        onPositionOpenChanged: (isOpen) =>
            setState(() => _isPositionOpen = isOpen),
        onGeotag: _takePhotos,
        onParcel: _createParcel,
        savedLayer: parcels == null || parcels.isEmpty
            ? null
            : SavedParcelLayer(parcels: parcels, onSelect: _openDetail),
        // Kegagalan membaca tidak ditampilkan sebagai peta kosong.
        savedLabel: saved.hasError
            ? 'Bidang tersimpan belum bisa dibaca'
            : parcels == null || parcels.isEmpty
            ? null
            : '${parcels.length} bidang',
        onOpenSaved: () => _openHistory(HistoryCategory.parcels),
        photoLayer: photos == null || photos.isEmpty
            ? null
            : PhotoPinLayer(photos: photos, onSelect: _openPhoto),
        photoLabel: savedPhotos.hasError
            ? 'Titik foto belum bisa dibaca'
            : photos == null || photos.isEmpty
            ? null
            : '${photos.length} titik foto',
        onOpenPhotos: () => _openHistory(HistoryCategory.photos),
        arePhotosVisible: _arePhotosVisible,
        onPhotosVisibleChanged: (areVisible) =>
            setState(() => _arePhotosVisible = areVisible),
        focus: _focus,
      );
    },
  );

  // Memberi tahu isi tab apakah sedang tampil, supaya bisa berhenti bekerja.
  Widget _tab(int index, Widget page) =>
      TickerMode(enabled: index == _index, child: page);
}
