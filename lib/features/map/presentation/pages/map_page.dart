import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/map/basemap.dart';
import '../../../../core/map/fit_points.dart';
import '../../../../core/map/map_config.dart';
import '../../../../core/map/map_load.dart';
import '../../../../core/map/map_view.dart';
import '../../../../core/map/widgets/geo_map.dart';
import '../../../../core/map/widgets/map_scale_builder.dart';
import '../../../../core/map/widgets/user_location_layer.dart';
import '../../../../core/platform/location/location_failure.dart';
import '../../../../core/platform/location/location_text.dart';
import '../../../../core/providers/current_location_provider.dart';
import '../../../../core/providers/current_location_state.dart';
import '../../../../core/providers/locate_on_map.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_effects.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../../shared/widgets/map/map_footer.dart';
import '../../../../shared/widgets/map/map_label.dart';
import '../../../../shared/widgets/map/map_scale_label.dart';
import '../../../../shared/widgets/sheets/settings_sheet.dart';
import '../widgets/position_panel.dart';
import '../widgets/survey_panel.dart';

// Halaman peta dengan posisi pengguna.
class MapPage extends ConsumerStatefulWidget {
  // Semua data wajib dikirim oleh kerangka aplikasi.
  const MapPage({
    super.key,
    required this.basemap,
    required this.onChooseBasemap,
    required this.createTiles,
    required this.esriApiKey,
    required this.isPositionOpen,
    required this.onPositionOpenChanged,
    required this.onGeotag,
    required this.onParcel,
    this.savedLayer,
    this.savedLabel,
    this.onOpenSaved,
    this.photoLayer,
    this.photoLabel,
    this.onOpenPhotos,
    this.arePhotosVisible = true,
    this.onPhotosVisibleChanged,
    this.focus,
  });

  // Peta dasar yang sedang dipakai.
  final BasemapType basemap;

  // Aksi tombol ganti peta dasar.
  final VoidCallback onChooseBasemap;

  // Pembuat pengambil tile.
  final TileProviderFactory createTiles;

  // Kunci Esri untuk citra Esri.
  final String esriApiKey;

  // Tanda panel Posisi saya sedang terbuka.
  final bool isPositionOpen;

  // Meminta kerangka membuka atau menutup panel Posisi saya.
  final ValueChanged<bool> onPositionOpenChanged;

  // Aksi Foto Geotag.
  final VoidCallback onGeotag;

  // Aksi Buat Bidang, dengan bagian peta yang sedang dilihat.
  final ValueChanged<MapView> onParcel;

  // Lapisan bidang tersimpan. Null jika belum ada.
  final Widget? savedLayer;

  // Jumlah bidang tersimpan untuk panel.
  final String? savedLabel;

  // Aksi saat jumlah bidang ditekan.
  final VoidCallback? onOpenSaved;

  // Lapisan penanda titik foto. Null jika belum ada.
  final Widget? photoLayer;

  // Jumlah titik foto untuk panel.
  final String? photoLabel;

  // Aksi saat jumlah titik foto ditekan.
  final VoidCallback? onOpenPhotos;

  // Tanda penanda titik foto sedang ditampilkan.
  final bool arePhotosVisible;

  // Meminta kerangka menampilkan atau menyembunyikan titik foto.
  final ValueChanged<bool>? onPhotosVisibleChanged;

  // Titik yang harus terlihat. Peta bergeser setiap daftarnya diganti.
  final List<LatLng>? focus;

