import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/text/measure_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../domain/models/report_snapshot.dart';
import '../../domain/sketch_layout.dart';

// Sketsa batas bidang di layar, dengan susunan yang sama dengan PDF.
class ReportSketch extends StatelessWidget {
  // Laporan wajib dikirim.
  const ReportSketch({super.key, required this.report});

  // Laporan yang digambar.
  final ReportSnapshot report;

  // Tinggi gambar.
  static const _height = 260.0;

  // Menyusun judul, gambar, dan keterangan arah.
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          Text('Sketsa TM-3 (meter)', style: text.titleMedium),
          Semantics(
            label:
                'Sketsa bidang dengan ${report.vertices.length} titik. '
                'Panjang sisi dibaca di daftar titik.',
            image: true,
            child: RepaintBoundary(
              child: SizedBox(
                height: _height,
                child: CustomPaint(
                  painter: _SketchPainter(
                    report,
                    label: text.labelSmall!,
                    // Tulisan sangat besar menutupi gambarnya, jadi dibatasi.
                    scaler: MediaQuery.textScalerOf(
                      context,
                    ).clamp(maxScaleFactor: 1.4),
                  ),
                ),
              ),
            ),
          ),
          Text(
            'Atas gambar adalah utara grid TM-3.',
            style: text.bodySmall?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

// Penggambar sketsa.
class _SketchPainter extends CustomPainter {
  _SketchPainter(this.report, {required this.label, required this.scaler});

  // Laporan yang digambar.
  final ReportSnapshot report;

  // Gaya tulisan panjang sisi.
  final TextStyle label;

  // Pembesar tulisan dari pengaturan HP.
  final TextScaler scaler;

  // Jarak garis skala dari bawah gambar.
  static const _footer = 28.0;

  // Menggambar isi, garis, tulisan, dan garis skala.
  @override
  void paint(Canvas canvas, Size size) {
    final sides = [
      for (final vertex in report.vertices)
        _write(lengthText(vertex.sideLength), AppColors.ink),
    ];
    final numbers = [
      for (final vertex in report.vertices)
        _write('${vertex.number}', AppColors.paper),
    ];
    final marker = [
      for (final number in numbers) max(number.width, number.height) + 8,
    ].reduce(max);
    final labelWidth = sides.map((side) => side.width).reduce(max) + 12;
    final labelHeight = sides.first.height + 4;
    final layout = SketchLayout.fit(
      [for (final vertex in report.vertices) vertex.projected],
      width: size.width,
      height: size.height - _footer,
      markerSize: marker,
      labelWidth: labelWidth,
      labelHeight: labelHeight,
    );
    final points = [for (final p in layout.points) Offset(p.x, p.y)];
    final outline = Path()..addPolygon(points, true);
    canvas
      ..drawPath(outline, Paint()..color = AppColors.parcelFill)
      ..drawPath(
        outline,
        Paint()
          ..color = AppColors.success
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2,
      );
    for (final (:index, :center) in layout.sides) {
      final middle = Offset(center.x, center.y);
      final side = sides[index];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: middle,
            width: side.width + 12,
            height: labelHeight,
          ),
          const Radius.circular(AppRadius.pill),
        ),
        Paint()..color = AppColors.paper,
      );
      _center(canvas, side, middle);
    }
    // Sudut yang nomornya tidak muat tetap terlihat sebagai titik.
    for (final point in points) {
      canvas.drawCircle(point, 3, Paint()..color = AppColors.success);
    }
    for (final index in layout.markers) {
      canvas.drawCircle(
        points[index],
        marker / 2,
        Paint()..color = AppColors.ink,
      );
      _center(canvas, numbers[index], points[index]);
    }
    _drawBar(canvas, size, layout);
    for (final text in [...sides, ...numbers]) {
      text.dispose();
    }
  }

  // Garis skala beserta jarak yang diwakilinya.
  void _drawBar(Canvas canvas, Size size, SketchLayout layout) {
    final y = size.height - 6;
    canvas.drawPath(
      Path()
        ..moveTo(1, y - 6)
        ..lineTo(1, y)
        ..lineTo(1 + layout.barWidth, y)
        ..lineTo(1 + layout.barWidth, y - 6),
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final text = _write(barText(layout.barMeters), AppColors.ink);
    text.paint(
      canvas,
      Offset(layout.barWidth + AppSpacing.s8, y - text.height + 2),
    );
    text.dispose();
  }

  // Menyiapkan satu tulisan.
  TextPainter _write(String text, Color color) => TextPainter(
    text: TextSpan(
      text: text,
      style: label.copyWith(color: color),
    ),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout();

  // Meletakkan tulisan tepat di tengah sebuah titik.
  static void _center(Canvas canvas, TextPainter text, Offset point) =>
      text.paint(canvas, point - Offset(text.width / 2, text.height / 2));

  // Laporan dibekukan, jadi hanya digambar ulang jika benar-benar berganti.
  @override
  bool shouldRepaint(_SketchPainter old) =>
      !identical(old.report, report) ||
      old.scaler != scaler ||
      old.label != label;
}
