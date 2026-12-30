import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'file_handoff.dart';

// Penyerahan berkas lewat lembar berbagi dan pemilih folder milik sistem.
class NativeFileHandoff implements FileHandoff {
  // Tidak menyimpan data, jadi bisa const.
  const NativeFileHandoff();

  // Jalur ke kode Android dan iOS milik aplikasi.
  static const channel = MethodChannel('geo_metric/file_saver');

  // Jenis isi berkas menurut akhirannya.
  static String mimeTypeOf(String path) => path.endsWith('.pdf')
      ? 'application/pdf'
      : 'application/vnd.google-earth.kmz';

  @override
  Future<ShareOutcome> share(List<String> paths, {Rect? origin}) async {
    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [
            for (final path in paths) XFile(path, mimeType: mimeTypeOf(path)),
          ],
          sharePositionOrigin: origin,
        ),
      );
      return switch (result.status) {
        ShareResultStatus.success => ShareOutcome.handedOver,
        ShareResultStatus.dismissed => ShareOutcome.dismissed,
        ShareResultStatus.unavailable => ShareOutcome.unknown,
      };
    } catch (_) {
      // Plugin melempar beberapa jenis galat saat lembarnya gagal dibuka.
      throw const HandoffFailure();
    }
  }

  @override
  Future<int> save(List<String> paths) async {
    try {
      final saved = await channel.invokeMethod<int>('save', [
        for (final path in paths) {'path': path, 'mimeType': mimeTypeOf(path)},
      ]);
      return saved ?? 0;
    } on PlatformException {
      throw const HandoffFailure();
    } on MissingPluginException {
      throw const HandoffFailure();
    }
  }
}
