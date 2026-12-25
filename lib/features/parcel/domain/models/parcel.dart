import '../../../../core/geospatial/models/geographic_coordinate.dart';
import 'parcel_corner.dart';
import 'parcel_measurement.dart';
import 'parcel_method.dart';

// Isi ringkas bidang tersimpan, cukup untuk daftar.
class ParcelSummary {
  // Semua data wajib dikirim.
  const ParcelSummary({
    required this.id,
    required this.name,
    required this.method,
    required this.measurement,
    required this.vertexCount,
    required this.createdAt,
    required this.updatedAt,
  });

  // Identitas yang tidak pernah berubah.
  final String id;

  // Nama dari pengguna, boleh sama dengan bidang lain.
  final String name;

  // Cara bidang dibuat.
  final ParcelMethod method;

  // Ukuran saat bidang disimpan.
  final ParcelMeasurement measurement;

  // Jumlah sudut.
  final int vertexCount;

  // Waktu dibuat dalam UTC.
  final DateTime createdAt;

  // Waktu nama terakhir diubah dalam UTC.
  final DateTime updatedAt;
}

// Bidang tersimpan beserta batasnya.
class Parcel {
  // Salin daftar sudut supaya tidak bisa diubah dari luar.
  Parcel({required this.summary, required List<ParcelCorner> corners})
    : corners = List.unmodifiable(corners);

  // Isi ringkas.
  final ParcelSummary summary;

  // Sudut beserta asalnya menurut urutan batas, tanpa sudut penutup.
  final List<ParcelCorner> corners;

  // Letak WGS84 semua sudut, untuk digambar.
  late final List<GeographicCoordinate> vertices = List.unmodifiable([
    for (final corner in corners) corner.position,
  ]);
}
