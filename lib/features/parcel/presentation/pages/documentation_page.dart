import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_effects.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/buttons/app_chip.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../geotag/domain/models/photo_failure.dart';
import '../../../geotag/presentation/geotag_text.dart';
import '../../../geotag/presentation/providers/photo_providers.dart';
import '../../domain/models/documentation_scan.dart';
import '../../domain/models/parcel_failure.dart';
import '../parcel_text.dart';
import '../widgets/documentation_candidate_tile.dart';
import '../widgets/draft_layout.dart';

// Halaman mencentang foto dokumentasi, untuk draf dan bidang tersimpan.
class DocumentationPage extends ConsumerStatefulWidget {
  // Dibuka lewat open.
  const DocumentationPage._({
    required this.watchScan,
    required this.initial,
    required this.allowsEmpty,
    required this.submitLabel,
    required this.onSubmit,
  });

  // Pembaca foto yang boleh dipilih, selalu mengikuti data terbaru.
  final AsyncValue<DocumentationScan> Function(WidgetRef ref) watchScan;

  // Foto yang sudah dicentang sebelumnya.
  final Set<String> initial;

  // Tanda pilihan kosong boleh diterapkan.
  final bool allowsEmpty;

  // Tulisan tombol utama menurut jumlah foto terpilih.
  final String Function(int count) submitLabel;

  // Aksi menerapkan pilihan. Kegagalannya berupa ParcelFailure.
  final Future<void> Function(Set<String> photoIds) onSubmit;

  // Membuka halaman di atas halaman yang sedang tampil.
  static Future<void> open(
    BuildContext context, {
    required AsyncValue<DocumentationScan> Function(WidgetRef ref) watchScan,
    required bool allowsEmpty,
    required String Function(int count) submitLabel,
    required Future<void> Function(Set<String> photoIds) onSubmit,
    Set<String> initial = const {},
  }) {
    final duration = AppMotion.dissolveOf(context);
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        transitionsBuilder: (_, animation, _, page) =>
            FadeTransition(opacity: animation, child: page),
        pageBuilder: (_, _, _) => DocumentationPage._(
          watchScan: watchScan,
          initial: initial,
          allowsEmpty: allowsEmpty,
          submitLabel: submitLabel,
          onSubmit: onSubmit,
        ),
      ),
    );
  }

  // Membuat tempat menyimpan centang.
  @override
  ConsumerState<DocumentationPage> createState() => _DocumentationPageState();
}

class _DocumentationPageState extends ConsumerState<DocumentationPage> {
  // Identitas foto yang dicentang.
  late final _chosen = {...widget.initial};

  // Tanda pilihan sedang diterapkan.
  var _isBusy = false;

  // Kegagalan terakhir. Null jika tidak ada.
  ParcelFailure? _failure;

  // Mencentang atau melepas centang satu foto.
  void _toggle(String photoId) => setState(() {
    if (!_chosen.remove(photoId)) _chosen.add(photoId);
  });

  // Mencentang semua foto yang berkasnya masih ada.
  Future<void> _chooseAll(List<DocumentationCandidate> candidates) async {
    final repository = ref.read(photoRepositoryProvider);
    final found = await Future.wait([
      for (final DocumentationCandidate(:photo) in candidates)
        repository
            .locate(photo.fileName)
            .then<String?>((path) => path == null ? null : photo.photoId)
            // Berkas yang tidak bisa diperiksa tidak ikut dicentang.
            .onError<PhotoFailure>((_, _) => null),
    ]);
    if (mounted) setState(() => _chosen.addAll(found.nonNulls));
  }

