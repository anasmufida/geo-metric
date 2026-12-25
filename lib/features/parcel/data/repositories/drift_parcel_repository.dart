import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/parcel_dao.dart';
import '../../domain/models/new_parcel.dart';
import '../../domain/models/parcel.dart';
import '../../domain/models/parcel_failure.dart';
import '../../domain/repositories/parcel_repository.dart';
import '../mappers/parcel_mapper.dart';

// Penyimpanan bidang di SQLite lewat Drift.
class DriftParcelRepository implements ParcelRepository {
  // Jam bisa diganti saat tes.
  DriftParcelRepository(AppDatabase database, {this._clock = DateTime.now})
    : _dao = ParcelDao(database);

  // Pelaksana perintah SQL.
  final ParcelDao _dao;

  // Pembaca waktu sekarang.
  final DateTime Function() _clock;

  // Baris disiapkan sebelum transaksi, supaya transaksinya singkat.
  @override
  Future<void> save(NewParcel parcel) => _guard(
    () => _dao.insertParcel(parcelRow(parcel, _clock()), vertexRows(parcel)),
  );

  @override
  Stream<List<ParcelSummary>> watchSummaries() => _watch(
    _dao.parcelSummaries().watch(),
    (rows) => [
      for (final row in rows) parcelSummary(row.parcels, row.vertexCount),
    ],
  );

  @override
  Stream<List<Parcel>> watchAll() =>
      _watch(_dao.parcelOutlines().watch(), parcelsFrom);

  @override
  Stream<Parcel?> watchById(String id) => _watch(
    _dao.parcelOutlineById(id).watch(),
    (rows) => parcelsFrom(rows).firstOrNull,
  );

  @override
  Future<void> rename(String id, String name) => _guard(() async {
    final changed = await _dao.renameParcelById(
      NewParcel.checkName(name),
      _clock().millisecondsSinceEpoch,
      id,
    );
    if (changed == 0) throw ParcelFailure.notFound;
  });

  // Bidang yang sudah tidak ada dianggap berhasil dihapus.
  @override
  Future<void> delete(String id) => _guard(() => _dao.deleteParcelById(id));

  // Menyamakan bentuk kegagalan sebelum keluar dari lapisan data.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      throw parcelFailure(error);
    }
  }

  // Mengubah baris menjadi model, dengan bentuk kegagalan yang sama.
  Stream<T> _watch<R, T>(Stream<List<R>> rows, T Function(List<R>) convert) =>
      rows
          .map(convert)
          .handleError((Object error) => throw parcelFailure(error));
}
