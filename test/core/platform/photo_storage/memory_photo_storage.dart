import 'dart:typed_data';

import 'package:geo_metric/core/platform/photo_storage/photo_storage.dart';
import 'package:geo_metric/core/platform/photo_storage/photo_storage_failure.dart';

// Penyimpanan berkas di memori dengan kegagalan yang bisa diatur.
class MemoryPhotoStorage implements PhotoStorage {
  final files = <(String, PhotoPlace), ({Uint8List bytes, DateTime at})>{};

  // Langkah yang harus gagal beserta galatnya.
  final failures = <String, PhotoStorageFailure>{};
  final calls = <String>[];

  DateTime Function() clock = DateTime.now;

  void _step(String name) {
    calls.add(name);
    if (failures[name] case final failure?) throw failure;
  }

  Set<String> namesIn(PhotoPlace place) => {
    for (final (name, where) in files.keys)
      if (where == place) name,
  };

  void _move(String name, PhotoPlace from, PhotoPlace to) {
    final file = files.remove((name, from));
    if (file == null) throw PhotoStorageFailure.missing;
    files[(name, to)] = file;
  }

  @override
  Future<void> stage(String name, Uint8List bytes) async {
    // Berkas setengah jadi tetap tertinggal saat penulisan gagal.
    files[(name, PhotoPlace.staged)] = (bytes: bytes, at: clock());
    _step('stage');
  }

  @override
  Future<void> promote(String name) async {
    _step('promote');
    _move(name, PhotoPlace.staged, PhotoPlace.kept);
  }

  @override
  Future<String?> locate(String name) async {
    _step('locate');
    return files.containsKey((name, PhotoPlace.kept)) ? '/uji/$name' : null;
  }

  @override
  Future<void> trash(String name) async {
    _step('trash');
    if (files.containsKey((name, PhotoPlace.kept))) {
      _move(name, PhotoPlace.kept, PhotoPlace.trashed);
    }
  }

  @override
  Future<void> restore(String name) async {
    _step('restore');
    if (files.containsKey((name, PhotoPlace.trashed))) {
      _move(name, PhotoPlace.trashed, PhotoPlace.kept);
    }
  }

  @override
  Future<void> remove(String name, PhotoPlace place) async {
    _step('remove');
    files.remove((name, place));
  }

  @override
  Future<List<StoredPhoto>> list() async {
    _step('list');
    return [
      for (final MapEntry(key: (name, place), value: file) in files.entries)
        (name: name, place: place, changedAt: file.at),
    ];
  }
}
