import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/geospatial/models/projected_coordinate.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_transformer.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';
import 'package:geo_metric/features/parcel/domain/models/new_parcel.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_corner.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_method.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';

// Persegi panjang 120 kali 80 meter di bidang TM-3, diubah ke WGS84.
final List<GeographicCoordinate> rectangle = [
  for (final (east, north) in const [
    (293800.0, 648600.0),
    (293920.0, 648600.0),
    (293920.0, 648520.0),
    (293800.0, 648520.0),
  ])
    Tm3Transformer.unproject(
      ProjectedCoordinate(
        easting: east,
        northing: north,
        zone: Tm3Zone.zone49_1,
      ),
    ),
];

// Bidang contoh yang siap disimpan.
NewParcel newParcel({
  String id = 'a',
  String name = 'Kebun Sleman',
  List<GeographicCoordinate>? vertices,
}) => NewParcel(
  id: id,
  name: name,
  method: ParcelMethod.manual,
  corners: [
    for (final position in vertices ?? rectangle)
      ParcelCorner(position: position, source: const ManualSource()),
  ],
);
