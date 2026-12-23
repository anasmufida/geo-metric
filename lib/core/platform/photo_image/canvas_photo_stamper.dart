import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui'
    show
        Image,
        ImmutableBuffer,
        PictureRecorder,
        TargetImageSize,
        instantiateImageCodecWithSize;

import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import 'photo_stamper.dart';

// Pencetak tulisan memakai kanvas Flutter, sehingga Poppins bisa dipakai.
// Hanya pembuatan JPEG yang memakai paket image, karena Flutter hanya bisa PNG.
class CanvasPhotoStamper implements PhotoStamper {
  // Tidak menyimpan data, jadi bisa const.
  const CanvasPhotoStamper();

  // Sisi terpanjang hasil dalam piksel. Foto kecil tidak diperbesar.
  static const maxSide = 2560;

  // Mutu JPEG, dari 1 sampai 100.
  static const quality = 90;

  // Lebar layar rancangan. Semua ukuran panel mengikuti perbandingan ini.
  static const _designWidth = 358.0;

  // Jarak panel ke tepi foto, jarak isi ke tepi panel, dan antarbaris.
  static const _margin = 14.0;
  static const _padding = 16.0;
  static const _gap = 4.0;

  // Kelengkungan sudut panel.
  static const _radius = 20.0;

  @override
  Future<StampedImage> stamp(String path, List<StampLine> lines) async {
    try {
      final photo = await _decode(path);
      final Image stamped;
      try {
        stamped = await _draw(photo, lines);
      } finally {
        photo.dispose();
      }
      final width = stamped.width;
      final height = stamped.height;
      final ByteData? pixels;
      try {
        pixels = await stamped.toByteData();
      } finally {
        stamped.dispose();
      }
      if (pixels == null) throw const StampFailure();
      final bytes = await _encode(pixels, width, height);
      return (bytes: bytes, width: width, height: height);
    } on StampFailure {
      rethrow;
    } catch (_) {
      // Mesin gambar melempar beberapa jenis galat untuk berkas rusak.
      throw const StampFailure();
    }
  }

  // Baca foto langsung pada ukuran akhirnya, supaya memori tidak melonjak.
  // Mesin Flutter sekaligus menegakkan foto menurut arah di EXIF.
  static Future<Image> _decode(String path) async {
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

  // Gambar foto, panel gelap, lalu tulisannya.
  static Future<Image> _draw(Image photo, List<StampLine> lines) async {
    final size = Size(photo.width.toDouble(), photo.height.toDouble());
    // Sisi pendek dipakai, supaya foto mendatar tidak bertulisan raksasa.
    final scale = size.shortestSide / _designWidth;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)..drawImage(photo, Offset.zero, Paint());
    _drawPanel(canvas, size, scale, lines);
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(photo.width, photo.height);
    } finally {
      picture.dispose();
    }
  }

  // Susun panel di kiri bawah, setinggi tulisannya.
  static void _drawPanel(
    Canvas canvas,
    Size size,
    double scale,
    List<StampLine> lines,
  ) {
    final width = size.shortestSide - _margin * 2 * scale;
    final texts = [
      for (final line in lines)
        TextPainter(
          text: TextSpan(text: line.text, style: _styleOf(line.style, scale)),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        )..layout(maxWidth: width - _padding * 2 * scale),
    ];
    final height =
        texts.fold(0.0, (sum, text) => sum + text.height) +
        (_gap * (lines.length - 1) + _padding * 2) * scale;
    final panel = Rect.fromLTWH(
      _margin * scale,
      size.height - _margin * scale - height,
      width,
      height,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(panel, Radius.circular(_radius * scale)),
      Paint()..color = AppColors.watermark,
    );
    var y = panel.top + _padding * scale;
    for (final text in texts) {
      text.paint(canvas, Offset(panel.left + _padding * scale, y));
      y += text.height + _gap * scale;
      text.dispose();
    }
  }

  // Gaya tulisan yang sama dengan pratinjau, diperbesar sesuai foto.
  static TextStyle _styleOf(StampStyle style, double scale) {
    final text = AppTypography.textTheme;
    final base = switch (style) {
      StampStyle.status => text.labelMedium!.copyWith(
        color: AppColors.watermarkStatus,
      ),
      StampStyle.main => text.titleMedium!.copyWith(color: AppColors.paper),
      StampStyle.detail => text.bodySmall!.copyWith(color: AppColors.paper),
    };
    return base.apply(fontSizeFactor: scale, letterSpacingFactor: scale);
  }

  // Buat JPEG di isolate lain, supaya tampilan tidak tersendat.
  static Future<Uint8List> _encode(ByteData pixels, int width, int height) {
    // Pindahkan isinya, bukan menyalinnya dua kali.
    final data = TransferableTypedData.fromList([pixels]);
    return Isolate.run(() => _encodeJpeg(data, width, height));
  }

  // Berkas baru tidak membawa EXIF apa pun dari kamera.
  static Uint8List _encodeJpeg(
    TransferableTypedData data,
    int width,
    int height,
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
}
