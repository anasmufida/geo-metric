import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/text/measure_text.dart';
import '../../domain/models/qr_matrix.dart';
import '../../domain/models/report_snapshot.dart';
import '../../domain/sketch_layout.dart';

// Warna bidang di PDF. Lebih gelap dari di peta karena kertasnya putih.
const _line = PdfColor.fromInt(0xFF187258);
const _fill = PdfColor.fromInt(0xFFDDF6EA);
const _ink = PdfColor.fromInt(0xFF202020);

// Sketsa batas bidang yang digambar sebagai garis, bukan gambar piksel.
pw.Widget pdfSketch(ReportSnapshot report, {required double height}) =>
    pw.LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints!.maxWidth;
        final font = pw.Theme.of(context).defaultTextStyle.font!;
        return pw.CustomPaint(
          size: PdfPoint(width, height),
          painter: (canvas, size) =>
              _paint(canvas, size, report, font.getFont(context)),
        );
      },
    );

// Ruang di bawah sketsa untuk garis skala, dan di kanan untuk panah utara.
const _footer = 24.0;
const _compass = 34.0;

// Menggambar semua bagian. Titik nol PDF berada di kiri bawah.
void _paint(
  PdfGraphics canvas,
  PdfPoint size,
  ReportSnapshot report,
  PdfFont font,
) {
  final height = size.y - _footer;
  final layout = SketchLayout.fit(
    [for (final vertex in report.vertices) vertex.projected],
    width: size.x - _compass,
    height: height,
    markerSize: 14,
    labelWidth: 42,
    labelHeight: 11,
  );
  // Balik sumbu tegak, karena sketsa dihitung dari atas.
  double up(double y) => size.y - y;

  // Isi dan garis batas.
  void outline() {
    for (final (index, point) in layout.points.indexed) {
      index == 0
          ? canvas.moveTo(point.x, up(point.y))
          : canvas.lineTo(point.x, up(point.y));
    }
    canvas.closePath();
  }

  canvas
    ..setFillColor(_fill)
    ..setStrokeColor(_line)
    ..setLineWidth(1.4);
  outline();
  canvas.fillPath();
  outline();
  canvas.strokePath();

  // Panjang sisi di atas kotak putih.
  for (final (:index, :center) in layout.sides) {
    canvas
      ..setFillColor(PdfColors.white)
      ..drawRRect(center.x - 21, up(center.y) - 5.5, 42, 11, 5, 5)
      ..fillPath();
    _centered(
      canvas,
      font,
      lengthText(report.vertices[index].sideLength),
      center.x,
      up(center.y),
      7,
      _ink,
    );
  }

  // Semua sudut diberi titik, dan yang muat diberi nomor.
  canvas.setFillColor(_line);
  for (final point in layout.points) {
    canvas
      ..drawEllipse(point.x, up(point.y), 1.8, 1.8)
      ..fillPath();
  }
  for (final index in layout.markers) {
    final point = layout.points[index];
    canvas
      ..setFillColor(_ink)
      ..drawEllipse(point.x, up(point.y), 7, 7)
      ..fillPath();
    _centered(
      canvas,
      font,
      '${index + 1}',
      point.x,
      up(point.y),
      index < 99 ? 7 : 5.5,
      PdfColors.white,
    );
  }

  // Panah utara grid.
  final north = size.x - _compass / 2;
  canvas
    ..setFillColor(_ink)
    ..moveTo(north, size.y - 2)
    ..lineTo(north - 6, size.y - 22)
    ..lineTo(north, size.y - 17)
    ..lineTo(north + 6, size.y - 22)
    ..closePath()
    ..fillPath();
  _centered(canvas, font, 'Utara', north, size.y - 29, 6.5, _ink);
  _centered(canvas, font, 'grid', north, size.y - 37, 6.5, _ink);

  // Garis skala. Angka skala cetak tidak ditulis karena kertas bisa
  // diperkecil saat dicetak.
  canvas
    ..setStrokeColor(_ink)
    ..setLineWidth(1)
    ..moveTo(1, 12)
    ..lineTo(1, 7)
    ..lineTo(1 + layout.barWidth, 7)
    ..lineTo(1 + layout.barWidth, 12)
    ..strokePath()
    ..setFillColor(_ink)
    ..drawString(font, 7, barText(layout.barMeters), layout.barWidth + 6, 7);
}

// Menulis di tengah sebuah titik.
void _centered(
  PdfGraphics canvas,
  PdfFont font,
  String text,
  double x,
  double y,
  double size,
  PdfColor color,
) {
  final width = font.stringMetrics(text).width * size;
  canvas
    ..setFillColor(color)
    // Tinggi angka Poppins sekitar 0,7 dari ukuran hurufnya.
    ..drawString(font, size, text, x - width / 2, y - size * 0.35);
}

// Kode QR sebagai kotak vektor, supaya tetap tajam saat dicetak.
pw.Widget pdfQr(QrMatrix qr, {required double size}) => pw.CustomPaint(
  size: PdfPoint(size, size),
  painter: (canvas, area) {
    final unit = area.x / qr.side;
    canvas
      ..setFillColor(PdfColors.white)
      ..drawRect(0, 0, area.x, area.y)
      ..fillPath()
      ..setFillColor(PdfColors.black);
    for (final (x, y, length) in qr.runs) {
      canvas.drawRect(x * unit, area.y - (y + 1) * unit, length * unit, unit);
    }
    canvas.fillPath();
  },
);
