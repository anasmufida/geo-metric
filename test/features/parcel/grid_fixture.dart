import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_transformer.dart';
import 'package:geo_metric/features/geotag/domain/models/new_photo.dart';
import 'package:geo_metric/features/parcel/domain/models/new_parcel.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_corner.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_method.dart';
import 'package:geo_metric/features/parcel/domain/models/photo_candidate.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';

import '../../core/geospatial/shapes.dart';
import '../geotag/sample_photos.dart';

// Letak dalam meter dari sudut A di petak TM-3 49.1, diubah ke WGS84.
// Angkanya meter grid, bukan derajat dan bukan hasil pengukuran.
GeographicCoordinate grid(double east, double north) =>
    Tm3Transformer.unproject(at(293800 + east, 648600 + north));

// Persegi panjang A, B, C, D: 9.600 meter persegi, keliling 400 meter.
final gridParcel = [for (final (east, north) in rectangle) grid(east, north)];

// Lima foto: dalam, luar, tepat di sisi, tepat di sudut, dalam.
const gridSpots = [
  (60.0, 40.0),
  (150.0, 40.0),
  (120.0, 40.0),
  (0.0, 0.0),
  (30.0, 70.0),
];

// Letak kelima foto dalam WGS84.
final gridPhotos = [for (final (east, north) in gridSpots) grid(east, north)];

// Asal sudut dari foto contoh, beserta keterangan yang disalin.
PhotoSource sourceOf(int number) => PhotoSource(
  photoId(number),
  accuracy: 3.4,
  capturedAt: sampleTime.add(Duration(minutes: number)),
);

// Calon dari sebuah letak.
PhotoCandidate candidateAt(int number, GeographicCoordinate position) =>
    PhotoCandidate(
      photoId: photoId(number),
      number: number,
      name: 'Titik foto $number',
      position: position,
      accuracy: 3.4,
      capturedAt: sampleTime.add(Duration(minutes: number)),
      fileName: '${photoId(number)}.jpg',
    );

// Foto contoh yang siap disimpan di sebuah letak.
NewPhoto photoAt(int number, GeographicCoordinate position) => newPhoto(
  number,
  fix: deviceFix(latitude: position.latitude, longitude: position.longitude),
);

// Bidang persegi panjang dengan foto dokumentasi menurut nomornya.
NewParcel documentedParcel({
  String id = 'a',
  Set<int> photos = const {},
  // Nomor foto yang menjadi asal sudut, menurut urutan sudutnya.
  Map<int, int> sources = const {},
}) => NewParcel(
  id: id,
  name: 'Kebun Sleman',
  method: ParcelMethod.manual,
  corners: [
    for (final (index, position) in gridParcel.indexed)
      ParcelCorner(
        position: position,
        source: switch (sources[index]) {
          null => const ManualSource(),
          final number => sourceOf(number),
        },
      ),
  ],
  documentation: {for (final number in photos) photoId(number)},
);
