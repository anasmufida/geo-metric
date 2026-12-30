import 'dart:io';

import 'export_storage.dart';

// Penyimpanan ekspor di folder cache aplikasi. Setiap paket punya folder.
class FileExportStorage implements ExportStorage {
  // Letak folder dan jam dikirim dari luar, supaya bisa dites.
  FileExportStorage(this._locateRoot, {this._clock = DateTime.now});

  // Pencari folder cache aplikasi.
  final Future<Directory> Function() _locateRoot;

  // Pembaca waktu untuk nama dan umur paket.
  final DateTime Function() _clock;

  // Folder semua paket. Nama ini juga dikenal kode Android.
  static const folderName = 'exports';

  // Awalan paket yang belum selesai ditulis.
  static const _stagingPrefix = 'staging-';

  // Paket tidak langsung dihapus setelah dibagikan, karena aplikasi penerima
  // bisa masih membacanya.
  static const keptFor = Duration(days: 1);

  @override
  Future<List<String>> write(List<ExportFile> files) async {
    Directory? staging;
    try {
      final root = Directory('${(await _locateRoot()).path}/$folderName');
      await root.create(recursive: true);
      await _removeOld(root);
      final id = _clock().microsecondsSinceEpoch;
      staging = await Directory('${root.path}/$_stagingPrefix$id').create();
      for (final (:name, :bytes) in files) {
        final file = File('${staging.path}/$name');
        await file.writeAsBytes(bytes, flush: true);
        // Pastikan tidak ada bagian yang hilang.
        if (await file.length() != bytes.length) {
          throw ExportStorageFailure.unavailable;
        }
      }
      // Ganti nama folder adalah satu langkah, jadi semua berkas muncul
      // bersamaan.
      final ready = await staging.rename('${root.path}/$id');
      return [for (final (:name, bytes: _) in files) '${ready.path}/$name'];
    } on ExportStorageFailure {
      await _remove(staging);
      rethrow;
    } on FileSystemException catch (error) {
      await _remove(staging);
      // Kode galat POSIX untuk ruang habis dan kuota habis.
      throw switch (error.osError?.errorCode) {
        28 || 69 || 122 => ExportStorageFailure.full,
        _ => ExportStorageFailure.unavailable,
      };
    } on Exception {
      await _remove(staging);
      throw ExportStorageFailure.unavailable;
    }
  }

  @override
  Future<void> discard(List<String> paths) async {
    if (paths.isEmpty) return;
    final folder = File(paths.first).parent;
    // Hanya paket milik aplikasi yang boleh dihapus.
    if (folder.parent.uri.pathSegments.reversed.firstWhere(
          (name) => name.isNotEmpty,
        ) !=
        folderName) {
      return;
    }
    await _remove(folder);
  }

  // Menghapus paket lama, termasuk sisa aplikasi yang mati di tengah jalan.
  Future<void> _removeOld(Directory root) async {
    final limit = _clock().subtract(keptFor);
    await for (final entry in root.list(followLinks: false)) {
      if (entry is! Directory) continue;
      if ((await entry.stat()).modified.isBefore(limit)) await _remove(entry);
    }
  }

  // Gagal membersihkan tidak menggagalkan ekspor, karena dicoba lagi nanti.
  static Future<void> _remove(Directory? folder) async {
    try {
      await folder?.delete(recursive: true);
    } on FileSystemException {
      return;
    }
  }
}
