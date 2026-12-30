import 'dart:math';

import '../models/geographic_coordinate.dart';
import '../models/geospatial_failure.dart';

// Zona yang dipakai semua sudut satu bidang.
typedef ZoneSelection = ({Tm3Zone zone, bool crossesBoundary});

// Enam belas zona TM-3 Indonesia, dari barat ke timur.
enum Tm3Zone {
  zone46_2('46.2'),
  zone47_1('47.1'),
  zone47_2('47.2'),
  zone48_1('48.1'),
  zone48_2('48.2'),
  zone49_1('49.1'),
  zone49_2('49.2'),
  zone50_1('50.1'),
  zone50_2('50.2'),
  zone51_1('51.1'),
  zone51_2('51.2'),
  zone52_1('52.1'),
  zone52_2('52.2'),
  zone53_1('53.1'),
  zone53_2('53.2'),
  zone54_1('54.1');

  // Nama resmi zona wajib dikirim.
  const Tm3Zone(this.code);

  // Nama zona: nomor UTM, lalu 1 untuk barat atau 2 untuk timur.
  final String code;

  // Lebar satu zona dalam derajat.
  static const width = 3.0;

  // Lintang asal proyeksi dalam derajat.
  static const latitudeOfOrigin = 0.0;

  // Skala di meridian tengah.
  static const scaleFactor = 0.9999;

  // Nilai easting di meridian tengah dalam meter.
  static const falseEasting = 200000.0;

  // Nilai northing di khatulistiwa dalam meter.
  static const falseNorthing = 1500000.0;

  // Batas barat zona pertama dalam derajat.
  static const _firstWest = 93.0;

  // Batas timur wilayah Papua, sedikit melewati 141 derajat.
  static const _lastEast = 141.01;

  // Batas selatan dan utara wilayah darat dan laut Indonesia.
  static const _south = -13.95;
  static const _north = 7.79;

  // Kode EPSG, berurutan mulai dari zona paling barat.
  int get epsg => 23830 + index;

  // Batas barat zona dalam derajat, termasuk zona ini.
  double get west => _firstWest + width * index;

  // Batas timur zona dalam derajat, sudah milik zona berikutnya.
  double get east => west + width;

  // Garis bujur di tengah zona dalam derajat.
  double get centralMeridian => west + width / 2;

  // Memilih zona untuk satu titik.
  static Tm3Zone forCoordinate(GeographicCoordinate point) {
    _checkIndonesia(point);
    return _forLongitude(point.longitude);
  }

  // Memilih satu zona untuk semua sudut bidang.
  static ZoneSelection forVertices(Iterable<GeographicCoordinate> vertices) {
    if (vertices.isEmpty) throw GeospatialFailure.noVertices;
    vertices.forEach(_checkIndonesia);
    final longitudes = vertices.map((point) => point.longitude);
    final west = longitudes.reduce(min);
    final east = longitudes.reduce(max);
    // Tengah rentang bujur tidak memerlukan pusat bidang maupun urutan sudut.
    final zone = _forLongitude((west + east) / 2);
    return (
      zone: zone,
      // Beri tahu pemanggil jika ada sudut di zona tetangga.
      crossesBoundary: _forLongitude(west) != _forLongitude(east),
    );
  }

  // Menolak titik di luar wilayah kerja.
  static void _checkIndonesia(GeographicCoordinate point) {
    if (point.longitude < _firstWest ||
        point.longitude > _lastEast ||
        point.latitude < _south ||
        point.latitude > _north) {
      throw GeospatialFailure.outsideIndonesia;
    }
  }

  // Bujur tepat di garis batas masuk ke zona sebelah timur.
  static Tm3Zone _forLongitude(double longitude) {
    final index = ((longitude - _firstWest) / width).floor();
    // Sisa wilayah Papua setelah 141 derajat tetap di zona terakhir.
    return values[min(index, values.length - 1)];
  }
}
