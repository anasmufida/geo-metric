import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/models/geospatial_failure.dart';
import '../../../../core/map/basemap.dart';
import '../../../../core/map/fit_points.dart';
import '../../../../core/map/map_config.dart';
import '../../../../core/map/map_load.dart';
import '../../../../core/map/map_view.dart';
import '../../../../core/map/widgets/geo_map.dart';
import '../../../../core/map/widgets/user_location_layer.dart';
import '../../../../core/providers/current_location_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/icons/app_icon.dart';
import '../../../../shared/widgets/sheets/confirm_sheet.dart';
import '../../domain/models/draft_check.dart';
import '../../domain/models/parcel_id.dart';
import '../../domain/models/parcel_method.dart';
import '../../domain/models/polygon_draft.dart';
import '../draft_text.dart';
import '../providers/parcel_draft_provider.dart';
import '../providers/parcel_providers.dart';
import '../widgets/draft_layout.dart';
import '../widgets/draft_map_overlay.dart';
import '../widgets/draft_map_split.dart';
import '../widgets/drawing_panel.dart';
import '../widgets/edit_position_panel.dart';
import '../widgets/parcel_draft_layer.dart';
import '../widgets/review_panel.dart';
import '../widgets/save_draft_sheet.dart';

// Halaman menggambar bidang langsung di peta.
// Ditutup dengan identitas bidang jika sudah tersimpan.
class ParcelDigitizePage extends ConsumerStatefulWidget {
  // Semua data wajib dikirim oleh kerangka aplikasi.
  const ParcelDigitizePage({
    super.key,
    required this.start,
    required this.basemap,
    required this.onChooseBasemap,
    required this.createTiles,
    required this.esriApiKey,
  });

  // Bagian peta yang dilihat pengguna sebelum halaman ini dibuka.
  final MapView start;

  // Peta dasar yang sedang dipakai.
  final BasemapType basemap;

  // Aksi tombol ganti peta dasar.
  final VoidCallback onChooseBasemap;

  // Pembuat pengambil tile.
  final TileProviderFactory createTiles;

  // Kunci Esri untuk citra Esri.
  final String esriApiKey;

  // Membuat tempat menyimpan pengendali peta.
  @override
  ConsumerState<ParcelDigitizePage> createState() => _ParcelDigitizePageState();
}

class _ParcelDigitizePageState extends ConsumerState<ParcelDigitizePage> {
  // Bagian tinggi untuk panel saat papan ketik terbuka.
  static const _keyboardShare = 0.65;

  // Pengendali kamera peta, dipakai semua tahap.
  final _map = MapController();

  // Isi kolom koordinat di Edit posisi.
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();

  // Identitas bidang. Tetap sama saat penyimpanan diulang.
  final _parcelId = newParcelId();

  // Tanda draf sedang ditinjau.
  var _isReviewing = false;

  // Pemilik draf.
  ParcelDraftController get _drafts => ref.read(parcelDraftProvider.notifier);

