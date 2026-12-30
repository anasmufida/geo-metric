import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../../domain/models/report_failure.dart';
import '../../domain/models/report_snapshot.dart';
import 'parcel_kml.dart';

// Berkas KML utama. Pembaca KMZ membuka berkas KML pertama di akar arsip.
const kmzDocument = 'doc.kml';

// Menyusun arsip KMZ. Gambar null berarti fotonya tidak bisa dipakai.
Uint8List buildKmz(ReportSnapshot report, List<Uint8List?> images) {
  final names = [
    for (final (index, image) in images.indexed)
      image == null ? null : _imageName(index),
  ];
  final document = utf8.encode(buildParcelKml(report, names));
  final archive = Archive()..add(ArchiveFile.bytes(kmzDocument, document));
  for (final (index, image) in images.indexed) {
    if (image == null) continue;
    // JPEG sudah dimampatkan, jadi disimpan apa adanya.
    archive.add(
      ArchiveFile.bytes(names[index]!, image)
        ..compression = CompressionType.none,
    );
  }
  final bytes = ZipEncoder().encodeBytes(archive, modified: report.generatedAt);
  checkKmz(bytes, vertexCount: report.vertices.length);
  return bytes;
}

// Nama buatan aplikasi, jadi nama titik foto tidak pernah menjadi lokasi.
String _imageName(int index) =>
    'files/photo_${'${index + 1}'.padLeft(3, '0')}.jpg';

// Bentuk nama yang boleh ada di arsip selain berkas KML.
final _allowedImage = RegExp(r'^files/photo_\d{3,}\.jpg$');

// Membaca ulang arsip jadi. Arsip yang tidak sesuai tidak pernah diserahkan.
void checkKmz(Uint8List bytes, {required int vertexCount}) {
  try {
    // Baca semua isi beserta kode pemeriksanya.
    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    final names = [for (final file in archive.files) file.name];
    final images = names.where((name) => name != kmzDocument).toSet();
    final kml = XmlDocument.parse(
      utf8.decode(archive.findFile(kmzDocument)!.readBytes()!),
    );
    final linked = {
      for (final text in kml.findAllElements('description'))
        for (final match in RegExp('src="([^"]*)"').allMatches(text.innerText))
          match[1]!,
    };
    final ring = kml
        .findAllElements('LinearRing')
        .single
        .getElement('coordinates')!
        .innerText
        .split(' ');
    final isValid =
        names.first == kmzDocument &&
        names.toSet().length == names.length &&
        images.every(_allowedImage.hasMatch) &&
        // Setiap gambar dirujuk, dan setiap rujukan ada gambarnya.
        linked.length == images.length &&
        linked.containsAll(images) &&
        ring.length == vertexCount + 1 &&
        ring.first == ring.last;
    if (isValid) return;
  } catch (_) {
    // Arsip atau XML yang rusak melempar beberapa jenis galat.
  }
  throw ReportFailure.generationFailed;
}
