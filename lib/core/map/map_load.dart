import 'tile_failure.dart';

// Tahap pemuatan peta.
enum MapLoadStatus {
  // Belum ada tile yang tampil.
  loading,
  // Tile tampil tanpa kegagalan.
  ready,
  // Sebagian tile tampil, sebagian gagal.
  partial,
  // Tidak ada satu pun tile yang tampil.
  failed,
}

// Hasil pemuatan peta, dibaca halaman untuk memilih pesan.
class MapLoad {
  // Tahap wajib dikirim.
  const MapLoad(this.status, {this.failure});

  // Tahap pemuatan sekarang.
  final MapLoadStatus status;

  // Penyebab kegagalan pertama. Null jika tidak ada galat.
  final TileFailure? failure;

  // Pemuatan bisa diulang setelah ada yang gagal.
  bool get canRetry =>
      status == MapLoadStatus.partial || status == MapLoadStatus.failed;

  // Pesan untuk pengguna. Null jika peta tampil lengkap.
  String? get message => switch (status) {
    MapLoadStatus.loading => 'Memuat peta',
    MapLoadStatus.partial => 'Sebagian peta gagal dimuat. $_advice',
    MapLoadStatus.failed => 'Peta gagal dimuat. $_advice',
    MapLoadStatus.ready => null,
  };

  // Saran sesuai penyebab, supaya tidak semua disebut masalah internet.
  String get _advice => switch (failure) {
    TileFailure.network => 'Periksa internet, lalu coba lagi',
    TileFailure.unauthorized => 'Kunci Esri salah atau kedaluwarsa',
    TileFailure.forbidden => 'Penyedia peta menolak akses',
    TileFailure.rateLimited => 'Permintaan terlalu banyak, coba lagi nanti',
    TileFailure.server => 'Server peta bermasalah, coba lagi nanti',
    TileFailure.unknown => 'Coba lagi',
    // Tanpa galat berarti server belum menjawab sampai batas waktu.
    TileFailure.timeout || null => 'Server terlalu lama menjawab, coba lagi',
  };
}
