import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/text/date_text.dart';
import '../../../../core/text/measure_text.dart';
import '../../../parcel/domain/models/vertex_source.dart';
import '../../domain/models/qr_matrix.dart';
import '../../domain/models/report_photo.dart';
import '../../domain/models/report_snapshot.dart';
import '../../report_text.dart';
import 'pdf_sketch.dart';

// Huruf yang ditanam di PDF, supaya tulisannya sama di semua komputer.
typedef PdfFonts = ({ByteData regular, ByteData semiBold});

// Warna laporan, sama dengan aplikasi.
const _ink = PdfColor.fromInt(0xFF202020);
const _muted = PdfColor.fromInt(0xFF676970);
const _divider = PdfColor.fromInt(0xFFDCDDE2);
const _surface = PdfColor.fromInt(0xFFF6F6F7);
const _error = PdfColor.fromInt(0xFFB43339);

// Tinggi ruang gambar satu foto.
const _photoHeight = 190.0;

// Batas halaman untuk menghentikan susunan yang tidak pernah selesai.
const _maxPages = 1000;

// Menyusun laporan A4. Gambar null berarti fotonya tidak bisa dipakai.
Future<Uint8List> buildReportPdf({
  required ReportSnapshot report,
  required List<Uint8List?> images,
  required int omittedPhotos,
  required QrMatrix qr,
  required PdfFonts fonts,
}) {
  final known = TtfParser(fonts.regular).charToGlyphIndexMap;
  final base = pw.Font.ttf(fonts.regular);
  final bold = pw.Font.ttf(fonts.semiBold);
  final document = pw.Document(
    title: 'Laporan bidang ${report.name}',
    creator: 'GeoMetric',
    theme: pw.ThemeData.withFont(base: base, bold: bold).copyWith(
      defaultTextStyle: pw.TextStyle(
        font: base,
        fontNormal: base,
        fontBold: bold,
        fontSize: 9,
        lineSpacing: 2,
        color: _ink,
      ),
    ),
  );
  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 32),
      maxPages: _maxPages,
      header: (context) => context.pageNumber == 1
          ? pw.SizedBox()
          : _pageHeader(_printable(report.name, known)),
      footer: _pageFooter,
      build: (context) => [
        ..._identity(report, known),
        pw.SizedBox(height: 10),
        _metrics(report),
        pw.SizedBox(height: 10),
        _facts(report, omittedPhotos),
        pw.SizedBox(height: 14),
        _heading('Sketsa bidang'),
        pdfSketch(report, height: 236),
        pw.SizedBox(height: 10),
        _location(report, qr),
        pw.NewPage(),
        _heading('Titik batas'),
        _table(report),
        pw.SizedBox(height: 6),
        pw.Text(
          'Sisi adalah jarak ke titik berikutnya. Sisi titik terakhir '
          'kembali ke titik 1. Jumlah semua sisi '
          '${metersText(report.measurement.perimeter)} m.',
          style: const pw.TextStyle(fontSize: 8, color: _muted),
        ),
        if (report.photos.isNotEmpty || omittedPhotos > 0) ...[
          pw.SizedBox(height: 16),
          ..._photos(report, images, omittedPhotos, known),
        ],
        pw.SizedBox(height: 16),
        ..._notes(report),
      ],
    ),
  );
  return document.save();
}

// Mengganti huruf yang tidak ada di Poppins, misalnya emoji.
String _printable(String text, Map<int, int> known) => String.fromCharCodes([
  for (final rune in text.runes) known.containsKey(rune) ? rune : 0x3f,
]);

// Judul satu bagian.
pw.Widget _heading(String text) => pw.Padding(
  padding: const pw.EdgeInsets.only(bottom: 6),
  child: pw.Text(
    text,
    style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
  ),
);

// Nama bidang di atas halaman kedua dan seterusnya.
pw.Widget _pageHeader(String name) => pw.Padding(
  padding: const pw.EdgeInsets.only(bottom: 12),
  child: pw.Text(
    'Laporan bidang · $name',
    maxLines: 1,
    style: const pw.TextStyle(fontSize: 8, color: _muted),
  ),
);

// Peringatan dan nomor halaman di setiap halaman.
pw.Widget _pageFooter(pw.Context context) => pw.Padding(
  padding: const pw.EdgeInsets.only(top: 10),
  child: pw.DefaultTextStyle.merge(
    style: const pw.TextStyle(fontSize: 8, color: _muted),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(disclaimerText),
        pw.Text('Halaman ${context.pageNumber} dari ${context.pagesCount}'),
      ],
    ),
  ),
);

