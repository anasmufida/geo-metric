import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/features/parcel/domain/models/new_parcel.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_corner.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_method.dart';
import 'package:geo_metric/features/parcel/domain/models/photo_candidate.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';

import '../geotag/sample_photos.dart';

// Persegi panjang 120 kali 80 meter di TM-3 49.1.
// A(0,0), B(120,0), C(120,80), D(0,80) dari asal E 293800, N 648600.
// Diubah ke WGS84 oleh PROJ 9.8.1 lewat pyproj 3.8.0, bukan oleh aplikasi.
final cornerA = photoCorners[0];
final cornerB = photoCorners[1];
final cornerC = photoCorners[2];
final cornerD = photoCorners[3];
final photoCorners = [
  for (final (latitude, longitude) in const [
    (-7.699264637855227, 110.35028877750227),
    (-7.699262479032974, 110.35137648501687),
    (-7.698539121875508, 110.35137504140623),
    (-7.698541280492574, 110.35028733573542),
  ])
    GeographicCoordinate(latitude: latitude, longitude: longitude),
];

// Titik foto yang bisa dipilih, bernomor mulai dari 1.
final photoCandidates = [
  for (final (index, position) in photoCorners.indexed)
    PhotoCandidate(
      photoId: photoId(index + 1),
      number: index + 1,
      name: 'Titik foto ${index + 1}',
      position: position,
      accuracy: 3.4,
      capturedAt: sampleTime.add(Duration(minutes: index + 1)),
      fileName: '${photoId(index + 1)}.jpg',
    ),
];

// Bidang dari titik foto menurut nomor fotonya.
NewParcel photoParcel({
  String id = 'a',
  List<int> numbers = const [1, 2, 3, 4],
}) => NewParcel(
  id: id,
  name: 'Kebun Foto',
  method: ParcelMethod.photo,
  corners: [
    for (final number in numbers)
      ParcelCorner(
        position: photoCorners[number - 1],
        source: PhotoSource(
          photoId(number),
          accuracy: 3.4,
          capturedAt: sampleTime.add(Duration(minutes: number)),
        ),
      ),
  ],
);
