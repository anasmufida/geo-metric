import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/map/basemap.dart';
import '../../../../core/map/fit_points.dart';
import '../../../../core/map/map_config.dart';
import '../../../../core/map/map_view.dart';
import '../../../../core/map/widgets/geo_map.dart';
import '../../../../core/map/widgets/user_location_layer.dart';
import '../../../../core/providers/current_location_provider.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../../shared/widgets/sheets/confirm_sheet.dart';
import '../../../geotag/domain/models/photo_failure.dart';
import '../../../geotag/presentation/geotag_text.dart';
import '../../../geotag/presentation/providers/photo_providers.dart';
import '../../../geotag/presentation/widgets/photo_pin.dart';
import '../../domain/models/draft_check.dart';
import '../../domain/models/parcel_id.dart';
import '../../domain/models/parcel_method.dart';
import '../../domain/models/photo_candidate.dart';
import '../../domain/models/polygon_draft.dart';
import '../photo_choice.dart';
import '../providers/documentation_provider.dart';
import '../providers/parcel_providers.dart';
import '../providers/photo_draft_provider.dart';
import '../widgets/draft_layout.dart';
import '../widgets/draft_map_overlay.dart';
import '../widgets/draft_map_split.dart';
import '../widgets/parcel_draft_layer.dart';
import '../widgets/photo_choice_layer.dart';
import '../widgets/photo_choice_sheet.dart';
import '../widgets/photo_selection_panel.dart';
import '../widgets/review_panel.dart';
import '../widgets/save_draft_sheet.dart';

// Halaman membuat bidang dari titik foto yang sudah tersimpan.
// Ditutup dengan identitas bidang jika sudah tersimpan.
class PhotoPolygonPage extends ConsumerStatefulWidget {
  // Data dari kerangka aplikasi.
  const PhotoPolygonPage({
    super.key,
    required this.start,
    required this.basemap,
    required this.onChooseBasemap,
    required this.createTiles,
    required this.esriApiKey,
    required this.onGeotag,
    this.firstPhotoId,
  });

  // Bagian peta yang tampil pertama kali.
  final MapView start;

  // Peta dasar yang sedang dipakai.
  final BasemapType basemap;

  // Aksi tombol ganti peta dasar.
  final VoidCallback onChooseBasemap;

  // Pembuat pengambil tile.
  final TileProviderFactory createTiles;

  // Kunci Esri untuk citra Esri.
  final String esriApiKey;

  // Aksi menutup halaman ini lalu mengambil titik foto.
  final VoidCallback onGeotag;

  // Titik foto yang langsung dipilih. Null jika dimulai kosong.
  final String? firstPhotoId;

  // Membuat tempat menyimpan pengendali peta.
  @override
  ConsumerState<PhotoPolygonPage> createState() => _PhotoPolygonPageState();
}

class _PhotoPolygonPageState extends ConsumerState<PhotoPolygonPage> {
  // Banyaknya titik foto paling sedikit untuk membentuk bidang.
  static const _minPhotos = 3;

  // Pengendali kamera peta, dipakai semua tahap.
  final _map = MapController();

  // Identitas bidang. Tetap sama saat penyimpanan diulang.
  final _parcelId = newParcelId();

  // Tanda pilihan sedang ditinjau.
  var _isReviewing = false;

  // Tanda peta dan titik pertama sudah disiapkan.
  var _isPrepared = false;

  // Pemilik pilihan.
  PhotoDraftController get _drafts => ref.read(photoDraftProvider.notifier);

