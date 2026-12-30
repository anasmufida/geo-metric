import 'dart:async';

import 'package:geo_metric/features/geotag/domain/models/new_photo.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_failure.dart';
import 'package:geo_metric/features/geotag/domain/models/photo_point.dart';
import 'package:geo_metric/features/geotag/domain/repositories/photo_repository.dart';

// Repository sungguhan dengan kegagalan dan penundaan yang bisa diatur.
class ControlledPhotoRepository implements PhotoRepository {
  ControlledPhotoRepository(this._real);

  final PhotoRepository _real;

  PhotoFailure? saveFailure;
  PhotoFailure? deleteFailure;
  PhotoFailure? readFailure;
  Completer<void>? saveGate;

  // Foto yang diminta disimpan, termasuk percobaan ulang.
  final attempts = <NewPhoto>[];

  @override
  Future<PhotoPoint> save(NewPhoto photo, PhotoImage image) async {
    attempts.add(photo);
    await saveGate?.future;
    if (saveFailure case final failure?) throw failure;
    return _real.save(photo, image);
  }

  @override
  Stream<List<PhotoPoint>> watchAll() => switch (readFailure) {
    final failure? => Stream.error(failure),
    null => _real.watchAll(),
  };

  @override
  Stream<PhotoPoint?> watchById(String id) => switch (readFailure) {
    final failure? => Stream.error(failure),
    null => _real.watchById(id),
  };

  @override
  Future<String?> locate(String fileName) => _real.locate(fileName);

  @override
  Future<void> rename(String id, String name) => _real.rename(id, name);

  @override
  Future<void> delete(String id) async {
    if (deleteFailure case final failure?) throw failure;
    await _real.delete(id);
  }

  @override
  Future<void> reconcile() => _real.reconcile();
}