  // Membuat tempat menyimpan pengendali peta.
  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> with LocateOnMap {
  // Panel paling tinggi memakai bagian layar ini.
  static const _maxPanelShare = 0.6;

  // Ruang peta yang dipakai tombol dan kredit.
  static const _controlSpace = 72.0;

  // Mulai di posisi yang sudah diketahui Beranda, jika ada.
  late final LatLng _start;

  // Baca posisi awal sekali saja, supaya peta tidak bergeser sendiri.
  @override
  void initState() {
    super.initState();
    final fix = ref.read(currentLocationProvider).last?.fix;
    _start = fix == null
        ? MapConfig.initialCenter
        : LatLng(fix.latitude, fix.longitude);
    _showFocus();
  }

  // Ikuti titik tujuan baru dari kerangka aplikasi.
  @override
  void didUpdateWidget(MapPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.focus, oldWidget.focus)) _showFocus();
  }

  // Menampilkan semua titik tujuan setelah peta punya ukuran.
  void _showFocus() {
    final focus = widget.focus;
    if (focus == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      fitPoints(
        mapController,
        focus,
        // Sisi kanan dan bawah lebih lebar untuk tombol dan kredit.
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s40,
          _controlSpace,
          _controlSpace,
          _controlSpace,
        ),
        maxZoom: widget.basemap.maxZoom,
      );
    });
  }

  // Buka panel setelah posisi baru ditampilkan.
  @override
  void onLocated() => widget.onPositionOpenChanged(true);

  // Tampilkan penjelasan sebelum keluar ke pengaturan.
  @override
  Future<bool> askSettings(LocationFailure failure) {
    final text = settingsText(failure);
    return showSettingsSheet(
      context,
      title: text.title,
      description: text.description,
      action: text.action,
    );
  }

  // Menyusun peta di atas dan panel di bawah.
  @override
  Widget build(BuildContext context) {
    final location = ref.watch(currentLocationProvider);
    return ColoredBox(
      color: AppColors.paper,
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          spacing: AppSpacing.s8,
          children: [
            // Peta memakai sisa tinggi layar.
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.mapPage),
                child: GeoMap(
                  controller: mapController,
                  basemap: widget.basemap,
                  createTiles: widget.createTiles,
                  esriApiKey: widget.esriApiKey,
                  initialCenter: _start,
                  layers: [
                    // Bidang di bawah, supaya titik biru tetap terlihat.
                    ?widget.savedLayer,
                    if (widget.arePhotosVisible) ?widget.photoLayer,
                    if (location.last case final last?)
                      UserLocationLayer(fix: last.fix),
                  ],
                  overlay: (context, load, retry) =>
                      _overlay(context, location, load, retry),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight * _maxPanelShare,
              ),
              child: _panel(context, location.last),
            ),
          ],
        ),
      ),
    );
  }

  // Menyusun label, tombol, dan pesan di atas peta.
  Widget _overlay(
    BuildContext context,
    CurrentLocationState location,
    MapLoad load,
    VoidCallback retry,
  ) {
    // Kontrol dimulai di bawah status bar.
    final top = max(
      MediaQuery.paddingOf(context).top + AppSpacing.s8,
      AppSpacing.s16,
    );
    return Stack(
      children: [
        // Akurasi posisi terakhir di kiri atas.
        if (location.last case final last?)
          Positioned(
            top: top - AppSpacing.s4,
            left: AppSpacing.s16,
            child: _accuracyLabel(last),
          ),
        // Tombol lokasi dan peta dasar di kanan atas.
        Positioned(
          top: top,
          right: AppSpacing.s12,
          child: Column(
            children: [
              AppIconButton(
                icon: AppIcons.gpsLinear,
                semanticLabel: 'Tampilkan posisi saya',
                size: AppIconButtonSize.small,
                // Tombol berhenti menerima tekanan selama mencari.
                onPressed: location is LocationLoading ? null : locate,
              ),
              AppIconButton(
                icon: AppIcons.layersLinear,
                semanticLabel: 'Ganti peta dasar',
                size: AppIconButtonSize.small,
                onPressed: widget.onChooseBasemap,
              ),
              // Menyembunyikan penanda tidak menghapus fotonya.
              if (widget.photoLayer != null)
                AppIconButton(
                  icon: widget.arePhotosVisible
                      ? AppIcons.eyeLinear
                      : AppIcons.eyeClosedLinear,
                  semanticLabel: widget.arePhotosVisible
                      ? 'Sembunyikan titik foto'
                      : 'Tampilkan titik foto',
                  size: AppIconButtonSize.small,
                  onPressed: () => widget.onPhotosVisibleChanged?.call(
                    !widget.arePhotosVisible,
                  ),
                ),
            ],
          ),
        ),
        // Pesan, kredit, dan skala di bagian bawah.
        Positioned(
          left: AppSpacing.s16,
          right: AppSpacing.s16,
          bottom: AppSpacing.s8,
          child: MapFooter(
            message: load.message,
            isMapEmpty: load.status == MapLoadStatus.failed,
            onRetry: load.canRetry ? retry : null,
            attribution: widget.basemap.attribution,
            credit: widget.basemap.credit,
            creditUrl: widget.basemap.creditUrl,
            notice: location.message == null
                ? null
                : StatusBanner(
                    tone: location is LocationLoading
                        ? StatusTone.info
                        : StatusTone.warning,
                    message: location.message!,
                    onTap: noticeAction(location),
                  ),
            trailing: MapScaleBuilder(
              controller: mapController,
              builder: (scale) =>
                  MapScaleLabel(width: scale.width, label: scale.label),
            ),
          ),
        ),
      ],
    );
  }

  // Menyusun label akurasi. Menekannya menampilkan posisi tanpa mencari lagi.
  Widget _accuracyLabel(LocatedFix last) {
    return MapLabel(
      color: last.isReliable ? AppColors.success : AppColors.warning,
      onTap: () {
        showOnMap(last);
        widget.onPositionOpenChanged(true);
      },
      child: Text(
        last.isReliable
            ? 'GPS ${accuracyText(last.fix.accuracy)}'
            : last.describe('GPS'),
      ),
    );
  }

  // Menyusun panel sesuai keadaan, dengan pergantian yang halus.
  Widget _panel(BuildContext context, LocatedFix? last) {
    final duration = AppMotion.dissolveOf(context);
    final panel = last != null && widget.isPositionOpen
        ? PositionPanel(
            located: last,
            onClose: () => widget.onPositionOpenChanged(false),
            onGeotag: widget.onGeotag,
          )
        : SurveyPanel(
            onGeotag: widget.onGeotag,
            onParcel: () => widget.onParcel((
              center: mapController.camera.center,
              zoom: mapController.camera.zoom,
            )),
            savedLabel: widget.savedLabel,
            onOpenSaved: widget.onOpenSaved,
            photoLabel: widget.photoLabel,
            onOpenPhotos: widget.onOpenPhotos,
            arePhotosVisible: widget.arePhotosVisible,
          );
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOut,
      child: panel,
    );
  }
}
