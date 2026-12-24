import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_failure.dart';
import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/platform/photo_storage/photo_storage_failure.dart';
import '../../domain/models/device_fix.dart';
import '../../domain/models/new_photo.dart';
import '../../domain/models/photo_failure.dart';
import '../../domain/models/photo_method.dart';
import '../../domain/models/photo_point.dart';

// Nama berkas mengikuti identitas, jadi tidak berubah saat nama diganti.
String photoFileName(String id) => '$id.jpg';

// Mengubah foto baru menjadi baris tabel.
PhotoPointRow photoRow(
  NewPhoto photo,
  PhotoImage image, {
  required int number,
  required DateTime now,
}) {
  final time = now.millisecondsSinceEpoch;
  return PhotoPointRow(
    id: photo.id,
    number: number,
    // Nama awal, bisa diganti pengguna kapan saja.
    name: 'Titik foto $number',
    method: photo.method.code,
    latitude: photo.fix.position.latitude,
    longitude: photo.fix.position.longitude,
    accuracyM: photo.fix.accuracy,
    fixSource: photo.fix.source.code,
    fixedAt: photo.fix.measuredAt.millisecondsSinceEpoch,
    capturedAt: photo.capturedAt.millisecondsSinceEpoch,
    fileName: photoFileName(photo.id),
    widthPx: image.width,
    heightPx: image.height,
    createdAt: time,
    updatedAt: time,
  );
}

// Mengubah baris tabel menjadi titik foto.
PhotoPoint photoPoint(PhotoPointRow row) {
  final method = PhotoMethod.fromCode(row.method);
  final source = FixSource.fromCode(row.fixSource);
  // Nilai yang tidak dikenal tidak ditebak.
  if (method == null || source == null) throw PhotoFailure.damaged;
  return PhotoPoint(
    id: row.id,
    number: row.number,
    name: row.name,
    method: method,
    position: GeographicCoordinate(
      latitude: row.latitude,
      longitude: row.longitude,
    ),
    accuracy: row.accuracyM,
    fixSource: source,
    fixedAt: _utc(row.fixedAt),
    capturedAt: _utc(row.capturedAt),
    fileName: row.fileName,
    width: row.widthPx,
    height: row.heightPx,
    createdAt: _utc(row.createdAt),
    updatedAt: _utc(row.updatedAt),
  );
}

// Waktu disimpan sebagai milidetik UTC.
DateTime _utc(int milliseconds) =>
    DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);

// Mengubah kesalahan apa pun menjadi alasan yang dikenal aplikasi.
PhotoFailure photoFailure(Object error) => switch (error) {
  PhotoFailure() => error,
  PhotoStorageFailure.full => PhotoFailure.storageFull,
  PhotoStorageFailure() => PhotoFailure.storageUnavailable,
  _ => switch (DatabaseFailure.from(error)) {
    DatabaseFailure.storageFull => PhotoFailure.storageFull,
    DatabaseFailure.busy => PhotoFailure.storageBusy,
    DatabaseFailure.corrupt => PhotoFailure.storageCorrupt,
    DatabaseFailure.newerVersion ||
    DatabaseFailure.migrationMissing => PhotoFailure.storageUnsupported,
    DatabaseFailure.constraint ||
    DatabaseFailure.missingReference => PhotoFailure.damaged,
    DatabaseFailure.unavailable => PhotoFailure.storageUnavailable,
  },
};