  // Menerapkan pilihan. Pilihan tetap ada jika gagal.
  Future<void> _submit(Set<String> photoIds) async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _failure = null;
    });
    try {
      await widget.onSubmit(photoIds);
      if (mounted) Navigator.of(context).pop();
    } on ParcelFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _failure = failure;
      });
    }
  }

  // Memilih isi halaman sesuai keadaan data.
  @override
  Widget build(BuildContext context) {
    final scan = widget.watchScan(ref);
    final ready = scan.hasError ? null : scan.value;
    // Hanya foto yang masih ada dan belum tertaut yang bisa diterapkan.
    final valid = {
      for (final candidate
          in ready?.candidates ?? const <DocumentationCandidate>[])
        if (!candidate.isLinked && _chosen.contains(candidate.photo.photoId))
          candidate.photo.photoId,
    };
    final hasList = ready != null && ready.candidates.isNotEmpty;
    return PopScope(
      // Tunggu kepastian dari database sebelum halaman ditutup.
      canPop: !_isBusy,
      child: DraftLayout(
        title: 'Foto dokumentasi',
        onBack: () => Navigator.of(context).maybePop(),
        action: hasList
            ? AppButton(
                label: widget.submitLabel(valid.length),
                onPressed: _isBusy || (valid.isEmpty && !widget.allowsEmpty)
                    ? null
                    : () => _submit(valid),
              )
            : null,
        child: ready == null
            ? _unreadable(scan)
            : hasList
            ? _list(ready, valid)
            : _empty(ready),
      ),
    );
  }

  // Pesan saat foto sedang atau tidak bisa diperiksa.
  Widget _unreadable(AsyncValue<DocumentationScan> scan) => switch (scan) {
    AsyncError(:final error) => ErrorState(
      title: 'Foto belum bisa diperiksa',
      description: switch (error) {
        ParcelFailure() => parcelFailureText(error),
        PhotoFailure() => photoFailureText(error),
        _ => parcelFailureText(ParcelFailure.storageUnavailable),
      },
      primaryAction: AppButton(
        label: 'Coba lagi',
        onPressed: () => reopenPhotos(ref),
      ),
    ),
    _ => const LoadingState(title: 'Memeriksa foto'),
  };

  // Pesan saat tidak ada foto yang bisa dipilih, beserta alasannya.
  Widget _empty(DocumentationScan scan) {
    final others = scan.outsideCount + scan.failedCount;
    return EmptyState(
      icon: AppIcons.cameraLinear,
      title: others == 0
          ? 'Belum ada titik foto'
          : 'Tidak ada foto di bidang ini',
      description: others == 0
          ? 'Ambil Foto Geotag di dalam lahan ini lebih dulu.'
          : [
              if (scan.outsideCount > 0)
                '${scan.outsideCount} titik foto berada di luar batasnya.',
              if (scan.failedCount > 0) _failedText(scan.failedCount),
            ].join(' '),
    );
  }

  // Keterangan foto yang letaknya tidak bisa dihitung.
  static String _failedText(int count) =>
      '$count titik foto terlalu jauh untuk diperiksa.';

  // Menyusun pesan, tombol pilih semua, dan daftar foto.
  Widget _list(DocumentationScan scan, Set<String> valid) {
    final candidates = scan.candidates;
    final open = [
      for (final candidate in candidates)
        if (!candidate.isLinked) candidate,
    ];
    final known = {for (final c in candidates) c.photo.photoId};
    final header = <Widget>[
      if (_failure case final failure?)
        StatusBanner(
          tone: StatusTone.error,
          message: parcelFailureText(failure),
        )
      else if (!known.containsAll(_chosen))
        const StatusBanner(
          tone: StatusTone.warning,
          message: 'Ada foto pilihan yang sudah dihapus, jadi tidak ikut.',
        )
      else if (open.isEmpty)
        const StatusBanner(
          tone: StatusTone.success,
          message: 'Semua foto di bidang ini sudah tertaut.',
        )
      else
        const StatusBanner(
          tone: StatusTone.info,
          message: 'Centang foto yang menggambarkan lahan ini.',
        ),
      if (scan.failedCount > 0)
        StatusBanner(
          tone: StatusTone.warning,
          message: _failedText(scan.failedCount),
        ),
      if (open.isNotEmpty)
        AppChip(
          label: valid.isEmpty ? 'Pilih semua' : 'Kosongkan pilihan',
          onTap: _isBusy
              ? null
              : valid.isEmpty
              ? () => _chooseAll(open)
              : () => setState(_chosen.clear),
        ),
    ];
    return ListView.separated(
      itemCount: header.length + candidates.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s12),
      // Baris dan gambarnya baru dibuat saat hampir terlihat.
      itemBuilder: (_, index) {
        if (index < header.length) return header[index];
        final candidate = candidates[index - header.length];
        final photoId = candidate.photo.photoId;
        return DocumentationCandidateTile(
          key: ValueKey(photoId),
          candidate: candidate,
          isChosen: valid.contains(photoId),
          onTap: _isBusy ? null : () => _toggle(photoId),
        );
      },
    );
  }
}
