import '../../../../core/geospatial/models/geographic_coordinate.dart';
import 'device_fix.dart';
import 'photo_failure.dart';
import 'photo_method.dart';
import 'photo_offset.dart';

// Data satu jepretan yang dikunci saat tombol ditekan.
class NewPhoto {
  // Semua data wajib dikirim.
  NewPhoto({
    required this.id,
    required this.fix,
    required DateTime capturedAt,
    this.estimate,
  }) : capturedAt = capturedAt.toUtc();

  // Merapikan nama. Nama kosong ditolak, nama yang sama diperbolehkan.
  static String checkName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw PhotoFailure.emptyName;
    return trimmed;
  }

  // Identitas yang dipakai lagi saat penyimpanan diulang.
  final String id;

  // Posisi HP yang dikunci saat tombol ditekan.
  final DeviceFix fix;

  // Waktu perintah memotret dikirim, dalam UTC.
  final DateTime capturedAt;

  // Letak objek beserta cara menghitungnya. Null untuk posisi HP biasa.
  final ({GeographicCoordinate target, PhotoOffset offset})? estimate;

  // Asal koordinat.
  PhotoMethod get method =>
      estimate == null ? PhotoMethod.direct : PhotoMethod.offset;

  // Letak yang dicatat: objek untuk estimasi, HP untuk selain itu.
  GeographicCoordinate get position => estimate?.target ?? fix.position;
}

// Gambar akhir yang siap ditulis ke berkas.
class PhotoImage {
  // Semua data wajib dikirim.
  const PhotoImage({
    required this.bytes,
    required this.width,
    required this.height,
  });

  // Isi berkas JPEG.
  final List<int> bytes;

  // Ukuran gambar dalam piksel.
  final int width;
  final int height;
}
