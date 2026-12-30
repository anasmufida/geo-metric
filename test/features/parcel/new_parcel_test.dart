import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';
import 'package:geo_metric/features/parcel/domain/models/new_parcel.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_corner.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_failure.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_id.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_measurement.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_method.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';

import 'saved_parcels.dart';

void main() {
  test('ukuran dihitung dari sudut yang disimpan', () {
    final parcel = newParcel(vertices: rectangle);
    expect(parcel.measurement.zone, Tm3Zone.zone49_1);
    expect(parcel.measurement.area, closeTo(9600, 1e-6));
    expect(parcel.measurement.perimeter, closeTo(400, 1e-8));
    expect(parcel.measurement.version, ParcelMeasurement.currentVersion);
  });

  test('perubahan pada daftar asal tidak ikut masuk', () {
    final source = [...rectangle];
    final parcel = newParcel(vertices: source);
    source.removeLast();
    expect(parcel.vertices, rectangle);
    expect(parcel.vertices.clear, throwsUnsupportedError);
  });

  test('nama dirapikan, nama kosong ditolak', () {
    expect(newParcel(name: '  Kebun Sleman ').name, 'Kebun Sleman');
    for (final name in ['', '   ', '\n\t']) {
      expect(() => newParcel(name: name), throwsA(ParcelFailure.emptyName));
    }
  });

  test('nama panjang dan huruf lain diterima apa adanya', () {
    final name = 'Kebun ${'panjang ' * 40}🌾 "; DROP TABLE parcels; --';
    expect(newParcel(name: name).name, name.trim());
  });

  test('batas yang tidak sah ditolak', () {
    final [a, b, c, d] = rectangle;
    for (final vertices in [
      <GeographicCoordinate>[],
      [a, b],
      // Garis bersilangan.
      [a, c, b, d],
      // Sudut ganda.
      [a, b, b, c],
      // Di luar Indonesia.
      [
        for (final longitude in [10.0, 10.1, 10.2])
          GeographicCoordinate(latitude: longitude - 5, longitude: longitude),
      ],
    ]) {
      expect(
        () => newParcel(vertices: vertices),
        throwsA(ParcelFailure.invalidBoundary),
      );
    }
  });

  test('identitas selalu berbeda dan berbentuk 32 heksadesimal', () {
    final ids = {for (var i = 0; i < 1000; i++) newParcelId()};
    expect(ids, hasLength(1000));
    expect(ids, everyElement(matches(RegExp(r'^[0-9a-f]{32}$'))));
  });

  test('kode cara dibaca kembali, kode asing tidak ditebak', () {
    expect(ParcelMethod.fromCode('manual'), ParcelMethod.manual);
    expect(ParcelMethod.fromCode('photo'), ParcelMethod.photo);
    expect(ParcelMethod.fromCode('gps'), isNull);
  });

  test('asal sudut harus sesuai cara bidang dibuat', () {
    // Membuat bidang dengan satu asal untuk setiap sudut persegi.
    NewParcel build(ParcelMethod method, List<VertexSource> sources) =>
        NewParcel(
          id: 'a',
          name: 'Kebun',
          method: method,
          corners: [
            for (final (index, source) in sources.indexed)
              ParcelCorner(position: rectangle[index], source: source),
          ],
        );
    const manual = ManualSource();
    const one = PhotoSource('1');
    const two = PhotoSource('2');
    const three = PhotoSource('3');
    final parcel = build(ParcelMethod.photo, [one, two, three]);
    expect([for (final c in parcel.corners) c.source], [one, two, three]);
    // Sudut Gambar Manual boleh ditempelkan ke foto, sebagian atau semuanya.
    for (final sources in [
      [manual, manual, one],
      [one, two, three],
    ]) {
      final mixed = build(ParcelMethod.manual, sources);
      expect(mixed.method, ParcelMethod.manual);
      expect([for (final c in mixed.corners) c.source], sources);
    }
    for (final (method, sources) in [
      (ParcelMethod.manual, [manual, one, one]),
      (ParcelMethod.manual, [manual, manual, const PhotoSource(null)]),
      (ParcelMethod.photo, [one, two, manual]),
      // Foto yang sama dua kali.
      (ParcelMethod.photo, [one, two, one]),
      // Foto yang sudah dihapus tidak bisa menjadi asal bidang baru.
      (ParcelMethod.photo, [one, two, const PhotoSource(null)]),
    ]) {
      expect(
        () => build(method, sources),
        throwsA(ParcelFailure.invalidSource),
      );
    }
  });

  test('foto dokumentasi terpisah dari asal sudut dan tidak bisa diubah', () {
    final chosen = {'foto-1'};
    final parcel = NewParcel(
      id: 'a',
      name: 'Kebun',
      method: ParcelMethod.manual,
      corners: newParcel().corners,
      documentation: chosen,
    );
    chosen.clear();
    expect(parcel.documentation, {'foto-1'});
    expect(parcel.documentation.clear, throwsUnsupportedError);
    expect(
      parcel.corners.map((corner) => corner.source),
      everyElement(const ManualSource()),
    );
    expect(newParcel().documentation, isEmpty);
  });
}
