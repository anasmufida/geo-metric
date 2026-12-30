import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/map/basemap.dart';
import '../../../../core/map/fit_points.dart';
import '../../../../core/map/map_config.dart';
import '../../../../core/map/map_load.dart';
import '../../../../core/map/widgets/geo_map.dart';
import '../../../../core/map/widgets/map_scale_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_effects.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../../shared/widgets/icons/app_icon.dart';
import '../../../../shared/widgets/map/map_footer.dart';
import '../../../../shared/widgets/map/map_label.dart';
import '../../../../shared/widgets/map/map_scale_label.dart';
import '../../../../shared/widgets/navigation/app_top_bar.dart';
import '../../../../shared/widgets/sheets/confirm_sheet.dart';
import '../../../geotag/domain/models/photo_method.dart';
import '../../../geotag/presentation/widgets/photo_pin.dart';
import '../../domain/models/documentation_photo.dart';
import '../../domain/models/parcel.dart';
import '../../domain/models/parcel_failure.dart';
import '../../domain/models/photo_candidate.dart';
import '../../domain/models/vertex_source.dart';
import '../parcel_text.dart';
import '../providers/parcel_providers.dart';
import '../providers/photo_draft_provider.dart';
import '../widgets/parcel_detail_panel.dart';
import '../widgets/parcel_documentation.dart';
import '../widgets/parcel_name_sheet.dart';
import '../widgets/parcel_sources.dart';
import '../widgets/saved_parcel_layer.dart';
import '../widgets/vertex_pin.dart';

// Halaman satu bidang tersimpan. Semua angkanya dibaca dari database.
class ParcelDetailPage extends ConsumerStatefulWidget {
  // Semua data wajib dikirim oleh kerangka aplikasi.
  const ParcelDetailPage({
    super.key,
    required this.parcelId,
    required this.isJustSaved,
    required this.basemap,
    required this.createTiles,
    required this.esriApiKey,
    required this.onOpenMap,
    required this.onOpenHistory,
    required this.onOpenPhoto,
    required this.onOpenReport,
    required this.onExport,
  });

  // Identitas bidang yang dibuka.
  final String parcelId;

  // Tanda halaman dibuka tepat setelah bidang disimpan.
  final bool isJustSaved;

  // Peta dasar yang sedang dipakai.
  final BasemapType basemap;

  // Pembuat pengambil tile.
  final TileProviderFactory createTiles;

  // Kunci Esri untuk citra Esri.
  final String esriApiKey;

  // Aksi membuka tab Peta di letak bidang ini.
  final ValueChanged<Parcel> onOpenMap;

  // Aksi membuka tab Riwayat.
  final VoidCallback onOpenHistory;

  // Aksi membuka titik foto asal, dengan identitasnya.
  final ValueChanged<String> onOpenPhoto;

  // Aksi membuka laporan bidang ini.
  final VoidCallback onOpenReport;

  // Aksi membuka pilihan ekspor bidang ini.
  final VoidCallback onExport;

  // Membuat tempat menyimpan pengendali peta.
  @override
  ConsumerState<ParcelDetailPage> createState() => _ParcelDetailPageState();
}

class _ParcelDetailPageState extends ConsumerState<ParcelDetailPage> {
  // Panel paling tinggi memakai bagian layar ini.
  static const _maxPanelShare = 0.6;

  // Ruang untuk tombol di atas peta.
  static const _topSpace = 72.0;

  // Ruang untuk kredit dan pesan jaringan yang bisa muncul belakangan.
  static const _bottomSpace = 136.0;

  // Pengendali kamera peta.
  final _map = MapController();

  // Tinggi peta saat kamera terakhir diarahkan ke bidang.
  double? _fittedHeight;

  // Kamera hasil pengarahan terakhir. Null jika belum pernah diarahkan.
  MapCamera? _fittedCamera;

  // Bidang yang sedang dihapus. Tetap tampil sampai halaman tertutup.
  Parcel? _deleting;

  // Kegagalan menghapus. Null jika belum ada.
  ParcelFailure? _failure;