  // Lepaskan semua pengendali.
  @override
  void dispose() {
    _map.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  // Mengubah koordinat peta. Null jika angkanya mustahil.
  GeographicCoordinate? _coordinate(double latitude, double longitude) {
    try {
      return GeographicCoordinate(latitude: latitude, longitude: longitude);
    } on GeospatialFailure {
      return null;
    }
  }

  // Menambah sudut di titik peta yang dipilih.
  void _addAt(LatLng point) {
    final position = _coordinate(point.latitude, point.longitude);
    if (position != null) _drafts.add(position);
  }

  // Membuka Edit posisi dan mengisi kolomnya.
  void _openEditor(int vertexId) {
    _drafts.openEditor(vertexId);
    final edit = ref.read(parcelDraftProvider).edit;
    if (edit != null) _writeFields(edit.position);
  }

  // Menulis koordinat ke kedua kolom.
  void _writeFields(GeographicCoordinate position) {
    setState(() {
      _latitude.text = degreeText(position.latitude);
      _longitude.text = degreeText(position.longitude);
    });
  }

  // Memindahkan sudut yang diseret.
  void _dragTo(LatLng point) {
    final position = _coordinate(point.latitude, point.longitude);
    if (position == null) return;
    _drafts.moveTo(position);
    final edit = ref.read(parcelDraftProvider).edit;
    // Kolom hanya terlihat di Edit posisi.
    if (edit != null && !edit.isDragging) _writeFields(position);
  }

  // Memindahkan pratinjau mengikuti isi kolom.
  void _readFields() {
    // Susun ulang untuk memperbarui pesan kesalahan kolom.
    setState(() {});
    final shown = ref.read(parcelDraftProvider).edit?.position;
    if (shown == null) return;
    final latitude = _typed(_latitude, shown.latitude, 90);
    final longitude = _typed(_longitude, shown.longitude, 180);
    if (latitude == null || longitude == null) return;
    _drafts.moveTo(
      GeographicCoordinate(latitude: latitude, longitude: longitude),
    );
  }

  // Membaca satu kolom. Kolom yang tidak diubah memakai angka lengkapnya.
  double? _typed(TextEditingController field, double shown, double limit) =>
      field.text == degreeText(shown)
      ? shown
      : parseDegrees(field.text, limit: limit);

  // Menerapkan posisi, lalu menampilkan titiknya jika berada di luar layar.
  void _applyEdit() {
    final position = ref.read(parcelDraftProvider).edit?.position;
    _drafts.applyEdit();
    if (position == null) return;
    final point = LatLng(position.latitude, position.longitude);
    if (!_map.camera.visibleBounds.contains(point)) {
      _map.move(point, _map.camera.zoom);
    }
  }

  // Membuka tinjauan dan menampilkan seluruh bidang.
  void _review(PolygonDraft draft) {
    setState(() => _isReviewing = true);
    // Tunggu ukuran peta yang baru sebelum mengatur kamera.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isReviewing) return;
      fitPoints(
        _map,
        [
          for (final DraftVertex(:position) in draft.vertices)
            LatLng(position.latitude, position.longitude),
        ],
        padding: DraftMapOverlay.fitPadding,
        maxZoom: widget.basemap.maxZoom,
      );
    });
  }

  // Meminta nama, lalu menyimpan sudut yang sedang ditinjau.
  Future<void> _save(PolygonDraft draft, DraftMeasured measured) async {
    final isSaved = await showSaveDraftSheet(
      context,
      // Dibaca di awal, supaya penyimpanan tidak bergantung pada halaman ini.
      repository: ref.read(parcelRepositoryProvider),
      parcelId: _parcelId,
      method: ParcelMethod.manual,
      draft: draft,
      measured: measured,
    );
    // Draf baru dilepas setelah database selesai menyimpan.
    if (isSaved && mounted) Navigator.of(context).pop(_parcelId);
  }

  // Mundur satu tahap. Draf hanya dibuang setelah disetujui.
  void _goBack() {
    final draft = ref.read(parcelDraftProvider);
    if (_isReviewing) {
      setState(() => _isReviewing = false);
    } else if (draft.edit != null) {
      _drafts.cancelEdit();
    } else if (draft.vertices.isEmpty) {
      Navigator.of(context).pop();
    } else {
      _askDiscard();
    }
  }

  // Meminta kepastian sebelum membuang draf dan menutup halaman.
  Future<void> _askDiscard() async {
    final isAccepted = await ConfirmSheet.show(
      context: context,
      title: 'Buang gambar bidang?',
      description:
          'Bidang ini belum disimpan. Titik yang sudah ditandai akan hilang.',
      confirmLabel: 'Buang gambar',
      cancelLabel: 'Lanjut menggambar',
      isDestructive: true,
    );
    if (isAccepted && mounted) Navigator.of(context).pop();
  }

  // Menyusun halaman sesuai tahap.
  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(parcelDraftProvider);
    final edit = draft.edit;
    final isEditing = edit != null && !edit.isDragging;
    return PopScope(
      canPop: draft.vertices.isEmpty && !_isReviewing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: DraftLayout(
        title: _title(draft, isEditing: isEditing),
        onBack: _goBack,
        action: _action(draft, isEditing: isEditing),
        child: _content(context, draft, isEditing: isEditing),
      ),
    );
  }

  // Memilih judul halaman.
  String _title(PolygonDraft draft, {required bool isEditing}) {
    if (_isReviewing) return 'Tinjau bidang';
    if (isEditing) return 'Edit posisi';
    final edit = draft.edit;
    if (edit == null) return 'Gambar Manual';
    final index = draft.vertices.indexWhere((v) => v.id == edit.vertexId);
    return 'Geser titik ${index + 1}';
  }

  // Membagi tinggi untuk peta dan panel.
  Widget _content(
    BuildContext context,
    PolygonDraft draft, {
    required bool isEditing,
  }) {
    final hasKeyboard = View.of(context).viewInsets.bottom > 0;
    final share = _isReviewing
        ? DraftMapSplit.reviewShare
        : isEditing && hasKeyboard
        ? _keyboardShare
        : DraftMapSplit.drawingShare;
    return DraftMapSplit(
      panelShare: share,
      map: _mapView(draft),
      panel: _panel(draft, isEditing: isEditing),
    );
  }

  // Memilih isi panel.
  Widget _panel(PolygonDraft draft, {required bool isEditing}) {
    if (_isReviewing) {
      if (draft.check case final DraftMeasured measured) {
        return ReviewPanel(
          method: ParcelMethod.manual,
          draft: draft,
          measured: measured,
          onContinue: _goBack,
          onDiscard: _askDiscard,
        );
      }
    }
    if (isEditing) {
      return EditPositionPanel(
        draft: draft,
        latitude: _latitude,
        longitude: _longitude,
        isLatitudeValid: _isValid(_latitude, 90),
        isLongitudeValid: _isValid(_longitude, 180),
        onChanged: _readFields,
        onRemove: _drafts.removeSelected,
      );
    }
    return DrawingPanel(draft: draft, onUndo: _drafts.undo);
  }

  // Memeriksa isi satu kolom.
  bool _isValid(TextEditingController field, double limit) =>
      parseDegrees(field.text, limit: limit) != null;

  // Menyusun tombol utama untuk setiap tahap.
  Widget _action(PolygonDraft draft, {required bool isEditing}) {
    if (_isReviewing) {
      final measured = draft.check;
      return AppButton(
        label: 'Simpan bidang',
        onPressed: measured is DraftMeasured
            ? () => _save(draft, measured)
            : null,
      );
    }
    if (isEditing) {
      final canApply = _isValid(_latitude, 90) && _isValid(_longitude, 180);
      return AppButton(
        label: 'Terapkan posisi',
        onPressed: canApply ? _applyEdit : null,
      );
    }
    if (draft.vertices.length < 3) {
      return AppButton(
        label: 'Tambah titik ${draft.vertices.length + 1}',
        onPressed: () => _addAt(_map.camera.center),
      );
    }
    return AppButton(
      label: 'Selesai',
      // Hanya bentuk sah yang tidak sedang diubah yang bisa diselesaikan.
      onPressed: draft.check is DraftMeasured && draft.edit == null
          ? () => _review(draft)
          : null,
    );
  }

  // Menyusun peta dengan draf di atasnya.
  Widget _mapView(PolygonDraft draft) {
    // Posisi hanya ditampilkan jika sudah pernah dicari di halaman lain.
    final location = ref.watch(currentLocationProvider).last;
    final isDrawing = !_isReviewing && draft.edit == null;
    return GeoMap(
      controller: _map,
      basemap: widget.basemap,
      createTiles: widget.createTiles,
      esriApiKey: widget.esriApiKey,
      initialCenter: widget.start.center,
      initialZoom: widget.start.zoom,
      onTap: isDrawing ? _addAt : null,
      layers: [
        // Titik biru di bawah, supaya tidak menutupi sudut bidang.
        if (location != null) UserLocationLayer(fix: location.fix),
        ParcelDraftLayer(
          draft: draft,
          isEditable: !_isReviewing,
          onSelect: _openEditor,
          onDragStart: _drafts.startDrag,
          onDragMove: _dragTo,
          onDragEnd: _drafts.endDrag,
        ),
      ],
      overlay: (context, load, retry) => _overlay(
        load,
        retry,
        // Tanda tengah hanya berguna selama tombolnya menambah titik.
        hasCrosshair: isDrawing && draft.vertices.length < 3,
      ),
    );
  }

  // Menyusun tanda tengah, tombol, dan kredit di atas peta.
  Widget _overlay(
    MapLoad load,
    VoidCallback retry, {
    required bool hasCrosshair,
  }) {
    return Stack(
      children: [
        if (hasCrosshair)
          // Sentuhan diteruskan ke peta.
          IgnorePointer(
            child: Center(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: AppColors.paper.withValues(alpha: 0.6),
                  shape: const CircleBorder(),
                ),
                child: const AppIcon(
                  icon: AppIcons.targetLinear,
                  size: AppSizes.iconLarge,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        DraftMapOverlay(
          controller: _map,
          basemap: widget.basemap,
          load: load,
          onRetry: retry,
          onChooseBasemap: widget.onChooseBasemap,
        ),
      ],
    );
  }
}
