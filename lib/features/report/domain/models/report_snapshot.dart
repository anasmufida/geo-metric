import '../../../../core/geospatial/geometry/simple_polygon.dart';
import '../../../../core/geospatial/measurement/polygon_area.dart';
import '../../../../core/geospatial/measurement/polygon_perimeter.dart';
import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/models/geospatial_failure.dart';
import '../../../../core/geospatial/models/projected_coordinate.dart';
import '../../../../core/geospatial/projection/tm3_transformer.dart';
import '../../../parcel/domain/models/parcel.dart';
import '../../../parcel/domain/models/parcel_measurement.dart';
import '../../../parcel/domain/models/parcel_method.dart';
import '../../../parcel/domain/models/vertex_source.dart';
import 'report_center.dart';
import 'report_failure.dart';
import 'report_photo.dart';

// Hal yang perlu diketahui pembaca laporan.
enum ReportWarning {
  // Titik berat berada di luar bidang, jadi QR memakai titik pengganti.
  centroidOutside,
  // Ada titik foto asal yang sudah dihapus.
  sourceDeleted,
  // Ada sudut dari foto yang akurasinya tidak tercatat.
  accuracyUnknown,
  // Ada sudut yang letaknya estimasi objek, bukan hasil GPS.
  estimateUsed,
  // Ada berkas foto dokumentasi yang tidak bisa ditampilkan.
  photoUnavailable,
}

// Satu sudut di laporan.
class ReportVertex {
  // Semua data wajib dikirim.
  const ReportVertex({
    required this.number,
    required this.position,
    required this.projected,
    required this.source,
    required this.sideLength,
  });

  // Nomor urut, dimulai dari 1.
  final int number;

  // Letak WGS84 yang tersimpan.
  final GeographicCoordinate position;

  // Letak di zona TM-3 milik bidang.
  final ProjectedCoordinate projected;

  // Asal letaknya, beserta akurasi yang disalin saat sudut dibuat.
  final VertexSource source;

  // Jarak ke sudut berikutnya dalam meter. Sudut terakhir ke sudut pertama.
  final double sideLength;
}

// Isi laporan yang sudah dibekukan. Layar, PDF, KMZ, dan QR hanya membaca ini.
class ReportSnapshot {
  // Dibuat lewat factory di bawah.
  ReportSnapshot._({
    required this.name,
    required this.method,
    required this.measurement,
    required this.createdAt,
    required this.updatedAt,
    required this.generatedAt,
    required this.vertices,
    required this.center,
    required List<ReportPhoto> photos,
  }) : photos = List.unmodifiable(photos);

  // Memeriksa data tersimpan, lalu menyusun semua angka turunannya sekali.
  factory ReportSnapshot.of({
    required Parcel parcel,
    required List<ReportPhoto> photos,
    required DateTime generatedAt,
  }) {
    final summary = parcel.summary;
    final measurement = summary.measurement;
    // Rumus lain bisa memberi panjang sisi yang tidak cocok dengan ukurannya.
    if (!measurement.isCurrent) throw ReportFailure.unsupportedVersion;
    final polygon = _polygon(parcel);
    final sides = sideLengths(polygon);
    _checkMeasurement(polygon, sides, measurement);
    return ReportSnapshot._(
      name: summary.name,
      method: summary.method,
      measurement: measurement,
      createdAt: summary.createdAt,
      updatedAt: summary.updatedAt,
      generatedAt: generatedAt.toUtc(),
      vertices: List.unmodifiable([
        for (final (index, corner) in parcel.corners.indexed)
          ReportVertex(
            number: index + 1,
            position: corner.position,
            projected: polygon.vertices[index],
            source: corner.source,
            sideLength: sides[index],
          ),
      ]),
      center: ReportCenter.of(polygon),
      photos: photos,
    );
  }

  // Pergeseran batas yang masih dianggap pembulatan komputer, dalam meter.
  static const measurementTolerance = 0.001;

