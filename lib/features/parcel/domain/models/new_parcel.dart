import '../../../../core/geospatial/models/geographic_coordinate.dart';
import 'draft_check.dart';
import 'parcel_corner.dart';
import 'parcel_failure.dart';
import 'parcel_measurement.dart';
import 'parcel_method.dart';
import 'vertex_source.dart';

// Bidang yang siap disimpan. Hanya bisa dibuat dari data yang sah.
class NewParcel {
  // Dibuat lewat factory di bawah.
  NewParcel._({
    required this.id,
    required this.name,
    required this.method,
    required this.measurement,
    required this.corners,
    required this.documentation,
  });

  // Memeriksa nama dan batas, lalu mengukur batas yang sama.
  factory NewParcel({
    required String id,
    required String name,
    required ParcelMethod method,
    required List<ParcelCorner> corners,
    // Identitas foto dokumentasi yang dipilih pengguna.
    Set<String> documentation = const {},
  }) {
    final snapshot = List<ParcelCorner>.unmodifiable(corners);
    _checkSources(method, snapshot);
    // Ukuran selalu dihitung dari sudut yang akan disimpan.
    final check = DraftCheck.of(_positions(snapshot));
    if (check is! DraftMeasured) throw ParcelFailure.invalidBoundary;
    return NewParcel._(
      id: id,
      name: checkName(name),
      method: method,
      measurement: ParcelMeasurement(
        zone: check.zone,
        area: check.area,
        perimeter: check.perimeter,
        version: ParcelMeasurement.currentVersion,
      ),
      corners: snapshot,
      documentation: Set.unmodifiable(documentation),
    );
  }

  // Bidang dari titik foto hanya berisi sudut dari foto. Gambar Manual boleh
  // memuat keduanya, karena sudutnya bisa ditempelkan ke foto.
  static void _checkSources(ParcelMethod method, List<ParcelCorner> corners) {
    final photoIds = <String>{};
    for (final ParcelCorner(:source) in corners) {
      final isAccepted = switch (source) {
        ManualSource() => method == ParcelMethod.manual,
        // Satu titik foto hanya boleh dipakai sekali di satu bidang.
        PhotoSource(:final photoId) => photoId != null && photoIds.add(photoId),
      };
      if (!isAccepted) throw ParcelFailure.invalidSource;
    }
  }

  // Mengambil letak semua sudut.
  static List<GeographicCoordinate> _positions(List<ParcelCorner> corners) =>
      List.unmodifiable([for (final corner in corners) corner.position]);

  // Merapikan nama. Nama kosong ditolak, nama yang sama diperbolehkan.
  static String checkName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ParcelFailure.emptyName;
    return trimmed;
  }

  // Identitas yang dipakai lagi saat penyimpanan diulang.
  final String id;

  // Nama tanpa spasi di tepi.
  final String name;

  // Cara bidang dibuat.
  final ParcelMethod method;

  // Ukuran batas di bawah.
  final ParcelMeasurement measurement;

  // Salinan sudut beserta asalnya, tidak bisa berubah.
  final List<ParcelCorner> corners;

  // Foto dokumentasi. Terpisah dari asal sudut di atas.
  final Set<String> documentation;

  // Letak semua sudut menurut urutan batas.
  late final List<GeographicCoordinate> vertices = _positions(corners);
}
