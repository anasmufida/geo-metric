import 'package:xml/xml.dart';

import '../../../../core/geospatial/models/geographic_coordinate.dart';
import '../../../../core/geospatial/models/projected_coordinate.dart';
import '../../../geotag/domain/models/photo_method.dart';
import '../../../parcel/domain/models/vertex_source.dart';
import '../../domain/models/report_snapshot.dart';
import '../../report_text.dart';

// Alamat resmi yang menandai sebuah berkas sebagai KML 2.2.
const kmlNamespace = 'http://www.opengis.net/kml/2.2';

// Menyusun isi KML satu bidang. Nama gambar mengikuti urutan foto,
// dan null berarti gambarnya tidak ikut di dalam arsip.
String buildParcelKml(ReportSnapshot report, List<String?> imageNames) {
  final builder = XmlBuilder()
    ..processing('xml', 'version="1.0" encoding="UTF-8"');
  builder.element(
    'kml',
    attributes: {'xmlns': kmlNamespace},
    nest: () => builder.element(
      'Document',
      nest: () {
        builder.element('name', nest: _text(report.name));
        builder.element('description', nest: disclaimerText);
        _styles(builder);
        _boundary(builder, report);
        _vertices(builder, report);
        if (report.photos.isNotEmpty) _photos(builder, report, imageNames);
      },
    ),
  );
  return builder.buildDocument().toXmlString(
    pretty: true,
    indent: ' ',
    // Spasi di dalam nama tidak ikut dirapikan.
    preserveWhitespace: (node) =>
        node is XmlElement && node.childElements.isEmpty,
  );
}

// Urutan sudut untuk KML. Standarnya meminta berlawanan arah jarum jam.
// Hanya salinan ini yang dibalik, urutan di database tetap.
List<ReportVertex> kmlRing(ReportSnapshot report) {
  final vertices = report.vertices;
  if (_isCounterClockwise([for (final v in vertices) v.projected])) {
    return vertices;
  }
  // Sudut nomor 1 tetap menjadi awal.
  return [vertices.first, ...vertices.skip(1).toList().reversed];
}

// Menentukan arah dari tanda jumlah hasil kali silang.
bool _isCounterClockwise(List<ProjectedCoordinate> ring) {
  final origin = ring.first;
  var doubled = 0.0;
  for (var i = 0; i < ring.length; i++) {
    final a = ring[i];
    final b = ring[(i + 1) % ring.length];
    doubled +=
        (a.easting - origin.easting) * (b.northing - origin.northing) -
        (b.easting - origin.easting) * (a.northing - origin.northing);
  }
  return doubled > 0;
}

// Warna KML ditulis dengan urutan transparansi, biru, hijau, merah.
void _styles(XmlBuilder builder) {
  builder.element(
    'Style',
    attributes: {'id': 'batas'},
    nest: () {
      builder.element(
        'LineStyle',
        nest: () => builder
          ..element('color', nest: 'ffa2e361')
          ..element('width', nest: '3'),
      );
      builder.element(
        'PolyStyle',
        nest: () => builder.element('color', nest: '4086cb35'),
      );
    },
  );
}

// Batas bidang beserta ukuran yang tersimpan.
void _boundary(XmlBuilder builder, ReportSnapshot report) {
  final measurement = report.measurement;
  final center = report.center;
  builder.element(
    'Placemark',
    attributes: {'id': 'bidang'},
    nest: () {
      builder.element('name', nest: _text(report.name));
      builder.element('styleUrl', nest: '#batas');
      _data(builder, {
        'metode': reportMethodText(report),
        'luas_m2': '${measurement.area}',
        'keliling_m': '${measurement.perimeter}',
        'jumlah_titik': '${report.vertices.length}',
        'zona_tm3': measurement.zone.code,
        'epsg_pengukuran': '${measurement.zone.epsg}',
        'versi_rumus': measurement.version,
        'titik_pusat': _pair(center.centroid),
        'titik_navigasi': _pair(center.navigation),
        'dibuat': report.createdAt.toIso8601String(),
        'laporan_dibuat': report.generatedAt.toIso8601String(),
        'peringatan': disclaimerText,
      });
      final ring = kmlRing(report);
      builder.element(
        'Polygon',
        nest: () {
          // Garis mengikuti tanah. Aplikasi tidak punya data ketinggian.
          builder
            ..element('tessellate', nest: '1')
            ..element('altitudeMode', nest: 'clampToGround');
          builder.element(
            'outerBoundaryIs',
            nest: () => builder.element(
              'LinearRing',
              nest: () => builder.element(
                'coordinates',
                nest: [
                  for (final vertex in ring) _pair(vertex.position),
                  // Sudut awal ditulis sekali lagi untuk menutup batas.
                  _pair(ring.first.position),
                ].join(' '),
              ),
            ),
          );
        },
      );
    },
  );
}