  // Lepaskan pengendali peta.
  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  // Menampilkan seluruh bidang setiap kali tinggi peta berubah.
  // Panel meninggi saat daftar fotonya selesai dibaca.
  void _fitTo(Parcel parcel, double top, double height) {
    if (_fittedHeight == height) return;
    _fittedHeight = height;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final fitted = _fittedCamera;
      final camera = _map.camera;
      // Peta yang sudah digeser pengguna dibiarkan di tempatnya.
      if (fitted != null &&
          (camera.center != fitted.center || camera.zoom != fitted.zoom)) {
        return;
      }
      fitPoints(
        _map,
        outlineOf(parcel),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s40,
          top + _topSpace,
          AppSpacing.s40,
          _bottomSpace,
        ),
        maxZoom: widget.basemap.maxZoom,
      );
      _fittedCamera = _map.camera;
    });
  }

  // Meminta nama baru lalu menyimpannya.
  Future<void> _rename(Parcel parcel) async {
    final repository = ref.read(parcelRepositoryProvider);
    setState(() => _failure = null);
    await showParcelNameSheet(
      context,
      title: 'Ubah nama bidang',
      description: 'Batas dan ukuran tidak ikut berubah.',
      submitLabel: 'Simpan nama',
      initialName: parcel.summary.name,
      onSubmit: (name) => repository.rename(parcel.summary.id, name),
    );
  }

  // Menghapus setelah disetujui, lalu menutup halaman.
  Future<void> _delete(Parcel parcel) async {
    final repository = ref.read(parcelRepositoryProvider);
    final isAccepted = await ConfirmSheet.show(
      context: context,
      title: 'Hapus bidang?',
      description:
          '${parcel.summary.name} akan hilang dari peta dan riwayat, '
          'dan tidak bisa dikembalikan. Titik foto tetap tersimpan.',
      confirmLabel: 'Hapus bidang',
      isDestructive: true,
    );
    if (!isAccepted || !mounted) return;
    setState(() {
      _deleting = parcel;
      _failure = null;
    });
    try {
      await repository.delete(parcel.summary.id);
      if (mounted) Navigator.of(context).pop();
    } on ParcelFailure catch (failure) {
      // Data masih ada, jadi halaman kembali seperti semula.
      if (!mounted) return;
      setState(() {
        _deleting = null;
        _failure = failure;
      });
    }
  }

  // Memilih isi halaman sesuai keadaan data.
  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(parcelProvider(widget.parcelId));
    final parcel = _deleting ?? (saved.hasError ? null : saved.value);
    return PopScope(
      // Tunggu kepastian dari database sebelum halaman ditutup.
      canPop: _deleting == null,
      child: Scaffold(
        backgroundColor: AppColors.paper,
        body: parcel == null ? _message(saved) : _detail(context, parcel),
      ),
    );
  }

  // Menyusun pesan saat bidang belum atau tidak bisa ditampilkan.
  Widget _message(AsyncValue<Parcel?> saved) {
    void goBack() => Navigator.of(context).pop();
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.screen),
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.s24,
          AppSpacing.s16,
          AppSpacing.s20,
        ),
        child: Column(
          spacing: AppSpacing.s16,
          children: [
            AppTopBar(title: 'Detail bidang', onBack: goBack),
            Expanded(
              child: switch (saved) {
                AsyncError(:final error) => ErrorState(
                  title: 'Bidang belum bisa dibuka',
                  description: parcelFailureText(
                    error is ParcelFailure
                        ? error
                        : ParcelFailure.storageUnavailable,
                  ),
                  primaryAction: AppButton(
                    label: 'Coba lagi',
                    onPressed: () => reopenParcels(ref),
                  ),
                ),
                AsyncData() => ErrorState(
                  title: 'Bidang tidak ditemukan',
                  description: parcelFailureText(ParcelFailure.notFound),
                  primaryAction: AppButton(label: 'Kembali', onPressed: goBack),
                ),
                _ => const LoadingState(title: 'Membuka bidang'),
              },
            ),
          ],
        ),
      ),
    );
  }

  // Menyusun peta di atas dan keterangan di bawah.
  Widget _detail(BuildContext context, Parcel parcel) {
    // Tombol dimulai di bawah status bar.
    final top = max(
      MediaQuery.paddingOf(context).top + AppSpacing.s4,
      AppSpacing.s12,
    );
    final photoCount = parcel.corners
        .where((corner) => corner.source is PhotoSource)
        .length;
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        spacing: AppSpacing.s8,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.mapPage),
              child: LayoutBuilder(
                builder: (context, area) {
                  _fitTo(parcel, top, area.maxHeight);
                  return _mapView(parcel, top);
                },
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: constraints.maxHeight * _maxPanelShare,
            ),
            child: ParcelDetailPanel(
              parcel: parcel.summary,
              isJustSaved: widget.isJustSaved,
              failure: _failure,
              onRename: _deleting == null ? () => _rename(parcel) : null,
              onDelete: _deleting == null ? () => _delete(parcel) : null,
              onOpenReport: _deleting == null
                  ? () => _leaveFor(widget.onOpenReport)
                  : null,
              onExport: _deleting == null
                  ? () => _leaveFor(widget.onExport)
                  : null,
              photoCount: photoCount,
              estimateCount: estimatesIn(
                parcel.corners.map((corner) => corner.source),
              ),
              documentation: ParcelDocumentation(
                parcelId: parcel.summary.id,
                onOpenPhoto: _deleting == null ? _openPhoto : null,
              ),
              // Gambar Manual juga bisa punya sudut dari foto.
              sources: photoCount > 0 ? _sources(parcel) : null,
            ),
          ),
        ],
      ),
    );
  }

  // Menyusun daftar asal titik dengan nama titik foto yang terbaru.
  Widget _sources(Parcel parcel) => ParcelSources(
    corners: parcel.corners,
    names: {
      for (final photo
          in ref.watch(photoCandidatesProvider).value ??
              const <PhotoCandidate>[])
        photo.photoId: photo.name,
    },
    onOpenPhoto: _deleting == null ? _openPhoto : null,
  );

  // Tekanan ganda tidak membuka dua halaman.
  void _openPhoto(String photoId) =>
      _leaveFor(() => widget.onOpenPhoto(photoId));

  // Menjalankan aksi hanya saat halaman ini yang paling atas.
  void _leaveFor(VoidCallback action) {
    if (ModalRoute.of(context)?.isCurrent ?? true) action();
  }

  // Menyusun peta dengan batas dan nomor sudut.
  Widget _mapView(Parcel parcel, double top) {
    final outline = outlineOf(parcel);
    return GeoMap(
      controller: _map,
      basemap: widget.basemap,
      createTiles: widget.createTiles,
      esriApiKey: widget.esriApiKey,
      initialCenter: outline.first,
      layers: [
        SavedParcelLayer(parcels: [parcel]),
        // Nomor sudut digambar setelahnya, supaya tidak tertutup foto.
        _documentationLayer(parcel),
        MarkerLayer(
          markers: [
            for (final (index, point) in outline.indexed)
              Marker(
                point: point,
                width: VertexPin.touchSize,
                height: VertexPin.touchSize,
                // Sudut tersimpan hanya ditampilkan, tidak bisa digeser.
                child: VertexPin(
                  number: index + 1,
                  point: point,
                  isSelected: false,
                ),
              ),
          ],
        ),
      ],
      overlay: (context, load, retry) => _overlay(parcel, top, load, retry),
    );
  }

  // Menyusun penanda foto dokumentasi yang letaknya bukan sudut bidang.
  Widget _documentationLayer(Parcel parcel) {
    final corners = {
      for (final corner in parcel.corners)
        if (corner.source case PhotoSource(:final photoId?)) photoId,
    };
    final photos =
        ref.watch(documentationProvider(parcel.summary.id)).value ??
        const <DocumentationPhoto>[];
    return MarkerLayer(
      markers: [
        for (final photo in photos)
          if (!corners.contains(photo.photoId))
            Marker(
              key: ValueKey(photo.photoId),
              point: LatLng(photo.position.latitude, photo.position.longitude),
              width: PhotoPin.touchSize,
              height: PhotoPin.touchSize,
              child: PhotoPin(
                label: '${photo.name}, foto dokumentasi',
                badge: '${photo.number}',
                isEstimate: photo.method == PhotoMethod.offset,
                color: photo.method == PhotoMethod.offset
                    ? AppColors.accent
                    : AppColors.success,
                onTap: _deleting == null
                    ? () => _openPhoto(photo.photoId)
                    : null,
              ),
            ),
      ],
    );
  }

  // Menyusun tombol, kredit, dan skala di atas peta.
  Widget _overlay(Parcel parcel, double top, MapLoad load, VoidCallback retry) {
    final canLeave = _deleting == null;
    return Stack(
      children: [
        Positioned(
          top: top,
          left: AppSpacing.s16,
          right: AppSpacing.s16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MapLabel(
                onTap: canLeave ? () => widget.onOpenMap(parcel) : null,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.s4,
                  children: [
                    AppIcon(
                      icon: AppIcons.altArrowLeftLinear,
                      size: AppSizes.iconSmall,
                      color: AppColors.ink,
                    ),
                    Text('Peta'),
                  ],
                ),
              ),
              MapLabel(
                onTap: canLeave ? widget.onOpenHistory : null,
                child: const Text('Riwayat'),
              ),
            ],
          ),
        ),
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
            trailing: MapScaleBuilder(
              controller: _map,
              builder: (scale) =>
                  MapScaleLabel(width: scale.width, label: scale.label),
            ),
          ),
        ),
      ],
    );
  }
}
