import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/parcel_dao.dart';
import '../../../../core/database/database_failure.dart';
import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/projection/tm3_zone.dart';
import '../../../geotag/domain/models/photo_method.dart';
import '../../domain/models/documentation_photo.dart';
import '../../domain/models/new_parcel.dart';
import '../../domain/models/parcel.dart';
import '../../domain/models/parcel_corner.dart';
import '../../domain/models/parcel_failure.dart';
import '../../domain/models/parcel_measurement.dart';
import '../../domain/models/parcel_method.dart';
import '../../domain/models/vertex_source.dart';

// Tulisan asal sudut di database.
const _manual = 'manual';
const _photo = 'photo';

// Mengubah bidang baru menjadi baris tabel.
ParcelRow parcelRow(NewParcel parcel, DateTime now) {
  final time = now.millisecondsSinceEpoch;
  return ParcelRow(
    id: parcel.id,
    name: parcel.name,
    method: parcel.method.code,
    epsg: parcel.measurement.zone.epsg,
    areaM2: parcel.measurement.area,
    perimeterM: parcel.measurement.perimeter,
    calcVersion: parcel.measurement.version,
    createdAt: time,
    updatedAt: time,
  );
}

// Memberi nomor urut pada setiap sudut.
List<ParcelVertexRow> vertexRows(NewParcel parcel) => [
  for (final (index, ParcelCorner(:position, :source))
      in parcel.corners.indexed)
    ParcelVertexRow(
      parcelId: parcel.id,
      sequence: index,
      latitude: position.latitude,
      longitude: position.longitude,
      sourceType: switch (source) {
        ManualSource() => _manual,
        PhotoSource() => _photo,
      },
      sourcePhotoId: switch (source) {
        ManualSource() => null,
        PhotoSource(:final photoId) => photoId,
      },
      sourceMethod: switch (source) {
        ManualSource() => null,
        PhotoSource(:final method) => method.code,
      },
      // Sudut manual tidak punya akurasi GPS, jadi kolomnya kosong.
      sourceAccuracyM: switch (source) {
        ManualSource() => null,
        PhotoSource(:final accuracy) => accuracy,
      },
      sourceCapturedAt: switch (source) {
        ManualSource() => null,
        PhotoSource(:final capturedAt) => capturedAt?.millisecondsSinceEpoch,
      },
    ),
];

// Menyusun relasi foto dokumentasi satu bidang.
List<ParcelPhotoRow> documentationRows(String parcelId, Set<String> photoIds) =>
    [
      for (final photoId in photoIds)
        ParcelPhotoRow(parcelId: parcelId, photoId: photoId),
    ];

// Mengambil bagian titik foto yang dibutuhkan sebagai dokumentasi.
DocumentationPhoto documentationPhoto(PhotoPointRow row) => DocumentationPhoto(
  // Cara yang tidak dikenal tidak ditebak.
  method: PhotoMethod.fromCode(row.method) ?? (throw ParcelFailure.damaged),
  photoId: row.id,
  number: row.number,
  name: row.name,
  position: GeographicCoordinate(
    latitude: row.latitude,
    longitude: row.longitude,
  ),
  accuracy: row.accuracyM,
  capturedAt: _utc(row.capturedAt),
  fileName: row.fileName,
);

// Mengubah baris tabel menjadi isi ringkas bidang.
ParcelSummary parcelSummary(ParcelRow row, int vertexCount) {
  final method = ParcelMethod.fromCode(row.method);
  final zone = Tm3Zone.values
      .where((zone) => zone.epsg == row.epsg)
      .firstOrNull;
  // Nilai yang tidak dikenal tidak ditebak.
  if (method == null || zone == null) throw ParcelFailure.damaged;
  return ParcelSummary(
    id: row.id,
    name: row.name,
    method: method,
    measurement: ParcelMeasurement(
      zone: zone,
      area: row.areaM2,
      perimeter: row.perimeterM,
      version: row.calcVersion,
    ),
    vertexCount: vertexCount,
    createdAt: _utc(row.createdAt),
    updatedAt: _utc(row.updatedAt),
  );
}

// Menyusun bidang dari baris gabungan. Urutannya sudah diatur SQL.
List<Parcel> parcelsFrom(List<ParcelVertexJoin> rows) {
  final groups = <String, List<ParcelVertexJoin>>{};
  for (final row in rows) {
    groups.putIfAbsent(row.parcels.id, () => []).add(row);
  }
  return [for (final group in groups.values) _parcel(group)];
}

// Menyusun satu bidang dan memeriksa kelengkapan sudutnya.
Parcel _parcel(List<ParcelVertexJoin> rows) {
  final corners = <ParcelCorner>[];
  for (final ParcelVertexJoin(:parcelVertices) in rows) {
    // Nomor yang melompat berarti ada sudut yang hilang.
    if (parcelVertices == null || parcelVertices.sequence != corners.length) {
      throw ParcelFailure.damaged;
    }
    corners.add(
      ParcelCorner(
        position: GeographicCoordinate(
          latitude: parcelVertices.latitude,
          longitude: parcelVertices.longitude,
        ),
        source: _source(parcelVertices),
      ),
    );
  }
  if (corners.length < 3) throw ParcelFailure.damaged;
  final summary = parcelSummary(rows.first.parcels, corners.length);
  // Bidang dari titik foto tidak mungkin punya sudut yang ditandai di peta.
  if (summary.method == ParcelMethod.photo &&
      corners.any((corner) => corner.source is ManualSource)) {
    throw ParcelFailure.damaged;
  }
  return Parcel(summary: summary, corners: corners);
}

// Membaca asal sudut. Rujukan kosong pada foto berarti fotonya sudah dihapus.
VertexSource _source(ParcelVertexRow row) => switch (row.sourceType) {
  _manual => const ManualSource(),
  _photo => PhotoSource(
    row.sourcePhotoId,
    method:
        PhotoMethod.fromCode(row.sourceMethod ?? '') ??
        (throw ParcelFailure.damaged),
    accuracy: row.sourceAccuracyM,
    capturedAt: switch (row.sourceCapturedAt) {
      final time? => _utc(time),
      null => null,
    },
  ),
  // Asal yang tidak dikenal tidak ditebak.
  _ => throw ParcelFailure.damaged,
};

// Waktu disimpan sebagai milidetik UTC.
DateTime _utc(int milliseconds) =>
    DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);

// Mengubah kesalahan apa pun menjadi alasan yang dikenal aplikasi.
ParcelFailure parcelFailure(Object error) => error is ParcelFailure
    ? error
    : switch (DatabaseFailure.from(error)) {
        DatabaseFailure.storageFull => ParcelFailure.storageFull,
        DatabaseFailure.busy => ParcelFailure.storageBusy,
        DatabaseFailure.corrupt => ParcelFailure.storageCorrupt,
        DatabaseFailure.newerVersion ||
        DatabaseFailure.migrationMissing => ParcelFailure.storageUnsupported,
        DatabaseFailure.constraint => ParcelFailure.damaged,
        DatabaseFailure.missingReference => ParcelFailure.sourceDeleted,
        DatabaseFailure.missingParent => ParcelFailure.notFound,
        DatabaseFailure.missingAttachment => ParcelFailure.documentationDeleted,
        DatabaseFailure.unavailable => ParcelFailure.storageUnavailable,
      };
