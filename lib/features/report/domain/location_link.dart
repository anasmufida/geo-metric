import '../../../core/geospatial/models/geographic_coordinate.dart';

// Banyaknya desimal pada tautan. Tujuh angka setara sekitar satu sentimeter.
const linkDecimals = 7;

// Tautan pencarian Google Maps untuk satu letak, urutannya lintang lalu bujur.
// Koma wajib ditulis sebagai %2C. Tidak memakai kunci, pemendek, atau pelacak.
String mapsLink(GeographicCoordinate point) =>
    'https://www.google.com/maps/search/?api=1&query='
    '${point.latitude.toStringAsFixed(linkDecimals)}%2C'
    '${point.longitude.toStringAsFixed(linkDecimals)}';
