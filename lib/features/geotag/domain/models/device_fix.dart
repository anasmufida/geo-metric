import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/models/geospatial_failure.dart';

// Cara posisi diminta dari HP.
enum FixSource {
  // Dikirim terus-menerus selama kamera terbuka.
  stream('stream'),
  // Diminta sekali karena kiriman terakhir mulai lama.
  single('single');

  // Kode wajib dikirim.
  const FixSource(this.code);

  // Tulisan yang disimpan.
  final String code;

  // Mencari cara dari kode yang disimpan. Null jika belum dikenal.
  static FixSource? fromCode(String code) =>
      values.where((source) => source.code == code).firstOrNull;
}

// Satu posisi HP yang boleh dipakai untuk foto.
class DeviceFix {
  // Dibuat lewat tryParse, supaya angkanya pasti sah.
  const DeviceFix._({
    required this.position,
    required this.accuracy,
    required this.measuredAt,
    required this.receivedAt,
    required this.source,
  });

  // Posisi yang lebih tua dari ini tidak dipakai untuk foto.
  // Berjalan kaki 5 detik sekitar 7 meter, mendekati ketelitian GPS HP.
  // Keputusan implementasi sementara.
  static const freshFor = Duration(seconds: 5);

  // Di atas angka ini foto tetap boleh diambil, tetapi pengguna diperingatkan.
  // Keputusan implementasi sementara, bukan standar survei.
  static const warnAbove = 20.0;

  // Memeriksa angka dari HP. Null jika tidak boleh dipakai.
  static DeviceFix? tryParse({
    required double latitude,
    required double longitude,
    required double? accuracy,
    required DateTime measuredAt,
    required DateTime receivedAt,
    required FixSource source,
  }) {
    // Tanpa akurasi, mutu titik tidak bisa dijelaskan kepada siapa pun.
    if (accuracy == null || !accuracy.isFinite || accuracy < 0) return null;
    // Tepat 0,0 adalah tanda posisi kosong, bukan hasil ukur di Indonesia.
    if (latitude == 0 && longitude == 0) return null;
    try {
      return DeviceFix._(
        position: GeographicCoordinate(
          latitude: latitude,
          longitude: longitude,
        ),
        accuracy: accuracy,
        measuredAt: measuredAt.toUtc(),
        receivedAt: receivedAt.toUtc(),
        source: source,
      );
    } on GeospatialFailure {
      return null;
    }
  }

  // Letak HP dalam WGS84, tanpa pembulatan.
  final GeographicCoordinate position;

  // Perkiraan ketidakpastian mendatar dalam meter.
  final double accuracy;

  // Waktu posisi diukur menurut HP, dalam UTC.
  final DateTime measuredAt;

  // Waktu posisi sampai di aplikasi, dalam UTC.
  final DateTime receivedAt;

  // Cara posisi diminta.
  final FixSource source;

  // Umur posisi. Dipilih yang terbesar, supaya posisi simpanan tetap ketahuan.
  Duration ageAt(DateTime now) {
    final sinceMeasured = now.difference(measuredAt);
    final sinceReceived = now.difference(receivedAt);
    return sinceMeasured > sinceReceived ? sinceMeasured : sinceReceived;
  }

  // Tanda posisi masih cukup baru untuk dicatat.
  bool isFreshAt(DateTime now) => ageAt(now) <= freshFor;

  // Tanda akurasinya perlu diperingatkan.
  bool get isWeak => accuracy > warnAbove;
}