// Judul, nama, dan peringatan.
List<pw.Widget> _identity(ReportSnapshot report, Map<int, int> known) {
  final name = _printable(report.name, known);
  return [
    pw.Text(
      'GeoMetric · Laporan bidang',
      style: const pw.TextStyle(color: _muted),
    ),
    pw.SizedBox(height: 2),
    pw.Text(
      name,
      style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
    ),
    if (name != report.name)
      pw.Text(
        'Huruf yang tidak tersedia di laporan ditulis sebagai tanda tanya.',
        style: const pw.TextStyle(fontSize: 8, color: _muted),
      ),
    pw.SizedBox(height: 4),
    pw.Text(
      disclaimerText,
      style: pw.TextStyle(color: _error, fontWeight: pw.FontWeight.bold),
    ),
  ];
}

// Ukuran utama dalam satu baris.
pw.Widget _metrics(ReportSnapshot report) {
  final measurement = report.measurement;
  return pw.Container(
    padding: const pw.EdgeInsets.all(12),
    decoration: pw.BoxDecoration(
      color: _surface,
      borderRadius: pw.BorderRadius.circular(10),
    ),
    child: pw.Row(
      children: [
        for (final (label, value) in [
          ('Luas', areaText(measurement.area)),
          ('Hektare', hectareText(measurement.area)),
          ('Keliling', lengthText(measurement.perimeter)),
          ('Titik', '${report.vertices.length}'),
        ])
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  label,
                  style: const pw.TextStyle(fontSize: 8, color: _muted),
                ),
                pw.Text(
                  value,
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

// Keterangan bidang dalam dua kolom.
pw.Widget _facts(ReportSnapshot report, int omittedPhotos) {
  final rows = [
    ('Metode', reportMethodText(report)),
    ('Proyeksi', gridText(report)),
    ('Koordinat', 'WGS84'),
    ('Akurasi', meanAccuracyText(report)),
    ('Disimpan', zonedDateText(report.createdAt)),
    ('Laporan dibuat', zonedDateText(report.generatedAt)),
    (
      'Foto',
      omittedPhotos > 0
          ? '$omittedPhotos foto tidak disertakan'
          : photoCountText(report),
    ),
    ('Versi rumus', report.measurement.version),
  ];
  pw.Widget cell((String, String) row) => pw.Expanded(
    child: pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 74,
            child: pw.Text(row.$1, style: const pw.TextStyle(color: _muted)),
          ),
          pw.Expanded(child: pw.Text(row.$2)),
        ],
      ),
    ),
  );
  return pw.Column(
    children: [
      for (var i = 0; i < rows.length; i += 2)
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [cell(rows[i]), pw.SizedBox(width: 12), cell(rows[i + 1])],
        ),
    ],
  );
}

// Titik pusat dan kode QR yang membuka letaknya.
pw.Widget _location(ReportSnapshot report, QrMatrix qr) {
  final center = report.center;
  String degrees(double latitude, double longitude) =>
      '${exactDegreeText(latitude)}, ${exactDegreeText(longitude)}';
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    children: [
      pdfQr(qr, size: 104),
      pw.SizedBox(width: 12),
      pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Buka di Google Maps',
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 3),
            pw.Text(
              '${navigationText(report)}: '
              '${degrees(center.navigation.latitude, center.navigation.longitude)}',
            ),
            if (!center.isCentroidInside)
              pw.Text(
                'Titik pusat di luar bidang: '
                '${degrees(center.centroid.latitude, center.centroid.longitude)}',
              ),
            pw.SizedBox(height: 3),
            pw.UrlLink(
              destination: qr.data,
              child: pw.Text(
                qr.data,
                style: const pw.TextStyle(fontSize: 7, color: _muted),
              ),
            ),
            pw.SizedBox(height: 3),
            pw.Text(
              'Batas lengkap untuk aplikasi peta ada di berkas KMZ.',
              style: const pw.TextStyle(fontSize: 8, color: _muted),
            ),
          ],
        ),
      ),
    ],
  );
}

