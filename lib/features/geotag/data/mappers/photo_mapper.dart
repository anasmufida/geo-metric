import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_failure.dart';
import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/models/geospatial_failure.dart';
import '../../../../core/geospatial/projection/tm3_zone.dart';
import '../../../../core/platform/photo_storage/photo_storage_failure.dart';
import '../../domain/models/aim_reading.dart';
import '../../domain/models/device_fix.dart';
import '../../domain/models/new_photo.dart';
import '../../domain/models/photo_failure.dart';
import '../../domain/models/photo_method.dart';
import '../../domain/models/photo_offset.dart';
import '../../domain/models/photo_point.dart';

// Tulisan hasil pemeriksaan mutu di database.
const _valid = 'valid';
const _warning = 'warning';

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
  final offset = photo.estimate?.offset;
  return PhotoPointRow(
    id: photo.id,
    number: number,
    // Nama awal, bisa diganti pengguna kapan saja.
    name: 'Titik foto $number',
    method: photo.method.code,
    latitude: photo.position.latitude,
    longitude: photo.position.longitude,
    accuracyM: photo.fix.accuracy,
    fixSource: photo.fix.source.code,
    fixedAt: photo.fix.measuredAt.millisecondsSinceEpoch,
    capturedAt: photo.capturedAt.millisecondsSinceEpoch,
    fileName: photoFileName(photo.id),
    widthPx: image.width,
    heightPx: image.height,
    createdAt: time,
    updatedAt: time,
    // Semua kolom berikut kosong untuk foto GPS langsung.
    deviceLatitude: offset?.device.latitude,
    deviceLongitude: offset?.device.longitude,
    lensHeightM: offset?.height,
    depressionDeg: offset?.depression,
    distanceM: offset?.distance,
    magneticHeadingDeg: offset?.magneticHeading,
    declinationDeg: offset?.declination,
    trueHeadingDeg: offset?.trueHeading,
    convergenceDeg: offset?.convergence,
    gridHeadingDeg: offset?.gridHeading,
    offsetEpsg: offset?.zone.epsg,
    compassQuality: offset?.quality.code,
    headingErrorDeg: offset?.headingError,
    aimedAt: offset?.aimedAt.millisecondsSinceEpoch,
    offsetStatus: switch (offset?.hasWarning) {
      null => null,
      false => _valid,
      true => _warning,
    },
    offsetVersion: offset?.version,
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
    offset: switch (method) {
      PhotoMethod.direct => null,
      PhotoMethod.offset => _offset(row),
    },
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

// Membaca catatan estimasi apa adanya. Letak objek tidak dihitung ulang.
PhotoOffset _offset(PhotoPointRow row) {
  if (row case PhotoPointRow(
    :final deviceLatitude?,
    :final deviceLongitude?,
    :final lensHeightM?,
    :final depressionDeg?,
    :final distanceM?,
    :final magneticHeadingDeg?,
    :final declinationDeg?,
    :final trueHeadingDeg?,
    :final convergenceDeg?,
    :final gridHeadingDeg?,
    :final offsetEpsg?,
    :final compassQuality?,
    :final aimedAt?,
    :final offsetStatus?,
    :final offsetVersion?,
  )) {
    final quality = CompassQuality.fromCode(compassQuality);
    final zone = Tm3Zone.values
        .where((zone) => zone.epsg == offsetEpsg)
        .firstOrNull;
    if (quality != null && zone != null) {
      try {
        return PhotoOffset(
          device: GeographicCoordinate(
            latitude: deviceLatitude,
            longitude: deviceLongitude,
          ),
          height: lensHeightM,
          depression: depressionDeg,
          distance: distanceM,
          magneticHeading: magneticHeadingDeg,
          declination: declinationDeg,
          trueHeading: trueHeadingDeg,
          convergence: convergenceDeg,
          gridHeading: gridHeadingDeg,
          zone: zone,
          quality: quality,
          headingError: row.headingErrorDeg,
          aimedAt: _utc(aimedAt),
          hasWarning: offsetStatus != _valid,
          version: offsetVersion,
        );
      } on GeospatialFailure {
        // Alasannya sama dengan catatan yang tidak lengkap.
      }
    }
  }
  throw PhotoFailure.damaged;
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
    DatabaseFailure.missingReference ||
    DatabaseFailure.missingParent ||
    DatabaseFailure.missingAttachment => PhotoFailure.damaged,
    DatabaseFailure.unavailable => PhotoFailure.storageUnavailable,
  },
};
