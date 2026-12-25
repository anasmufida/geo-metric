import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_provider.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../data/repositories/stored_photo_repository.dart';
import '../../domain/models/photo_failure.dart';
import '../../domain/models/photo_point.dart';
import '../../domain/repositories/photo_repository.dart';

// Penyimpanan titik foto untuk semua halaman. Diganti tiruan saat tes.
final photoRepositoryProvider = Provider<PhotoRepository>((ref) {
  final repository = StoredPhotoRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(photoStorageProvider),
  );
  // Rapikan sisa sesi sebelumnya sekali, tanpa menahan tampilan.
  unawaited(_tidyUp(repository));
  return repository;
});

// Kegagalan merapikan tidak mengganggu pengguna, karena akan dicoba lagi
// saat aplikasi dibuka berikutnya.
Future<void> _tidyUp(PhotoRepository repository) async {
  try {
    await repository.reconcile();
  } on PhotoFailure {
    return;
  }
}

// Pengulangan otomatis dimatikan, karena halaman punya tombol Coba lagi.
Duration? _noRetry(int count, Object error) => null;

// Semua titik foto untuk Riwayat dan Peta.
final photoPointsProvider = StreamProvider.autoDispose<List<PhotoPoint>>(
  (ref) => ref.watch(photoRepositoryProvider).watchAll(),
  retry: _noRetry,
);

// Satu titik untuk halaman Detail. Isinya null jika sudah dihapus.
final photoPointProvider = StreamProvider.autoDispose
    .family<PhotoPoint?, String>(
      (ref, id) => ref.watch(photoRepositoryProvider).watchById(id),
      retry: _noRetry,
    );

// Lokasi satu berkas foto. Isinya null jika berkasnya hilang.
final photoFileProvider = FutureProvider.autoDispose.family<String?, String>(
  (ref, fileName) => ref.watch(photoRepositoryProvider).locate(fileName),
  retry: _noRetry,
);

// Membuka ulang database setelah gagal. Semua daftar ikut dibaca ulang.
void reopenPhotos(WidgetRef ref) => ref.invalidate(appDatabaseProvider);
