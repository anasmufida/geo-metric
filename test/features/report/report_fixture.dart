import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:geo_metric/core/geospatial/geometry/simple_polygon.dart';
import 'package:geo_metric/core/geospatial/measurement/polygon_area.dart';
import 'package:geo_metric/core/geospatial/measurement/polygon_perimeter.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_transformer.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';
import 'package:geo_metric/core/platform/export_storage/export_storage.dart';
import 'package:geo_metric/core/platform/file_handoff/file_handoff.dart';
import 'package:geo_metric/core/platform/photo_image/photo_resizer.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_method.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_corner.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_measurement.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_method.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';
import 'package:geo_metric/features/report/domain/models/export_batch.dart';
import 'package:geo_metric/features/report/domain/models/report_photo.dart';
import 'package:geo_metric/features/report/domain/models/report_snapshot.dart';
import 'package:geo_metric/features/report/domain/repositories/report_repository.dart';

import '../../core/geospatial/shapes.dart';
import '../geotag/sample_photos.dart';
import '../parcel/grid_fixture.dart';

// Waktu laporan contoh.
final reportTime = DateTime.utc(2026, 12, 30, 3);

// Bidang tersimpan buatan dengan bentuk dalam meter grid.
Parcel savedParcel(
  List<(double, double)> shape, {
  String name = 'Kebun Sleman',
  ParcelMethod method = ParcelMethod.manual,
  // Asal sudut menurut nomor urutnya dari nol.
  Map<int, VertexSource> sources = const {},
  String version = ParcelMeasurement.currentVersion,
  double areaError = 0,
  double perimeterError = 0,
}) {
  final positions = [for (final (east, north) in shape) grid(east, north)];
  final check = SimplePolygon.check([
    for (final position in positions)
      Tm3Transformer.project(position, Tm3Zone.zone49_1),
  ]);
  // Bentuk yang tidak sah tetap bisa dibuat untuk menguji penolakannya.
  final polygon = check is ValidPolygon ? check.polygon : null;
  return Parcel(
    summary: ParcelSummary(
      id: 'a',
      name: name,
      method: method,
      measurement: ParcelMeasurement(
        zone: Tm3Zone.zone49_1,
        area: (polygon == null ? 1 : polygonArea(polygon)) + areaError,
        perimeter:
            (polygon == null ? 1 : polygonPerimeter(polygon)) + perimeterError,
        version: version,
      ),
      vertexCount: shape.length,
      createdAt: sampleTime,
      updatedAt: sampleTime,
    ),
    corners: [
      for (final (index, position) in positions.indexed)
        ParcelCorner(
          position: position,
          source: sources[index] ?? const ManualSource(),
        ),
    ],
  );
}

// Laporan beku dari bentuk di atas.
ReportSnapshot reportOf(
  List<(double, double)> shape, {
  String name = 'Kebun Sleman',
  Map<int, VertexSource> sources = const {},
  List<ReportPhoto> photos = const [],
}) => ReportSnapshot.of(
  parcel: savedParcel(shape, name: name, sources: sources),
  photos: photos,
  generatedAt: reportTime,
);

// Laporan persegi panjang 120 kali 80 meter.
ReportSnapshot rectangleReport({
  String name = 'Kebun Sleman',
  List<ReportPhoto> photos = const [],
}) => reportOf(rectangle, name: name, photos: photos);

// Foto dokumentasi buatan.
ReportPhoto reportPhoto(
  int number, {
  String? name,
  ReportPhotoState state = ReportPhotoState.available,
  PhotoMethod method = PhotoMethod.direct,
}) => ReportPhoto(
  name: name ?? 'Titik foto $number',
  position: grid(10.0 + number, 20),
  method: method,
  accuracy: 3.4,
  capturedAt: sampleTime.add(Duration(minutes: number)),
  fileName: '${photoId(number)}.jpg',
  state: state,
);

// Bentuk tertutup dengan banyak sudut di sekeliling elips.
List<(double, double)> manyCorners(int count) {
  final points = <(double, double)>[];
  for (var i = 0; i < count; i++) {
    final direction = Offset.fromDirection(6.283185307179586 * i / count);
    points.add((300 + direction.dx * 300, 200 + direction.dy * 200));
  }
  return points;
}

