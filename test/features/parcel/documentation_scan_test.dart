import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/geometry/point_in_polygon.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_zone.dart';
import 'package:geo_metric/features/parcel/domain/documentation_policy.dart';
import 'package:geo_metric/features/parcel/domain/models/documentation_scan.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_failure.dart';
import 'package:geo_metric/features/parcel/domain/models/photo_candidate.dart';

import '../geotag/sample_photos.dart';
import 'grid_fixture.dart';

void main() {
  final photos = [
    for (final (index, position) in gridPhotos.indexed)
      candidateAt(index + 1, position),
  ];

  DocumentationScan scan({
    List<GeographicCoordinate>? vertices,
    List<PhotoCandidate>? among,
    Tm3Zone zone = Tm3Zone.zone49_1,
    Set<String> linkedIds = const {},
  }) => DocumentationScan.of(
    vertices: vertices ?? gridParcel,
    zone: zone,
    photos: among ?? photos,
    linkedIds: linkedIds,
  );

  Map<int, PointLocation> placesOf(DocumentationScan result) => {
    for (final candidate in result.candidates)
      candidate.photo.number: candidate.location,
  };

  const expected = {
    1: PointLocation.inside,
    3: PointLocation.boundary,
    4: PointLocation.boundary,
    5: PointLocation.inside,
  };

  test('dari lima foto, empat menjadi calon', () {
    final result = scan();
    expect(placesOf(result), expected);
    expect(result.outsideCount, 1);
    expect(result.failedCount, 0);
  });

  test('arah batas dan sudut awal tidak mengubah hasil', () {
    expect(placesOf(scan(vertices: gridParcel.reversed.toList())), expected);
    expect(
      placesOf(scan(vertices: [...gridParcel.skip(2), ...gridParcel.take(2)])),
      expected,
    );
  });

  test('urutan daftar foto dipertahankan', () {
    expect([for (final c in scan().candidates) c.photo.number], [1, 3, 4, 5]);
    expect(
      [
        for (final c in scan(among: photos.reversed.toList()).candidates)
          c.photo.number,
      ],
      [5, 4, 3, 1],
    );
  });

  test('cekungan bidang bukan bagian dalam', () {
    // Bentuk L tanpa pojok timur laut.
    final letterL = [
      for (final (east, north) in const [
        (0.0, 0.0),
        (120.0, 0.0),
        (120.0, 30.0),
        (40.0, 30.0),
        (40.0, 80.0),
        (0.0, 80.0),
      ])
        grid(east, north),
    ];
    // Foto 1 (60, 40) dan foto 3 (120, 40) kini di luar.
    final result = scan(vertices: letterL);
    expect(placesOf(result), {
      4: PointLocation.boundary,
      5: PointLocation.inside,
    });
    expect(result.outsideCount, 3);
  });

  test('batas hanya menampung pembulatan, bukan akurasi GPS', () {
    final near = [
      candidateAt(1, grid(120.005, 40)),
      candidateAt(2, grid(120.02, 40)),
      candidateAt(3, grid(123, 40)),
    ];
    final result = scan(among: near);
    expect(placesOf(result), {1: PointLocation.boundary});
    expect(result.outsideCount, 2);
  });

  test('foto yang terlalu jauh dihitung gagal, bukan di luar', () {
    final result = scan(
      among: [
        ...photos,
        candidateAt(9, deviceFix(latitude: -2.5, longitude: 140.7).position),
      ],
    );
    expect(placesOf(result), expected);
    expect(result.outsideCount, 1);
    expect(result.failedCount, 1);
  });

  test('zona tersimpan dipakai apa adanya', () {
    // Zona sebelah tetap menghasilkan letak yang sama untuk foto yang jelas.
    final result = scan(
      zone: Tm3Zone.zone49_2,
      among: [photos[0], photos[1], photos[4]],
    );
    expect(placesOf(result).keys, [1, 5]);
  });

  test('foto yang sudah tertaut ditandai, tidak dihilangkan', () {
    final result = scan(linkedIds: {photoId(3)});
    expect(
      {for (final c in result.candidates) c.photo.number: c.isLinked},
      {1: false, 3: true, 4: false, 5: false},
    );
  });

  test('foto di letak yang sama tetap dua calon', () {
    final result = scan(among: [photos[0], candidateAt(8, gridPhotos[0])]);
    expect(result.candidates, hasLength(2));
  });

  test('tanpa foto hasilnya kosong, bidang rusak dilaporkan', () {
    expect(scan(among: const []).candidates, isEmpty);
    final [a, b, c, d] = gridParcel;
    for (final vertices in [
      [a, b],
      [a, c, b, d],
      [a, b, deviceFix(latitude: 5, longitude: 95).position],
    ]) {
      expect(
        () => scan(vertices: vertices),
        throwsA(ParcelFailure.invalidBoundary),
      );
    }
  });

  test('aturan sementara: dalam dan batas ditawarkan, luar tidak', () {
    expect(
      {for (final place in PointLocation.values) place: canDocument(place)},
      {
        PointLocation.inside: true,
        PointLocation.outside: false,
        PointLocation.boundary: true,
      },
    );
  });
}
