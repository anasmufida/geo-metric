import 'dart:typed_data';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/photo_dao.dart';
import '../../../../core/platform/photo_storage/photo_storage.dart';
import '../../domain/models/new_photo.dart';
import '../../domain/models/photo_failure.dart';
import '../../domain/models/photo_point.dart';
import '../../domain/repositories/photo_repository.dart';
import '../mappers/photo_mapper.dart';

// Penyimpanan titik foto: berkas di folder aplikasi, datanya di SQLite.
// SQLite tidak bisa membatalkan perubahan berkas, jadi urutannya diatur di sini.
class StoredPhotoRepository implements PhotoRepository {
  // Jam bisa diganti saat tes.
  StoredPhotoRepository(
    AppDatabase database,
    this._storage, {
    this._clock = DateTime.now,
  }) : _dao = PhotoDao(database);

  // Sisa berkas yang lebih muda dari ini belum dianggap terputus.
  static const leftoverAge = Duration(days: 1);

  // Pelaksana perintah SQL.
  final PhotoDao _dao;

  // Penyimpan berkas.
  final PhotoStorage _storage;

  // Pembaca waktu sekarang.
  final DateTime Function() _clock;

  // Berkas yang sedang disimpan atau dihapus, tidak boleh dirapikan.
  final _busy = <String>{};

  // Berkas lebih dulu, data belakangan. Data tidak pernah menunjuk berkas
  // yang belum selesai ditulis.
  @override
  Future<PhotoPoint> save(NewPhoto photo, PhotoImage image) {
    final name = photoFileName(photo.id);
    return _exclusive(name, () async {
      // Percobaan ulang setelah berhasil tidak membuat titik kedua.
      if (await _read(photo.id) case final saved?) return saved;
      try {
        await _storage.stage(name, Uint8List.fromList(image.bytes));
        await _storage.promote(name);
      } catch (_) {
        await _quietly(() => _storage.remove(name, PhotoPlace.staged));
        rethrow;
      }
      try {
        await _dao.insertPhoto(
          (number) => photoRow(photo, image, number: number, now: _clock()),
        );
      } catch (_) {
        // Hapus berkas hanya jika datanya dipastikan tidak ada.
        // Jika database tidak bisa ditanya, perapian yang memutuskan nanti.
        await _quietly(() async {
          if (!await _hasData(photo.id)) {
            await _storage.remove(name, PhotoPlace.kept);
          }
        });
        rethrow;
      }
      // Baca ulang keduanya sebelum menyatakan berhasil.
      final saved = await _read(photo.id);
      if (saved == null || await _storage.locate(name) == null) {
        throw PhotoFailure.storageUnavailable;
      }
      return saved;
    });
  }

  @override
  Stream<List<PhotoPoint>> watchAll() => _watch(
    _dao.allPhotoPoints().watch(),
    (rows) => [for (final row in rows) photoPoint(row)],
  );

  @override
  Stream<PhotoPoint?> watchById(String id) => _watch(
    _dao.photoPointById(id).watch(),
    (rows) => rows.map(photoPoint).firstOrNull,
  );

  @override
  Future<String?> locate(String fileName) =>
      _guard(() => _storage.locate(fileName));

  @override
  Future<void> rename(String id, String name) => _guard(() async {
    final changed = await _dao.renamePhotoById(
      NewPhoto.checkName(name),
      _clock().millisecondsSinceEpoch,
      id,
    );
    if (changed == 0) throw PhotoFailure.notFound;
  });

  // Berkas dipindahkan dulu, sehingga masih bisa dikembalikan.
  @override
  Future<void> delete(String id) {
    final name = photoFileName(id);
    return _exclusive(name, () async {
      // Titik yang sudah tidak ada dianggap berhasil dihapus.
      if (!await _hasData(id)) return;
      await _storage.trash(name);
      try {
        await _dao.deletePhotoById(id);
      } catch (_) {
        // Kembalikan berkas jika datanya masih ada.
        await _quietly(() async {
          if (await _hasData(id)) await _storage.restore(name);
        });
        rethrow;
      }
      // Gagal di sini tidak membatalkan apa pun. Sisanya dirapikan nanti.
      await _quietly(() => _storage.remove(name, PhotoPlace.trashed));
    });
  }

  // Mencocokkan berkas dengan data setelah aplikasi berhenti mendadak.
  @override
  Future<void> reconcile() => _guard(() async {
    // Baca database dulu. Jika gagal, tidak ada berkas yang disentuh.
    final known = (await _dao.photoFileNames().get()).toSet();
    final oldest = _clock().subtract(leftoverAge);
    for (final file in await _storage.list()) {
      if (_busy.contains(file.name)) continue;
      final hasData = known.contains(file.name);
      final isOld = file.changedAt.isBefore(oldest);
      await _quietly(
        () => switch (file.place) {
          // Penghapusan terputus sebelum datanya hilang: kembalikan.
          PhotoPlace.trashed when hasData => _storage.restore(file.name),
          // Datanya sudah hilang: selesaikan penghapusan.
          PhotoPlace.trashed => _storage.remove(file.name, file.place),
          // Penyimpanan yang terputus tidak pernah dilaporkan berhasil.
          PhotoPlace.staged when isOld => _storage.remove(
            file.name,
            file.place,
          ),
          // Database kosong bisa berarti database diganti, bukan foto sisa.
          PhotoPlace.kept when !hasData && isOld && known.isNotEmpty =>
            _storage.remove(file.name, file.place),
          _ => Future<void>.value(),
        },
      );
    }
  });

  // Membaca satu titik langsung dari database.
  Future<PhotoPoint?> _read(String id) async {
    final row = await _dao.photoPointById(id).getSingleOrNull();
    return row == null ? null : photoPoint(row);
  }

  // Memeriksa keberadaan data, walaupun isinya rusak.
  Future<bool> _hasData(String id) async =>
      await _dao.photoPointById(id).getSingleOrNull() != null;

  // Satu berkas hanya dikerjakan satu tindakan dalam satu waktu.
  Future<T> _exclusive<T>(String name, Future<T> Function() action) =>
      _guard(() async {
        if (!_busy.add(name)) throw PhotoFailure.storageBusy;
        try {
          return await action();
        } finally {
          _busy.remove(name);
        }
      });

  // Langkah perapian. Kegagalannya tidak boleh menutupi galat utama.
  static Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      return;
    }
  }

  // Menyamakan bentuk kegagalan sebelum keluar dari lapisan data.
  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw photoFailure(error);
    }
  }

  // Mengubah baris menjadi model, dengan bentuk kegagalan yang sama.
  static Stream<T> _watch<R, T>(
    Stream<List<R>> rows,
    T Function(List<R>) convert,
  ) => rows
      .map(convert)
      .handleError((Object error) => throw photoFailure(error));
}
