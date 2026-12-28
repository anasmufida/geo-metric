import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/map/basemap.dart';
import 'package:geo_metric/core/map/map_config.dart';

void main() {
  test('alamat OpenStreetMap sesuai ketentuan resmi', () {
    const osm = BasemapType.openStreetMap;
    expect(osm.tileUrl, 'https://tile.openstreetmap.org/{z}/{x}/{y}.png');
    expect(osm.attribution, '© OpenStreetMap contributors');
    expect(osm.creditUrl, 'openstreetmap.org/copyright');
  });

  test('alamat Esri memakai layanan berkunci dengan urutan z, y, x', () {
    const esri = BasemapType.esriWorldImagery;
    expect(
      esri.tileUrl,
      'https://ibasemaps-api.arcgis.com/arcgis/rest/services/'
      'World_Imagery/MapServer/tile/{z}/{y}/{x}?token={token}',
    );
    expect(esri.needsKey, isTrue);
    expect(esri.attribution, contains('Powered by Esri'));
    expect(esri.attribution, contains('Vantor, Earthstar Geographics'));
  });

  test('batas perbesaran sesuai citra yang tersedia', () {
    expect(BasemapType.openStreetMap.maxZoom, 19);
    expect(BasemapType.esriWorldImagery.maxZoom, 19);
  });

  test('kunci tidak ikut di kode dan kosong secara bawaan', () {
    expect(MapConfig.esriApiKey, isEmpty);
  });

  test('hanya OpenStreetMap yang ditawarkan selama Esri ditunda', () {
    expect(BasemapType.offered, [BasemapType.openStreetMap]);
  });

  test('Esri hanya tersedia jika ada kunci', () {
    expect(BasemapType.openStreetMap.isAvailable(''), isTrue);
    expect(BasemapType.esriWorldImagery.isAvailable(''), isFalse);
    expect(BasemapType.esriWorldImagery.isAvailable('kunci'), isTrue);
  });

  test('perbesaran awal berada di dalam batas semua peta', () {
    for (final type in BasemapType.values) {
      expect(MapConfig.initialZoom, lessThanOrEqualTo(type.maxZoom));
    }
    expect(MapConfig.initialZoom, greaterThan(MapConfig.minZoom));
  });

  test('permintaan tile memakai nama aplikasi sendiri', () {
    expect(MapConfig.userAgent, startsWith('GeoMetric/'));
    expect(MapConfig.userAgent, isNot(contains('com.example')));
  });
}
