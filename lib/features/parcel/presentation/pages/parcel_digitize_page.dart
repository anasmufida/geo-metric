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
import '../../../geotag/presentation/widgets/photo_pin.dart';
import '../../domain/models/draft_check.dart';
import '../../domain/models/parcel_id.dart';
import '../../domain/models/parcel_method.dart';
import '../../domain/models/photo_candidate.dart';
import '../../domain/models/polygon_draft.dart';
import '../../domain/models/vertex_source.dart';
import '../draft_text.dart';
import '../photo_choice.dart';
import '../providers/documentation_provider.dart';
import '../providers/parcel_draft_provider.dart';
import '../providers/parcel_providers.dart';
import '../providers/photo_draft_provider.dart';
import '../widgets/draft_layout.dart';
import '../widgets/draft_map_overlay.dart';
import '../widgets/draft_map_split.dart';
import '../widgets/drawing_panel.dart';
import '../widgets/edit_position_panel.dart';
import '../widgets/parcel_draft_layer.dart';
import '../widgets/photo_choice_layer.dart';
import '../widgets/photo_choice_sheet.dart';
import '../widgets/review_panel.dart';
import '../widgets/save_draft_sheet.dart';
import '../widgets/snap_panel.dart';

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

  // Pratinjau sebelum memilih foto. Null jika pemilihan foto tidak terbuka.
  VertexEdit? _beforeSnap;

  // Urutan sudut lain yang sudah memakai foto yang baru ditekan.
  int? _usedOrder;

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

  // Membuka pemilihan foto untuk sudut yang sedang diubah.
  void _openSnap() {
    // Papan ketik tidak dibutuhkan lagi.
    FocusScope.of(context).unfocus();
    setState(() {
      _beforeSnap = ref.read(parcelDraftProvider).edit;
      _usedOrder = null;
    });
  }

  // Menempelkan pratinjau ke foto yang ditekan.
  // Penanda yang bertumpuk ditanyakan dulu.
  Future<void> _tapPhoto(List<PhotoChoice> choices, String photoId) async {
    final near = overlapping(
      choices,
      photoId,
      distance: PhotoPin.boxSize,
      toScreen: _map.camera.latLngToScreenOffset,
    );
    final picked = near.length > 1
        ? await PhotoChoiceSheet.show(
            context,
            near,
            chosenHint: 'Sudah dipakai bidang ini',
          )
        : photoId;
    // Pemilihan bisa sudah ditutup selama sheet terbuka.
    if (picked == null || !mounted || _beforeSnap == null) return;
    // Baca ulang, karena foto bisa dihapus selama sheet terbuka.
    final photo = ref
        .read(photoCandidatesProvider)
        .value
        ?.where((photo) => photo.photoId == picked)
        .firstOrNull;
    if (photo == null) return;
    final draft = ref.read(parcelDraftProvider);
    final used = draft.vertices.indexWhere(
      (vertex) => vertex.id != draft.edit?.vertexId && vertex.photoId == picked,
    );
    setState(() => _usedOrder = used < 0 ? null : used + 1);
    if (used < 0) _drafts.snapTo(photo);
  }

  // Menerapkan letak foto, lalu kembali menggambar.
  void _applySnap() {
    setState(() => _beforeSnap = null);
    _applyEdit();
  }

  // Menutup pemilihan foto. Letak dan asal kembali seperti sebelumnya.
  void _cancelSnap(VertexEdit before) {
    setState(() => _beforeSnap = null);
    _drafts.restoreEdit(before);
    _writeFields(before.position);
  }

  // Menampilkan semua titik foto beserta sudut yang sedang diubah.
  void _showAllPhotos(List<PhotoCandidate> photos) => fitPoints(
    _map,
    [
      for (final PhotoCandidate(:position) in photos)
        LatLng(position.latitude, position.longitude),
      if (ref.read(parcelDraftProvider).edit case VertexEdit(:final position))
        LatLng(position.latitude, position.longitude),
    ],
    padding: DraftMapOverlay.fitPadding,
    maxZoom: widget.basemap.maxZoom,
  );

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
      documentation: ref.read(chosenDocumentationProvider(ParcelMethod.manual)),
    );
    // Draf baru dilepas setelah database selesai menyimpan.
    if (isSaved && mounted) Navigator.of(context).pop(_parcelId);
  }

  // Mundur satu tahap. Draf hanya dibuang setelah disetujui.
  void _goBack() {
    final draft = ref.read(parcelDraftProvider);
    if (_beforeSnap case final before?) {
      _cancelSnap(before);
    } else if (_isReviewing) {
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
    // Pilihan dokumentasi bertahan selama halaman terbuka.
    ref.listen(documentationChoiceProvider(ParcelMethod.manual), (_, _) {});
    // Titik foto hanya dibaca jika ada sudut yang memakainya.
    final photos = _beforeSnap != null || draft.photoCount > 0
        ? ref.watch(photoCandidatesProvider)
        : null;
    final deleted = _deletedOrders(draft, photos);
    // Tinjauan tertutup sendiri jika foto asalnya baru saja dihapus.
    if (deleted.isNotEmpty) _isReviewing = false;
    return PopScope(
      canPop: draft.vertices.isEmpty && !_isReviewing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: DraftLayout(
        title: _title(draft, isEditing: isEditing),
        onBack: _goBack,
        action: _action(draft, photos, deleted, isEditing: isEditing),
        child: _content(context, draft, photos, deleted, isEditing: isEditing),
      ),
    );
  }

  // Urutan sudut yang foto asalnya sudah dihapus. Kosong selama foto belum
  // terbaca, karena belum terbaca tidak berarti sudah dihapus.
  List<int> _deletedOrders(
    PolygonDraft draft,
    AsyncValue<List<PhotoCandidate>>? photos,
  ) {
    if (photos == null || photos.hasError || !photos.hasValue) return const [];
    final known = {for (final photo in photos.requireValue) photo.photoId};
    return [
      for (final (index, vertex) in draft.vertices.indexed)
        if (vertex.photoId case final id? when !known.contains(id)) index + 1,
    ];
  }

  // Memilih judul halaman.
  String _title(PolygonDraft draft, {required bool isEditing}) {
    if (_beforeSnap != null) return 'Tempel ke foto';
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
    PolygonDraft draft,
    AsyncValue<List<PhotoCandidate>>? photos,
    List<int> deleted, {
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
      map: _mapView(draft, photos),
      panel: _panel(draft, photos, deleted, isEditing: isEditing),
    );
  }

  // Memilih isi panel.
  Widget _panel(
    PolygonDraft draft,
    AsyncValue<List<PhotoCandidate>>? photos,
    List<int> deleted, {
    required bool isEditing,
  }) {
    if (_beforeSnap != null) {
      return SnapPanel(
        draft: draft,
        isDeleted: _isSnapDeleted(draft, deleted),
        usedOrder: _usedOrder,
      );
    }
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
        onSnap: _openSnap,
        onRemove: _drafts.removeSelected,
      );
    }
    return DrawingPanel(
      draft: draft,
      deletedOrders: deleted,
      onUndo: _drafts.undo,
    );
  }

  // Memeriksa apakah foto yang sedang dipilih baru saja dihapus.
  bool _isSnapDeleted(PolygonDraft draft, List<int> deleted) {
    final index = draft.vertices.indexWhere(
      (vertex) => vertex.id == draft.edit?.vertexId,
    );
    return deleted.contains(index + 1);
  }

  // Memeriksa isi satu kolom.
  bool _isValid(TextEditingController field, double limit) =>
      parseDegrees(field.text, limit: limit) != null;

  // Menyusun tombol utama untuk setiap tahap.
  Widget _action(
    PolygonDraft draft,
    AsyncValue<List<PhotoCandidate>>? photos,
    List<int> deleted, {
    required bool isEditing,
  }) {
    if (_beforeSnap != null) {
      final canUse =
          draft.edit?.source is PhotoSource &&
          (photos?.hasValue ?? false) &&
          !_isSnapDeleted(draft, deleted);
      return AppButton(
        label: 'Gunakan koordinat foto',
        onPressed: canUse ? _applySnap : null,
      );
    }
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
      // Hanya bentuk sah yang tidak sedang diubah yang bisa diselesaikan,
      // dan semua foto asalnya masih ada.
      onPressed:
          draft.check is DraftMeasured && draft.edit == null && deleted.isEmpty
          ? () => _review(draft)
          : null,
    );
  }

  // Menyusun peta dengan draf di atasnya.
  Widget _mapView(
    PolygonDraft draft,
    AsyncValue<List<PhotoCandidate>>? photos,
  ) {
    final isSnapping = _beforeSnap != null;
    final candidates = photos?.value ?? const <PhotoCandidate>[];
    final choices = isSnapping
        ? photoChoices(candidates, draft)
        : const <PhotoChoice>[];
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
          isEditable: !_isReviewing && !isSnapping,
          onSelect: _openEditor,
          onDragStart: _drafts.startDrag,
          onDragMove: _dragTo,
          onDragEnd: _drafts.endDrag,
        ),
        // Titik foto hanya muncul saat dipilih, supaya tidak menghalangi.
        if (isSnapping)
          PhotoChoiceLayer(
            choices: choices,
            onTap: (photoId) => _tapPhoto(choices, photoId),
          ),
      ],
      overlay: (context, load, retry) => _overlay(
        load,
        retry,
        // Tanda tengah hanya berguna selama tombolnya menambah titik.
        hasCrosshair: isDrawing && draft.vertices.length < 3,
        onShowAll: isSnapping && candidates.isNotEmpty
            ? () => _showAllPhotos(candidates)
            : null,
      ),
    );
  }

  // Menyusun tanda tengah, tombol, dan kredit di atas peta.
  Widget _overlay(
    MapLoad load,
    VoidCallback retry, {
    required bool hasCrosshair,
    required VoidCallback? onShowAll,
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
          onShowAll: onShowAll,
        ),
      ],
    );
  }
}
