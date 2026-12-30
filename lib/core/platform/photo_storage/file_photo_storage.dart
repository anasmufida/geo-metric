import 'dart:io';
import 'dart:typed_data';

import 'photo_storage.dart';
import 'photo_storage_failure.dart';

// Penyimpanan foto di sistem berkas HP.
class FilePhotoStorage implements PhotoStorage {
  // Letak folder data aplikasi dikirim dari luar, supaya bisa dites.
  FilePhotoStorage(this._locateRoot);

  // Pencari folder data pribadi aplikasi.
  final Future<Directory> Function() _locateRoot;

  // Nama folder semua foto. Folder lain di dalamnya berada di disk yang sama.
  static const folderName = 'photos';

  // Nama buatan aplikasi: 32 huruf heksadesimal. Garis miring tidak lolos.
  static final _name = RegExp(r'^[0-9a-f]{32}\.jpg$');

  // Folder setiap tempat, dihitung dari folder foto.
  static String _folderOf(PhotoPlace place) => switch (place) {
    PhotoPlace.staged => '$folderName/staging',
    PhotoPlace.kept => folderName,
    PhotoPlace.trashed => '$folderName/trash',
  };

  // Menyusun lokasi berkas. Nama asing ditolak sebelum menyentuh disk.
  Future<File> _file(String name, PhotoPlace place) async {
    if (!_name.hasMatch(name)) throw PhotoStorageFailure.invalidName;
    final root = await _locateRoot();
    return File('${root.path}/${_folderOf(place)}/$name');
  }

  // Berkas ditulis utuh di folder sementara, bukan langsung di tempat akhir.
  @override
  Future<void> stage(String name, Uint8List bytes) => _guard(() async {
    final file = await _file(name, PhotoPlace.staged);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
    // Pastikan tidak ada bagian yang hilang.
    if (await file.length() != bytes.length) {
      throw PhotoStorageFailure.unavailable;
    }
  });

  @override
  Future<void> promote(String name) =>
      _move(name, PhotoPlace.staged, PhotoPlace.kept);

  @override
  Future<String?> locate(String name) => _guard(() async {
    final file = await _file(name, PhotoPlace.kept);
    return await file.exists() ? file.path : null;
  });

  @override
  Future<void> trash(String name) => _guard(() async {
    final file = await _file(name, PhotoPlace.kept);
    if (!await file.exists()) return;
    await _move(name, PhotoPlace.kept, PhotoPlace.trashed);
  });

  @override
  Future<void> restore(String name) => _guard(() async {
    final file = await _file(name, PhotoPlace.trashed);
    if (!await file.exists()) return;
    await _move(name, PhotoPlace.trashed, PhotoPlace.kept);
  });

  @override
  Future<void> remove(String name, PhotoPlace place) => _guard(() async {
    final file = await _file(name, place);
    if (await file.exists()) await file.delete();
  });

  // Ganti lokasi berkas. Di disk yang sama, ini satu langkah utuh.
  Future<void> _move(String name, PhotoPlace from, PhotoPlace to) =>
      _guard(() async {
        final source = await _file(name, from);
        final target = await _file(name, to);
        await target.parent.create(recursive: true);
        await source.rename(target.path);
      });

  @override
  Future<List<StoredPhoto>> list() => _guard(() async {
    final root = await _locateRoot();
    final found = <StoredPhoto>[];
    for (final place in PhotoPlace.values) {
      final folder = Directory('${root.path}/${_folderOf(place)}');
      if (!await folder.exists()) continue;
      await for (final entry in folder.list(followLinks: false)) {
        final name = entry.uri.pathSegments.last;
        // Berkas yang bukan buatan aplikasi tidak pernah disentuh.
        if (entry is! File || !_name.hasMatch(name)) continue;
        found.add((
          name: name,
          place: place,
          changedAt: (await entry.stat()).modified,
        ));
      }
    }
    return found;
  });

  // Mengubah galat sistem berkas menjadi penyebab yang dikenal aplikasi.
  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PhotoStorageFailure {
      rethrow;
    } on FileSystemException catch (error) {
      // Kode galat POSIX, sama di Android dan iOS kecuali batas kuota.
      throw switch (error.osError?.errorCode) {
        28 || 69 || 122 => PhotoStorageFailure.full,
        1 || 13 || 30 => PhotoStorageFailure.accessDenied,
        2 => PhotoStorageFailure.missing,
        _ => PhotoStorageFailure.unavailable,
      };
    } on Exception {
      throw PhotoStorageFailure.unavailable;
    }
  }
}
