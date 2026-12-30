import '../../geospatial/orientation/device_attitude.dart';

// Mutu kompas menurut sistem. Bukan ukuran dalam derajat.
enum OrientationAccuracy {
  // Sistem tidak memberi keterangan.
  unknown,
  // Kompas perlu dikalibrasi.
  unreliable,
  // Mutu rendah, sedang, dan tinggi.
  low,
  medium,
  high,
}

// Satu bacaan orientasi HP terhadap utara magnetik.
// Bacaan yang isinya tidak sah tetap dikirim, supaya pemakainya tahu.
class OrientationSample {
  // Semua data wajib dikirim.
  const OrientationSample({
    required this.attitude,
    required this.measuredAt,
    required this.accuracy,
    required this.headingError,
  });

  // Orientasi terhadap timur, utara magnetik, dan atas. Null jika tidak sah.
  final DeviceAttitude? attitude;

  // Waktu bacaan diukur menurut jam HP, dalam UTC.
  final DateTime measuredAt;

  // Mutu kompas.
  final OrientationAccuracy accuracy;

  // Perkiraan galat arah dari sistem dalam derajat. Null jika tidak ada.
  final double? headingError;

  // Tanda bacaan boleh dihitung.
  bool get isValid => attitude != null;
}