  // Memakai zona yang tersimpan, bukan memilih zona baru.
  static SimplePolygon _polygon(Parcel parcel) {
    final zone = parcel.summary.measurement.zone;
    try {
      final check = SimplePolygon.check([
        for (final position in parcel.vertices)
          Tm3Transformer.project(position, zone),
      ]);
      if (check case ValidPolygon(
        :final polygon,
      ) when polygon.vertices.length == parcel.vertices.length) {
        return polygon;
      }
    } on GeospatialFailure {
      // Letaknya tidak bisa diubah ke zona itu.
    }
    throw ReportFailure.invalidGeometry;
  }

  // Ukuran yang tidak cocok dilaporkan, bukan diganti diam-diam.
  static void _checkMeasurement(
    SimplePolygon polygon,
    List<double> sides,
    ParcelMeasurement measurement,
  ) {
    final perimeter = sides.reduce((total, side) => total + side);
    final area = polygonArea(polygon);
    // Batas yang bergeser sejauh toleransi mengubah luas sebesar
    // keliling dikali toleransi.
    if ((perimeter - measurement.perimeter).abs() > measurementTolerance ||
        (area - measurement.area).abs() > perimeter * measurementTolerance) {
      throw ReportFailure.measurementMismatch;
    }
  }

  // Nama bidang saat laporan dibuat.
  final String name;

  // Cara bidang dibuat.
  final ParcelMethod method;

  // Ukuran yang tersimpan bersama bidang.
  final ParcelMeasurement measurement;

  // Waktu bidang disimpan, dalam UTC.
  final DateTime createdAt;

  // Waktu nama terakhir diubah, dalam UTC.
  final DateTime updatedAt;

  // Waktu laporan ini dibekukan, dalam UTC.
  final DateTime generatedAt;

  // Sudut menurut urutan batas, tanpa sudut penutup.
  final List<ReportVertex> vertices;

  // Titik pusat dan titik navigasi.
  final ReportCenter center;

  // Foto dokumentasi yang ikut di laporan ini.
  final List<ReportPhoto> photos;

  // Sudut yang letaknya disalin dari foto.
  late final List<PhotoSource> photoSources = List.unmodifiable([
    for (final vertex in vertices)
      if (vertex.source case final PhotoSource source) source,
  ]);

  // Sudut yang letaknya posisi HP. Hanya ini yang punya akurasi GPS.
  late final List<PhotoSource> directSources = List.unmodifiable(
    photoSources.where((source) => !source.isEstimate),
  );

  // Banyaknya sudut yang letaknya estimasi objek.
  int get estimateCount => photoSources.length - directSources.length;

  // Rata-rata akurasi foto asal dalam meter. Null jika ada yang tidak
  // diketahui, supaya rata-ratanya tidak tampak mewakili semua titik.
  late final double? meanAccuracy = () {
    final known = [for (final source in directSources) ?source.accuracy];
    if (known.isEmpty || known.length != directSources.length) return null;
    return known.reduce((total, value) => total + value) / known.length;
  }();

  // Hal yang perlu diberitahukan, menurut urutan di atas.
  late final Set<ReportWarning> warnings = Set.unmodifiable({
    if (!center.isCentroidInside) ReportWarning.centroidOutside,
    if (photoSources.any((source) => source.isDeleted))
      ReportWarning.sourceDeleted,
    if (directSources.any((source) => source.accuracy == null))
      ReportWarning.accuracyUnknown,
    if (estimateCount > 0) ReportWarning.estimateUsed,
    if (photos.any((photo) => !photo.isAvailable))
      ReportWarning.photoUnavailable,
  });

  // Laporan yang sama dengan daftar foto lain. Batas dan ukurannya tetap.
  ReportSnapshot withPhotos(List<ReportPhoto> photos) => ReportSnapshot._(
    name: name,
    method: method,
    measurement: measurement,
    createdAt: createdAt,
    updatedAt: updatedAt,
    generatedAt: generatedAt,
    vertices: vertices,
    center: center,
    photos: photos,
  );
}