// Tabel sudut. Judul kolom diulang di setiap halaman.
pw.Widget _table(ReportSnapshot report) => pw.TableHelper.fromTextArray(
  headers: const [
    'No',
    'Lintang',
    'Bujur',
    'Timur (m)',
    'Utara (m)',
    'Asal',
    'Akurasi',
    'Sisi (m)',
  ],
  data: [
    for (final vertex in report.vertices)
      [
        '${vertex.number}',
        exactDegreeText(vertex.position.latitude),
        exactDegreeText(vertex.position.longitude),
        metersText(vertex.projected.easting),
        metersText(vertex.projected.northing),
        sourceText(vertex.source),
        // Kolom Asal sudah menyebut Manual.
        vertex.source is ManualSource ? '-' : sourceAccuracyText(vertex.source),
        metersText(vertex.sideLength),
      ],
  ],
  // Lebar tetap, supaya tabel panjang tidak perlu mengukur setiap sel.
  columnWidths: const {
    0: pw.FixedColumnWidth(26),
    1: pw.FixedColumnWidth(64),
    2: pw.FixedColumnWidth(68),
    3: pw.FixedColumnWidth(70),
    4: pw.FixedColumnWidth(76),
    5: pw.FixedColumnWidth(66),
    6: pw.FixedColumnWidth(76),
    7: pw.FixedColumnWidth(58),
  },
  border: const pw.TableBorder(
    horizontalInside: pw.BorderSide(color: _divider, width: 0.5),
    bottom: pw.BorderSide(color: _divider, width: 0.5),
  ),
  cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
  headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
  headerDecoration: const pw.BoxDecoration(color: _surface),
  cellStyle: const pw.TextStyle(fontSize: 8),
  headerAlignment: pw.Alignment.centerRight,
  cellAlignment: pw.Alignment.centerRight,
  cellAlignments: const {
    5: pw.Alignment.centerLeft,
    6: pw.Alignment.centerLeft,
  },
  headerAlignments: const {
    5: pw.Alignment.centerLeft,
    6: pw.Alignment.centerLeft,
  },
);

// Foto dokumentasi, dua dalam satu baris.
List<pw.Widget> _photos(
  ReportSnapshot report,
  List<Uint8List?> images,
  int omittedPhotos,
  Map<int, int> known,
) {
  if (report.photos.isEmpty) {
    return [
      _heading('Foto dokumentasi'),
      pw.Text('$omittedPhotos foto tidak disertakan atas pilihan pembuat.'),
    ];
  }
  final cards = [
    for (final (index, photo) in report.photos.indexed)
      _photo(index + 1, photo, images[index], known),
  ];
  pw.Widget row(int start) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 12),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(child: cards[start]),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: start + 1 < cards.length ? cards[start + 1] : pw.SizedBox(),
        ),
      ],
    ),
  );
  return [
    // Judul selalu menempel pada baris pertamanya.
    pw.Inseparable(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [_heading('Foto dokumentasi'), row(0)],
      ),
    ),
    for (var i = 2; i < cards.length; i += 2) row(i),
  ];
}

// Satu foto beserta keterangannya. Perbandingan sisinya tidak diubah.
pw.Widget _photo(
  int number,
  ReportPhoto photo,
  Uint8List? image,
  Map<int, int> known,
) => pw.Column(
  crossAxisAlignment: pw.CrossAxisAlignment.start,
  children: [
    pw.Container(
      height: _photoHeight,
      width: double.infinity,
      color: _surface,
      alignment: pw.Alignment.center,
      child: image == null
          ? pw.Text(
              photoProblemText(photo.state) ?? 'Tanpa gambar',
              style: const pw.TextStyle(color: _muted),
            )
          : pw.Image(pw.MemoryImage(image), fit: pw.BoxFit.contain),
    ),
    pw.SizedBox(height: 4),
    pw.Text(
      '$number. ${_printable(photo.name, known)}',
      maxLines: 2,
      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
    ),
    pw.Text(
      '${exactDegreeText(photo.position.latitude)}, '
      '${exactDegreeText(photo.position.longitude)} · '
      '${photoAccuracyText(photo)}\n${zonedDateText(photo.capturedAt)}',
      style: const pw.TextStyle(fontSize: 8, color: _muted),
    ),
  ],
);

// Peringatan khusus bidang ini, lalu catatan teknis umum.
List<pw.Widget> _notes(ReportSnapshot report) => [
  _heading('Catatan'),
  for (final warning in report.warnings)
    pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Text('• ${warningText(warning)}'),
    ),
  for (final (:title, :text) in technicalNotes)
    pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.RichText(
        text: pw.TextSpan(
          children: [
            pw.TextSpan(
              text: '$title. ',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.TextSpan(text: text),
          ],
        ),
      ),
    ),
];
