import '../../../core/geospatial/geometry/point_in_polygon.dart';

// Menentukan foto mana yang boleh ditawarkan sebagai dokumentasi.
// Aturan sementara ini sengaja terpisah dari perhitungan letaknya,
// jadi bisa diganti tanpa menyentuh rumus.
bool canDocument(PointLocation location) => switch (location) {
  PointLocation.inside => true,
  // Foto patok biasanya diambil tepat di batas lahan.
  PointLocation.boundary => true,
  PointLocation.outside => false,
};
