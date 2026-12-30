import '../../geospatial/models/geographic_coordinate.dart';

// Satu posisi HP dari sistem, tanpa tipe milik plugin.
class LocationFix {
  // Akurasi dan ketinggian boleh kosong jika HP tidak mengukurnya.
  const LocationFix({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.accuracy,
    this.altitude,
  });

  // Lintang dalam derajat, positif di utara khatulistiwa.
  final double latitude;

  // Bujur dalam derajat, positif di timur Greenwich.
  final double longitude;

  // Waktu posisi diukur oleh HP, bukan waktu tombol ditekan.
  final DateTime timestamp;

  // Perkiraan ketidakpastian mendatar dalam meter. Null jika tidak diukur.
  final double? accuracy;

  // Ketinggian dalam meter. Null jika tidak diukur.
  final double? altitude;

  // Periksa apakah angkanya masuk akal.
  bool get isValid {
    final accuracy = this.accuracy;
    // Angka tidak terhingga atau NaN tidak lolos perbandingan ini.
    return latitude.abs() <= 90 &&
        longitude.abs() <= 180 &&
        // Akurasi negatif adalah tanda posisi tidak sah di iOS.
        (accuracy == null || (accuracy.isFinite && accuracy >= 0));
  }

  // Titiknya saja, untuk dihitung tanpa akurasi dan waktu.
  GeographicCoordinate get coordinate =>
      GeographicCoordinate(latitude: latitude, longitude: longitude);
}
