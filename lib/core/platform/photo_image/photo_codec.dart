import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui'
    show Image, ImmutableBuffer, TargetImageSize, instantiateImageCodecWithSize;

import 'package:image/image.dart' as img;

// Baca foto langsung pada ukuran akhirnya, supaya memori tidak melonjak.
// Mesin Flutter sekaligus menegakkan foto menurut arah di EXIF.
Future<Image> decodePhoto(String path, {required int maxSide}) async {
  final codec = await instantiateImageCodecWithSize(
    await ImmutableBuffer.fromFilePath(path),
    getTargetSize: (width, height) {
      final scale = maxSide / max(width, height);
      if (scale >= 1) return const TargetImageSize();
      return TargetImageSize(
        width: (width * scale).round(),
        height: (height * scale).round(),
      );
    },
  );
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

// Buat JPEG di isolate lain, supaya tampilan tidak tersendat.
Future<Uint8List> encodePhoto(
  ByteData pixels, {
  required int width,
  required int height,
  required int quality,
}) {
  // Pindahkan isinya, bukan menyalinnya dua kali.
  final data = TransferableTypedData.fromList([pixels]);
  return Isolate.run(() => _encodeJpeg(data, width, height, quality));
}

// Berkas baru tidak membawa EXIF apa pun dari kamera.
Uint8List _encodeJpeg(
  TransferableTypedData data,
  int width,
  int height,
  int quality,
) => img.encodeJpg(
  img.Image.fromBytes(
    width: width,
    height: height,
    bytes: data.materialize(),
    numChannels: 4,
  ),
  quality: quality,
  chroma: img.JpegChroma.yuv420,
);
