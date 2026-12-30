import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_provider.dart';
import '../../data/repositories/drift_parcel_repository.dart';
import '../../domain/models/documentation_photo.dart';
import '../../domain/models/parcel.dart';
import '../../domain/repositories/parcel_repository.dart';

// Penyimpanan bidang untuk semua halaman. Diganti tiruan saat tes.
final parcelRepositoryProvider = Provider<ParcelRepository>(
  (ref) => DriftParcelRepository(ref.watch(appDatabaseProvider)),
);

// Pengulangan otomatis dimatikan, karena halaman punya tombol Coba lagi.
Duration? _noRetry(int count, Object error) => null;

// Daftar ringkas untuk Riwayat.
final parcelSummariesProvider = StreamProvider.autoDispose<List<ParcelSummary>>(
  (ref) => ref.watch(parcelRepositoryProvider).watchSummaries(),
  retry: _noRetry,
);

// Semua bidang beserta batasnya untuk Peta.
final savedParcelsProvider = StreamProvider.autoDispose<List<Parcel>>(
  (ref) => ref.watch(parcelRepositoryProvider).watchAll(),
  retry: _noRetry,
);

// Satu bidang untuk halaman Detail. Isinya null jika sudah dihapus.
final parcelProvider = StreamProvider.autoDispose.family<Parcel?, String>(
  (ref, id) => ref.watch(parcelRepositoryProvider).watchById(id),
  retry: _noRetry,
);

// Foto dokumentasi satu bidang, hanya dibaca oleh halaman Detail.
final documentationProvider = StreamProvider.autoDispose
    .family<List<DocumentationPhoto>, String>(
      (ref, id) => ref.watch(parcelRepositoryProvider).watchDocumentation(id),
      retry: _noRetry,
    );

// Membuka ulang database setelah gagal. Semua daftar ikut dibaca ulang.
void reopenParcels(WidgetRef ref) => ref.invalidate(appDatabaseProvider);
