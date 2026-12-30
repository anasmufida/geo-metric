import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/platform/export_storage/export_storage.dart';
import 'package:geo_metric/core/platform/export_storage/file_export_storage.dart';

void main() {
  late Directory root;
  late DateTime now;
  late FileExportStorage storage;
  setUp(() {
    root = Directory.systemTemp.createTempSync('geo_metric_exp_');
    now = DateTime.now();
    storage = FileExportStorage(() async => root, clock: () => now);
  });
  tearDown(() => root.deleteSync(recursive: true));

  ExportFile file(String name) =>
      (name: name, bytes: Uint8List.fromList(name.codeUnits));
  List<String> folders() => [
    for (final entry in Directory('${root.path}/exports').listSync())
      entry.uri.pathSegments.lastWhere((part) => part.isNotEmpty),
  ];

  test('semua berkas muncul bersama di satu folder', () async {
    final paths = await storage.write([file('a.pdf'), file('a.kmz')]);
    expect(paths.map((path) => path.split('/').last), ['a.pdf', 'a.kmz']);
    expect(File(paths.first).readAsStringSync(), 'a.pdf');
    expect(folders().single, isNot(startsWith('staging-')));
  });

  test('ekspor berulang tidak saling menimpa', () async {
    final first = await storage.write([file('a.pdf')]);
    now = now.add(const Duration(milliseconds: 1));
    final second = await storage.write([file('a.pdf')]);
    expect(first, isNot(second));
    expect(File(first.single).existsSync(), isTrue);
  });

  test('satu berkas gagal berarti tidak ada yang tersisa', () async {
    await expectLater(
      // Folder tujuan berkas kedua tidak ada.
      storage.write([file('a.pdf'), file('tidak/ada.kmz')]),
      throwsA(ExportStorageFailure.unavailable),
    );
    expect(folders(), isEmpty);
  });

  test('folder cache yang tidak bisa dibuka', () async {
    final broken = FileExportStorage(() async => throw const OSError());
    await expectLater(broken.write([file('a.pdf')]), throwsA(anything));
    final locked = FileExportStorage(
      () async =>
          throw const FileSystemException('penuh', '', OSError('penuh', 28)),
    );
    await expectLater(
      locked.write([file('a.pdf')]),
      throwsA(ExportStorageFailure.full),
    );
  });

  test('paket lama dan sisa yang terputus dibersihkan', () async {
    final old = await storage.write([file('lama.pdf')]);
    Directory('${root.path}/exports/staging-1').createSync();
    final outside = File('${root.path}/foto.jpg')..writeAsStringSync('asli');
    // Kurang dari sehari: belum dihapus, karena mungkin masih dibaca.
    now = now.add(const Duration(hours: 23));
    await storage.write([file('b.pdf')]);
    expect(File(old.single).existsSync(), isTrue);
    now = now.add(const Duration(hours: 2));
    final fresh = await storage.write([file('c.pdf')]);
    expect(File(old.single).existsSync(), isFalse);
    expect(File(fresh.single).existsSync(), isTrue);
    expect(folders().where((name) => name.startsWith('staging-')), isEmpty);
    // Berkas di luar folder ekspor tidak pernah disentuh.
    expect(outside.readAsStringSync(), 'asli');
  });

  test('membuang paket hanya menyentuh folder ekspor', () async {
    final paths = await storage.write([file('a.pdf')]);
    await storage.discard(paths);
    await storage.discard(paths);
    await storage.discard(const []);
    expect(folders(), isEmpty);
    final other = File('${root.path}/lain/foto.jpg')
      ..createSync(recursive: true);
    await storage.discard([other.path]);
    expect(other.existsSync(), isTrue);
  });
}