  // Lepaskan pengendali peta.
  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  // Memilih titik pertama, atau mendekatkan peta ke titik foto di sekitarnya.
  void _prepareOnce(List<PhotoCandidate> photos) {
    if (_isPrepared) return;
    _isPrepared = true;
    // Tunggu peta punya ukuran.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final first = photos
          .where((photo) => photo.photoId == widget.firstPhotoId)
          .firstOrNull;
      // Peta sudah dibuka tepat di titik pertama.
      if (first != null) return _drafts.select(first);
      final points = [for (final photo in photos) _pointOf(photo)];
      final nearby = points.where(_map.camera.visibleBounds.contains).toList();
      // Dekatkan peta supaya penanda yang berdekatan tidak bertumpuk.
      _fit(nearby.isEmpty ? points : nearby);
    });
  }

  // Letak titik foto dalam bentuk koordinat peta.
  static LatLng _pointOf(PhotoCandidate photo) =>
      LatLng(photo.position.latitude, photo.position.longitude);

  // Menampilkan semua titik yang dikirim.
  void _fit(List<LatLng> points) => fitPoints(
    _map,
    points,
    padding: DraftMapOverlay.fitPadding,
    maxZoom: widget.basemap.maxZoom,
  );

  // Memilih atau melepas titik. Penanda yang bertumpuk ditanyakan dulu.
  Future<void> _tapPin(List<PhotoChoice> choices, String photoId) async {
    final near = overlapping(
      choices,
      photoId,
      distance: PhotoPin.boxSize,
      toScreen: _map.camera.latLngToScreenOffset,
    );
    final picked = near.length > 1
        ? await PhotoChoiceSheet.show(context, near)
        : photoId;
    if (picked == null || !mounted) return;
    // Baca ulang, karena data bisa berubah selama sheet terbuka.
    final isChosen = ref
        .read(photoDraftProvider)
        .vertices
        .any((vertex) => vertex.photoId == picked);
    if (isChosen) return _drafts.release(picked);
    final photo = ref
        .read(photoCandidatesProvider)
        .value
        ?.where((photo) => photo.photoId == picked)
        .firstOrNull;
    if (photo != null) _drafts.select(photo);
  }

  // Membuka tinjauan dan menampilkan seluruh bidang.
  void _review(PolygonDraft draft) {
    setState(() => _isReviewing = true);
    // Tunggu ukuran peta yang baru sebelum mengatur kamera.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isReviewing) return;
      _fit([
        for (final DraftVertex(:position) in draft.vertices)
          LatLng(position.latitude, position.longitude),
      ]);
    });
  }

  // Meminta nama, lalu menyimpan pilihan yang sedang ditinjau.
  Future<void> _save(PolygonDraft draft, DraftMeasured measured) async {
    final isSaved = await showSaveDraftSheet(
      context,
      repository: ref.read(parcelRepositoryProvider),
      parcelId: _parcelId,
      method: ParcelMethod.photo,
      draft: draft,
      measured: measured,
      documentation: ref.read(chosenDocumentationProvider(ParcelMethod.photo)),
    );
    // Pilihan baru dilepas setelah database selesai menyimpan.
    if (isSaved && mounted) Navigator.of(context).pop(_parcelId);
  }

  // Mundur satu tahap. Pilihan hanya dibuang setelah disetujui.
  void _goBack() {
    if (_isReviewing) {
      setState(() => _isReviewing = false);
    } else if (ref.read(photoDraftProvider).vertices.isEmpty) {
      Navigator.of(context).pop();
    } else {
      _askDiscard();
    }
  }

  // Meminta kepastian sebelum membuang pilihan dan menutup halaman.
  Future<void> _askDiscard() async {
    final isAccepted = await ConfirmSheet.show(
      context: context,
      title: 'Buang pilihan titik?',
      description:
          'Bidang ini belum disimpan. Titik fotonya tetap ada di peta.',
      confirmLabel: 'Buang pilihan',
      cancelLabel: 'Lanjut memilih',
      isDestructive: true,
    );
    if (isAccepted && mounted) Navigator.of(context).pop();
  }

  // Memilih isi halaman sesuai keadaan data dan pilihan.
  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(photoCandidatesProvider);
    final draft = ref.watch(photoDraftProvider);
    final photos = saved.hasError ? null : saved.value;
    // Pilihan dokumentasi bertahan selama halaman terbuka.
    ref.listen(documentationChoiceProvider(ParcelMethod.photo), (_, _) {});
    return PopScope(
      canPop: draft.vertices.isEmpty && !_isReviewing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: photos == null
          ? _message(_unreadable(saved))
          // Pilihan yang sudah ada tidak boleh hilang karena foto berkurang.
          : photos.length < _minPhotos && draft.vertices.isEmpty
          ? _message(_tooFew(photos.length))
          : _editor(photos, draft),
    );
  }

  // Menyusun halaman tanpa peta.
  Widget _message(Widget message) =>
      DraftLayout(title: 'Dari Titik Foto', onBack: _goBack, child: message);

  // Pesan saat titik foto sedang atau tidak bisa dibaca.
  Widget _unreadable(AsyncValue<List<PhotoCandidate>> saved) => switch (saved) {
    AsyncError(:final error) => ErrorState(
      title: 'Titik foto belum bisa dibaca',
      description: photoFailureText(
        error is PhotoFailure ? error : PhotoFailure.storageUnavailable,
      ),
      primaryAction: AppButton(
        label: 'Coba lagi',
        onPressed: () => reopenPhotos(ref),
      ),
    ),
    _ => const LoadingState(title: 'Membuka titik foto'),
  };

  // Pesan saat titik fotonya belum cukup.
  Widget _tooFew(int count) => EmptyState(
    icon: AppIcons.cameraLinear,
    title: count == 0 ? 'Belum ada titik foto' : 'Baru ada $count titik foto',
    description:
        'Bidang membutuhkan minimal $_minPhotos titik foto. '
        'Ambil satu foto di setiap sudut lahan.',
    primaryAction: AppButton(
      label: 'Ambil Foto Geotag',
      onPressed: widget.onGeotag,
    ),
  );

  // Menyusun peta, panel, dan tombol utama.
  Widget _editor(List<PhotoCandidate> photos, PolygonDraft draft) {
    _prepareOnce(photos);
    final choices = photoChoices(photos, draft);
    final deleted = [
      for (final choice in choices)
        if (choice.isDeleted) choice.order!,
    ];
    // Hanya bentuk sah yang semua fotonya masih ada yang bisa disimpan.
    final ready = switch (draft.check) {
      final DraftMeasured measured when deleted.isEmpty => measured,
      _ => null,
    };
    // Tinjauan tertutup sendiri jika pilihannya tidak lagi bisa disimpan,
    // dan tidak terbuka lagi sebelum pengguna menekan Selesai.
    if (ready == null) _isReviewing = false;
    final isReviewing = _isReviewing && ready != null;
    return DraftLayout(
      title: isReviewing ? 'Tinjau bidang' : 'Dari Titik Foto',
      onBack: _goBack,
      action: AppButton(
        label: isReviewing ? 'Simpan bidang' : 'Selesai',
        onPressed: ready == null
            ? null
            : isReviewing
            ? () => _save(draft, ready)
            : () => _review(draft),
      ),
      child: DraftMapSplit(
        panelShare: isReviewing
            ? DraftMapSplit.reviewShare
            : DraftMapSplit.drawingShare,
        map: _mapView(photos, draft, choices, isReviewing: isReviewing),
        panel: isReviewing
            ? ReviewPanel(
                method: ParcelMethod.photo,
                draft: draft,
                measured: ready,
                onContinue: _goBack,
                onDiscard: _askDiscard,
              )
            : PhotoSelectionPanel(
                draft: draft,
                deletedOrders: deleted,
                onUndo: _drafts.undo,
              ),
      ),
    );
  }

  // Menyusun peta. Menekan bagian kosong tidak menambah apa pun.
  Widget _mapView(
    List<PhotoCandidate> photos,
    PolygonDraft draft,
    List<PhotoChoice> choices, {
    required bool isReviewing,
  }) {
    // Posisi hanya ditampilkan jika sudah pernah dicari di halaman lain.
    final location = ref.watch(currentLocationProvider).last;
    return GeoMap(
      controller: _map,
      basemap: widget.basemap,
      createTiles: widget.createTiles,
      esriApiKey: widget.esriApiKey,
      initialCenter: widget.start.center,
      initialZoom: widget.start.zoom,
      layers: [
        if (location != null) UserLocationLayer(fix: location.fix),
        ParcelDraftLayer(draft: draft, hasPins: false),
        PhotoChoiceLayer(
          choices: isReviewing
              ? [
                  for (final choice in choices)
                    if (choice.order != null) choice,
                ]
              : choices,
          onTap: isReviewing ? null : (id) => _tapPin(choices, id),
        ),
      ],
      overlay: (context, load, retry) => DraftMapOverlay(
        controller: _map,
        basemap: widget.basemap,
        load: load,
        onRetry: retry,
        onChooseBasemap: widget.onChooseBasemap,
        onShowAll: isReviewing || photos.isEmpty
            ? null
            : () => _fit([for (final photo in photos) _pointOf(photo)]),
      ),
    );
  }
}
