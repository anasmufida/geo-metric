import 'dart:async';

import 'package:geo_metric/features/parcel/domain/models/documentation_photo.dart';
import 'package:geo_metric/features/parcel/domain/models/new_parcel.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_failure.dart';
import 'package:geo_metric/features/parcel/domain/repositories/parcel_repository.dart';

// Penyimpanan sungguhan yang bisa ditahan atau dibuat gagal.
class ControlledParcelRepository implements ParcelRepository {
  ControlledParcelRepository(this._real);

  final ParcelRepository _real;

  // Jika diisi, setiap perubahan menunggu sampai diselesaikan.
  Completer<void>? gate;

  // Jika diisi, setiap perubahan gagal dengan alasan ini.
  ParcelFailure? failure;

  // Jika diisi, setiap pembacaan gagal dengan alasan ini.
  ParcelFailure? readFailure;

  // Catatan perubahan yang diminta halaman.
  final calls = <String>[];

  Future<void> _change(String call, Future<void> Function() action) async {
    calls.add(call);
    await gate?.future;
    if (failure case final failure?) throw failure;
    await action();
  }

  Stream<T> _read<T>(Stream<T> Function() action) =>
      readFailure == null ? action() : Stream.error(readFailure!);

  @override
  Future<void> save(NewParcel parcel) =>
      _change('save ${parcel.id}', () => _real.save(parcel));

  @override
  Future<void> rename(String id, String name) =>
      _change('rename', () => _real.rename(id, name));

  @override
  Future<void> delete(String id) => _change('delete', () => _real.delete(id));

  @override
  Stream<List<ParcelSummary>> watchSummaries() => _read(_real.watchSummaries);

  @override
  Stream<List<Parcel>> watchAll() => _read(_real.watchAll);

  @override
  Stream<Parcel?> watchById(String id) => _read(() => _real.watchById(id));

  // Jika diisi, hanya pembacaan foto dokumentasi yang gagal.
  ParcelFailure? documentationFailure;

  @override
  Stream<List<DocumentationPhoto>> watchDocumentation(String parcelId) =>
      switch (documentationFailure) {
        final failure? => Stream.error(failure),
        null => _read(() => _real.watchDocumentation(parcelId)),
      };

  @override
  Future<ParcelRecord?> read(String id) async {
    calls.add('read');
    if (readFailure case final failure?) throw failure;
    return _real.read(id);
  }

  @override
  Future<void> addDocumentation(String parcelId, Set<String> photoIds) =>
      _change('add', () => _real.addDocumentation(parcelId, photoIds));

  @override
  Future<void> removeDocumentation(String parcelId, String photoId) =>
      _change('remove', () => _real.removeDocumentation(parcelId, photoId));
}
