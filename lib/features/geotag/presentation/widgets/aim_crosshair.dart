import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

// Tanda bidik tepat di tengah pratinjau, yang dianggap sumbu lensa.
class AimCrosshair extends StatelessWidget {
  // Tidak butuh data.
  const AimCrosshair({super.key});

  // Sisi gambar tanda bidik.
  static const _size = 64.0;

  // Menggambar tanda. Tidak menerima sentuhan dan tidak dibacakan.
  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: CustomPaint(size: Size.square(_size), painter: _CrosshairPainter()),
  );
}

class _CrosshairPainter extends CustomPainter {
  const _CrosshairPainter();

  // Jarak garis ke tengah, supaya titik bidiknya tidak tertutup.
  static const _gap = 8.0;

  // Menggambar garis gelap yang lebih tebal di bawah garis terang,
  // supaya tetap terlihat di tanah terang maupun gelap.
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final reach = size.shortestSide / 2;
    for (final (color, width) in const [
      (AppColors.watermark, 5.0),
      (AppColors.paper, 2.0),
    ]) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round;
      for (final direction in const [
        Offset(1, 0),
        Offset(-1, 0),
        Offset(0, 1),
        Offset(0, -1),
      ]) {
        canvas.drawLine(
          center + direction * _gap,
          center + direction * (reach - 4),
          paint,
        );
      }
      canvas.drawCircle(center, width / 2, paint);
    }
  }

  // Gambarnya tidak pernah berubah.
  @override
  bool shouldRepaint(_CrosshairPainter oldDelegate) => false;
}
