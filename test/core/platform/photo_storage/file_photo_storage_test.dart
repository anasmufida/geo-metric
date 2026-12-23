import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/platform/photo_storage/file_photo_storage.dart';
import 'package:geo_metric/core/platform/photo_storage/photo_storage.dart';
import 'package:geo_metric/core/platform/photo_storage/photo_storage_failure.dart';

void main() {
  late Directory root;
  late FilePhotoStorage storage;
  final name = '${'a' * 32}.jpg';
  final bytes = Uint8List.fromList([1, 2, 3, 4]);

  setUp(() {
    root = Directory.systemTemp.createTempSync('geo_metric_foto_');
    storage = FilePhotoStorage(() async => root);
  });
  tearDown(() => root.deleteSync(recursive: true));

  File fileAt(String path) => File('${root.path}/photos/$path');

  test('foto baru ada di tempat akhir setelah dipindahkan', () async {
    await storage.stage(name, bytes);
    expect(await storage.locate(name), isNull);
    expect(fileAt('staging/$name').existsSync(), isTrue);
    await storage.promote(name);
    expect(await storage.locate(name), fileAt(name).path);
    expect(fileAt(name).readAsBytesSync(), bytes);
    expect(fileAt('staging/$name').existsSync(), isFalse);
  });

  test('foto bisa dibuang, dikembalikan, lalu dihapus', () async {
    await storage.stage(name, bytes);
    await storage.promote(name);
    await storage.trash(name);
    expect(await storage.locate(name), isNull);
    await storage.restore(name);
    expect(await storage.locate(name), isNotNull);
    await storage.trash(name);
    await storage.remove(name, PhotoPlace.trashed);
    expect(await storage.list(), isEmpty);
    // Mengulang langkah yang sudah selesai tetap aman.
    await storage.trash(name);
    await storage.restore(name);
    await storage.remove(name, PhotoPlace.trashed);
  });

  for (final bad in [
    '../geometric.sqlite',
    '/etc/hosts',
    'photos/$name',
    '..%2f$name',
    'foto.jpg',
    '${'A' * 32}.jpg',
    '',
  ]) {
    test('nama "$bad" ditolak sebelum menyentuh disk', () async {
      final actions = [
        () => storage.stage(bad, bytes),
        () => storage.promote(bad),
        () => storage.locate(bad),
        () => storage.trash(bad),
        () => storage.remove(bad, PhotoPlace.kept),
      ];
      for (final action in actions) {
        await expectLater(action(), throwsA(PhotoStorageFailure.invalidName));
      }
      expect(root.listSync(), isEmpty);
    });
  }

  test('memindahkan berkas yang tidak ada dilaporkan', () async {
    await expectLater(
      storage.promote(name),
      throwsA(PhotoStorageFailure.missing),
    );
  });

  test('folder yang tidak bisa dibuat dilaporkan', () async {
    // Berkas biasa menempati nama folder foto.
    File('${root.path}/photos').writeAsStringSync('');
    await expectLater(
      storage.stage(name, bytes),
      throwsA(isA<PhotoStorageFailure>()),
    );
  });

  test('daftar hanya berisi berkas buatan aplikasi', () async {
    await storage.stage(name, bytes);
    fileAt('catatan.txt').writeAsStringSync('milik lain');
    fileAt('liburan.jpg').writeAsStringSync('milik lain');
    final files = await storage.list();
    expect(files.map((file) => (file.name, file.place)), [
      (name, PhotoPlace.staged),
    ]);
  });

  test('galat plugin folder tidak bocor', () async {
    final broken = FilePhotoStorage(
      () async => throw const FileSystemException('x', '/rahasia'),
    );
    await expectLater(
      broken.locate(name),
      throwsA(PhotoStorageFailure.unavailable),
    );
  });
}
