import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

// Pembuat pengambil tile. Bisa diganti saat tes agar tidak memakai internet.
typedef TileProviderFactory = TileProvider Function();

// Pengaturan peta yang dipakai bersama oleh semua fitur.
abstract final class MapConfig {
  // Titik tengah awal: Pontianak. Ini bukan posisi pengguna.
  static const initialCenter = LatLng(-0.0263, 109.3425);

  // Perbesaran awal, kira-kira selebar satu kawasan kota.
  static const initialZoom = 15.0;

  // Perbesaran terkecil, agar peta tidak mengecil menjadi titik.
  static const minZoom = 3.0;

  // Kunci Esri dikirim saat build, tidak pernah ditulis di kode.
  static const esriApiKey = String.fromEnvironment('ESRI_API_KEY');

  // Nama aplikasi yang dikirim ke server tile, sesuai syarat OpenStreetMap.
  static const userAgent = 'GeoMetric/1.0 (Flutter mobile GIS)';

  // Ukuran cache di HP, 100 MB.
  static const cacheSize = 100 * 1000 * 1000;

  // Batas waktu memuat satu tile.
  static const tileTimeout = Duration(seconds: 15);
}
