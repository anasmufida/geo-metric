import '../platform/location/location_failure.dart';
import '../platform/location/location_fix.dart';
import '../platform/location/location_text.dart';

// Posisi yang berhasil didapat beserta mutunya.
class LocatedFix {
  // Semua data wajib dikirim.
  const LocatedFix({
    required this.fix,
    required this.isApproximate,
    required this.isOld,
  });

  // Posisi dari HP.
  final LocationFix fix;

  // Tanda pengguna hanya mengizinkan lokasi perkiraan.
  final bool isApproximate;

  // Tanda posisi sudah tidak bisa disebut posisi sekarang.
  final bool isOld;

  // Posisi yang sama, tetapi sudah ditandai lama.
  LocatedFix get aged =>
      LocatedFix(fix: fix, isApproximate: isApproximate, isOld: true);

  // Tanda posisi masih baru, presisi, dan akurasinya diketahui.
  bool get isReliable => !isOld && !isApproximate && fix.accuracy != null;

  // Tulisan mutu dan akurasi. Nama dipakai jika tidak ada peringatan.
  String describe(String name) {
    final status = isOld
        ? 'Posisi lama'
        : isApproximate
        ? 'Lokasi perkiraan'
        : name;
    return '$status · ${accuracyText(fix.accuracy)}';
  }
}

// Keadaan pencarian posisi. Setiap keadaan membawa posisi terakhir.
sealed class CurrentLocationState {
  // Posisi terakhir null jika belum pernah berhasil.
  const CurrentLocationState(this.last);

  // Posisi terakhir yang berhasil didapat.
  final LocatedFix? last;

  // Pesan untuk pengguna. Null jika tidak ada yang perlu dikatakan.
  String? get message => switch (this) {
    LocationLoading() => 'Mencari posisi. Tetap di tempat terbuka',
    LocationFailed(:final failure) => failureText(failure),
    LocationIdle() || LocationReady() => null,
  };

  // Keadaan yang sama dengan posisi yang sudah ditandai lama.
  CurrentLocationState get aged {
    final old = last?.aged;
    if (old == null) return this;
    return switch (this) {
      LocationIdle() => LocationIdle(old),
      LocationLoading() => LocationLoading(old),
      LocationReady() => LocationReady(old),
      LocationFailed(:final failure) => LocationFailed(failure, old),
    };
  }
}

// Tidak ada pencarian yang berjalan.
class LocationIdle extends CurrentLocationState {
  const LocationIdle([super.last]);
}

// Posisi sedang dicari.
class LocationLoading extends CurrentLocationState {
  const LocationLoading(super.last);
}

// Pencarian terakhir berhasil.
class LocationReady extends CurrentLocationState {
  const LocationReady(LocatedFix super.last);
}

// Pencarian terakhir gagal.
class LocationFailed extends CurrentLocationState {
  const LocationFailed(this.failure, super.last);

  // Penyebab kegagalan.
  final LocationFailure failure;
}
