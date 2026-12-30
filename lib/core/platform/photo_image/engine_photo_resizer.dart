import 'dart:typed_data';

import 'photo_codec.dart';
import 'photo_resizer.dart';

// Pengecil foto memakai pembaca gambar milik mesin Flutter.
class EnginePhotoResizer implements PhotoResizer {
  // Tidak menyimpan data, jadi bisa const.
  const EnginePhotoResizer();

  // Sisi terpanjang salinan. Cukup tajam untuk setengah lebar kertas A4.
  static const maxSide = 1280;

  // Mutu JPEG, dari 1 sampai 100.
  static const quality = 80;

  @override
  Future<Uint8List> resize(String path) async {
    try {
      final photo = await decodePhoto(path, maxSide: maxSide);
      final width = photo.width;
      final height = photo.height;
      final ByteData? pixels;
      try {
        pixels = await photo.toByteData();
      } finally {
        photo.dispose();
      }
      if (pixels == null) throw const ResizeFailure();
      return await encodePhoto(
        pixels,
        width: width,
        height: height,
        quality: quality,
      );
    } on ResizeFailure {
      rethrow;
    } catch (_) {
      // Mesin gambar melempar beberapa jenis galat untuk berkas rusak.
      throw const ResizeFailure();
    }
  }
}