// Huruf Poppins asli dari folder proyek.
Future<ByteData> loadProjectAsset(String name) async =>
    ByteData.sublistView(File(name).readAsBytesSync());

// Kesamaan letak sampai ketelitian penuh.
bool samePlace(GeographicCoordinate a, GeographicCoordinate b) =>
    a.latitude == b.latitude && a.longitude == b.longitude;

// Pengecil foto yang mengembalikan isi berkas tertentu.
class FakePhotoResizer implements PhotoResizer {
  // Gambar yang dikembalikan.
  Uint8List image = Uint8List.fromList([1, 2, 3]);

  // Lokasi yang dianggap rusak.
  final broken = <String>{};
  final calls = <String>[];

  // Dijalankan setiap kali satu foto diminta.
  void Function()? onCall;

  @override
  Future<Uint8List> resize(String path) async {
    calls.add(path);
    onCall?.call();
    if (broken.contains(path)) throw const ResizeFailure();
    return image;
  }
}

// Penyimpanan ekspor di memori.
class MemoryExportStorage implements ExportStorage {
  final batches = <List<ExportFile>>[];
  final discarded = <List<String>>[];
  ExportStorageFailure? failure;

  // Dijalankan setelah berkas ditulis.
  void Function()? onWrite;

  @override
  Future<List<String>> write(List<ExportFile> files) async {
    if (failure case final failure?) throw failure;
    batches.add(files);
    onWrite?.call();
    return [for (final file in files) '/uji/exports/1/${file.name}'];
  }

  @override
  Future<void> discard(List<String> paths) async => discarded.add(paths);
}

// Tampilan sistem tiruan untuk berbagi dan menyimpan.
class FakeFileHandoff implements FileHandoff {
  ShareOutcome outcome = ShareOutcome.handedOver;

  // Jumlah berkas yang dianggap tersimpan. Null berarti semuanya.
  int? saved;
  bool isBroken = false;
  Completer<void>? gate;
  final shared = <List<String>>[];
  final stored = <List<String>>[];
  Rect? origin;

  @override
  Future<ShareOutcome> share(List<String> paths, {Rect? origin}) async {
    shared.add(paths);
    this.origin = origin;
    await gate?.future;
    if (isBroken) throw const HandoffFailure();
    return outcome;
  }

  @override
  Future<int> save(List<String> paths) async {
    stored.add(paths);
    await gate?.future;
    if (isBroken) throw const HandoffFailure();
    return saved ?? paths.length;
  }
}

// Penyusun laporan tiruan yang bisa ditahan dan dibuat gagal.
class FakeReportRepository implements ReportRepository {
  FakeReportRepository(this.report);

  ReportSnapshot report;
  Object? prepareFailure;
  Object? exportFailure;
  Completer<void>? prepareGate;
  Completer<void>? exportGate;
  int skippedPhotos = 0;
  var prepared = 0;
  final exports =
      <({ReportSnapshot report, ExportChoice choice, bool includesPhotos})>[];
  final cancellations = <ExportCancellation>[];

  @override
  Future<ReportSnapshot> prepare(String parcelId) async {
    prepared++;
    await prepareGate?.future;
    if (prepareFailure case final failure?) throw failure;
    return report;
  }

  @override
  Future<ExportBatch> export(
    ReportSnapshot report,
    ExportChoice choice, {
    required bool includesPhotos,
    required ExportCancellation cancellation,
    required void Function(ExportStage stage) onStage,
  }) async {
    exports.add((
      report: report,
      choice: choice,
      includesPhotos: includesPhotos,
    ));
    cancellations.add(cancellation);
    onStage(ExportStage.generating);
    if (exportGate case final gate?) {
      await Future.any([gate.future, cancellation.requested]);
    }
    cancellation.check();
    if (exportFailure case final failure?) throw failure;
    return ExportBatch(
      paths: [
        if (choice.hasPdf) '/uji/exports/1/Kebun Sleman 2026-12-30.pdf',
        if (choice.hasKmz) '/uji/exports/1/Kebun Sleman 2026-12-30.kmz',
      ],
      skippedPhotos: skippedPhotos,
    );
  }
}
