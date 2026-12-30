import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/infrastructure_providers.dart';
import '../../../geotag/presentation/providers/photo_providers.dart';
import '../../../parcel/presentation/providers/parcel_providers.dart';
import '../../data/qr/qr_encoder.dart';
import '../../data/repositories/local_report_repository.dart';
import '../../domain/models/qr_matrix.dart';
import '../../domain/models/report_snapshot.dart';
import '../../domain/repositories/report_repository.dart';

// Penyusun laporan untuk pratinjau dan ekspor. Diganti tiruan saat tes.
final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => LocalReportRepository(
    parcels: ref.watch(parcelRepositoryProvider),
    photos: ref.watch(photoRepositoryProvider),
    resizer: ref.watch(photoResizerProvider),
    storage: ref.watch(exportStorageProvider),
    loadAsset: rootBundle.load,
  ),
);

// Laporan satu bidang, dibekukan saat halaman dibuka. Perubahan data setelah
// itu baru terlihat saat laporan dibuka lagi.
final reportProvider = FutureProvider.autoDispose
    .family<ReportSnapshot, String>(
      (ref, id) => ref.watch(reportRepositoryProvider).prepare(id),
      // Halaman punya tombol Coba lagi.
      retry: (_, _) => null,
    );

// Penyusun kode QR untuk layar. Pembuatnya sama dengan yang dipakai PDF.
final qrEncoderProvider = Provider<QrMatrix Function(String data)>(
  (ref) => encodeQr,
);
