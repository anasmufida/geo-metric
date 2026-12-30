import 'geospatial_failure.dart';

// Titik di permukaan bumi dalam derajat WGS84.
class GeographicCoordinate {
  // Tolak angka yang salah, jangan diam-diam digeser ke batas.
  GeographicCoordinate({required this.latitude, required this.longitude}) {
    // NaN dan tak terhingga juga gagal di perbandingan ini.
    if (!(latitude.abs() <= 90)) throw GeospatialFailure.invalidLatitude;
    if (!(longitude.abs() <= 180)) throw GeospatialFailure.invalidLongitude;
  }

  // Lintang dalam derajat, positif di utara khatulistiwa.
  final double latitude;

  // Bujur dalam derajat, positif di timur Greenwich.
  final double longitude;

  // Dua titik sama jika kedua angkanya sama.
  @override
  bool operator ==(Object other) =>
      other is GeographicCoordinate &&
      other.latitude == latitude &&
      other.longitude == longitude;

  // Kode pembanding yang sesuai dengan aturan di atas.
  @override
  int get hashCode => Object.hash(latitude, longitude);

  // Tulisan untuk pesan tes dan pencarian masalah.
  @override
  String toString() => 'GeographicCoordinate(lat: $latitude, lon: $longitude)';
}