// Satu penanda untuk setiap sudut, dengan nomor yang sama dengan aplikasi.
void _vertices(XmlBuilder builder, ReportSnapshot report) => builder.element(
  'Folder',
  nest: () {
    builder.element('name', nest: 'Titik batas');
    for (final vertex in report.vertices) {
      builder.element(
        'Placemark',
        nest: () {
          builder.element('name', nest: 'Titik ${vertex.number}');
          _data(builder, {
            'asal': sourceText(vertex.source),
            // Akurasi yang tidak diketahui tidak ditulis sama sekali.
            if (vertex.source case PhotoSource(
              :final accuracy?,
              :final isEstimate,
            ))
              _accuracyName(isEstimate: isEstimate): '$accuracy',
            'timur_m': '${vertex.projected.easting}',
            'utara_m': '${vertex.projected.northing}',
            'sisi_berikutnya_m': '${vertex.sideLength}',
          });
          _point(builder, vertex.position);
        },
      );
    }
  },
);

// Nama keterangan akurasi. Untuk estimasi, angkanya milik posisi HP.
String _accuracyName({required bool isEstimate}) =>
    isEstimate ? 'akurasi_gps_perangkat_m' : 'akurasi_m';

// Satu penanda untuk setiap foto dokumentasi.
void _photos(
  XmlBuilder builder,
  ReportSnapshot report,
  List<String?> imageNames,
) => builder.element(
  'Folder',
  nest: () {
    builder.element('name', nest: 'Foto dokumentasi');
    for (final (index, photo) in report.photos.indexed) {
      final image = imageNames[index];
      builder.element(
        'Placemark',
        nest: () {
          builder.element('name', nest: _text(photo.name));
          // Isi HTML hanya memuat nama gambar buatan aplikasi.
          builder.element(
            'description',
            nest: () => image == null
                ? builder.text(photoProblemText(photo.state) ?? 'Tanpa gambar')
                : builder.cdata('<img src="$image" width="320"/>'),
          );
          builder.element(
            'TimeStamp',
            nest: () => builder.element(
              'when',
              nest: photo.capturedAt.toIso8601String(),
            ),
          );
          final isEstimate = photo.method == PhotoMethod.offset;
          _data(builder, {
            if (isEstimate) 'asal': photoAccuracyText(photo),
            _accuracyName(isEstimate: isEstimate): '${photo.accuracy}',
          });
          _point(builder, photo.position);
        },
      );
    }
  },
);

// Pasangan nama dan nilai yang tampil di rincian penanda.
void _data(XmlBuilder builder, Map<String, String> values) => builder.element(
  'ExtendedData',
  nest: () {
    for (final MapEntry(key: name, :value) in values.entries) {
      builder.element(
        'Data',
        attributes: {'name': name},
        nest: () => builder.element('value', nest: value),
      );
    }
  },
);

// Letak satu penanda.
void _point(XmlBuilder builder, GeographicCoordinate position) =>
    builder.element(
      'Point',
      nest: () => builder.element('coordinates', nest: _pair(position)),
    );

// KML menulis bujur lebih dulu, tanpa ketinggian.
String _pair(GeographicCoordinate point) =>
    '${_degrees(point.longitude)},${_degrees(point.latitude)}';

// Angka lengkap tanpa pembulatan dan tanpa bentuk seperti 1e-7.
String _degrees(double value) {
  final text = '$value';
  return text.contains('e') ? value.toStringAsFixed(20) : text;
}

// Membuang huruf kendali yang dilarang XML. Tanda < dan & diurus paket xml.
String _text(String value) => String.fromCharCodes(
  value.runes.where(
    (rune) =>
        rune == 0x9 ||
        rune == 0xa ||
        rune == 0xd ||
        (rune >= 0x20 && rune <= 0xd7ff) ||
        (rune >= 0xe000 && rune <= 0xfffd) ||
        rune >= 0x10000,
  ),
);
