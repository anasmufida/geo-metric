import 'dart:async';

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
import '../../../../core/map/widgets/user_location_layer.dart';
import '../../../../core/platform/location/location_failure.dart';
import '../../../../core/platform/location/location_text.dart';
import '../../../../core/providers/current_location_provider.dart';
import '../../../../core/providers/current_location_state.dart';
import '../../../../core/providers/locate_on_map.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../../shared/widgets/map/map_footer.dart';
import '../../../../shared/widgets/sheets/settings_sheet.dart';

// Peta kecil di Beranda yang bisa digeser dan diperbesar.
class HomeMapPreview extends ConsumerStatefulWidget {
  // Semua data wajib dikirim oleh halaman.
  const HomeMapPreview({
    super.key,
    required this.basemap,
    required this.onChooseBasemap,
    required this.createTiles,
    required this.esriApiKey,
    required this.onViewChanged,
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

  // Memberi tahu halaman setiap peta digeser atau diperbesar.
  final ValueChanged<MapView> onViewChanged;

  // Lapisan bidang dan titik foto tersimpan.
  final List<Widget> savedLayers;

  // Letak semua data tersimpan.
  final List<LatLng> savedPoints;

  // Membuat tempat menyimpan pengendali peta.
  @override
  ConsumerState<HomeMapPreview> createState() => _HomeMapPreviewState();
}

class _HomeMapPreviewState extends ConsumerState<HomeMapPreview>
    with LocateOnMap {
  // Ruang di sekitar data tersimpan, supaya tidak tertutup tombol dan kredit.
  static const _savedPadding = EdgeInsets.fromLTRB(
    AppSpacing.s40,
    AppSpacing.s40,
    72,
    72,
  );

  // Perbesaran paling dekat, supaya sudut lahan kecil tetap terpisah.
  static const _savedZoom = 18.0;

  // Tanda peta sudah diarahkan ke data tersimpan.
  var _hasShownSaved = false;

  // Pendengar gerakan peta.
  late final StreamSubscription<void> _moves;

  // Mulai mendengarkan gerakan peta.
  @override
  void initState() {
    super.initState();
    _moves = mapController.mapEventStream.listen(
      (event) => widget.onViewChanged((
        center: event.camera.center,
        zoom: event.camera.zoom,
      )),
    );
    _showSavedOnce();
  }

  // Data tersimpan bisa selesai dibaca setelah peta tampil.
  @override
  void didUpdateWidget(HomeMapPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    _showSavedOnce();
  }

  // Mengarahkan peta ke data tersimpan, sekali saja sejak aplikasi dibuka.
  void _showSavedOnce() {
    if (_hasShownSaved || widget.savedPoints.isEmpty) return;
    _hasShownSaved = true;
    final points = widget.savedPoints;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Peta yang sudah digeser pengguna atau GPS dibiarkan di tempatnya.
      if (mapController.camera.center != MapConfig.initialCenter) return;
      fitPoints(
        mapController,
        points,
        padding: _savedPadding,
        maxZoom: _savedZoom,
      );
    });
  }

  // Berhenti mendengarkan sebelum pengendali dilepas.
  @override
  void dispose() {
    _moves.cancel();
    super.dispose();
  }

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

  // Menyusun bingkai, peta, dan kontrol di atasnya.
  @override
  Widget build(BuildContext context) {
    // Posisi yang sama juga dipakai halaman Peta.
    final location = ref.watch(currentLocationProvider);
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
        child: GeoMap(
          controller: mapController,
          basemap: widget.basemap,
          createTiles: widget.createTiles,
          esriApiKey: widget.esriApiKey,
          layers: [
            ...widget.savedLayers,
            if (location.last case final last?)
              UserLocationLayer(
                fix: last.fix,
                label: last.describe('Lokasi saya'),
                labelColor: last.isReliable ? AppColors.ink : AppColors.warning,
              ),
          ],
          overlay: (context, load, retry) => _overlay(location, load, retry),
        ),
      ),
    );
  }

  // Menyusun tombol, pesan, dan kredit di atas peta.
  Widget _overlay(
    CurrentLocationState location,
    MapLoad load,
    VoidCallback retry,
  ) {
    return Stack(
      children: [
        // Tombol lokasi dan peta dasar di kanan atas.
        Positioned(
          top: AppSpacing.s12,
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
            ],
          ),
        ),
        // Pesan keadaan dan kredit di bagian bawah.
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
          ),
        ),
      ],
    );
  }
}
