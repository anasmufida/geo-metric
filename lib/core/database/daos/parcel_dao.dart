import 'package:drift/drift.dart';

import '../app_database.dart';
import '../database_failure.dart';

part 'parcel_dao.g.dart';

// Semua perintah SQL untuk bidang dan sudutnya.
@DriftAccessor(include: {'parcel_queries.drift'})
class ParcelDao extends DatabaseAccessor<AppDatabase> with _$ParcelDaoMixin {
  // Database wajib dikirim.
  ParcelDao(super.attachedDatabase);

  // Menyimpan bidang dan semua sudutnya, atau tidak sama sekali.
  Future<void> insertParcel(ParcelRow parcel, List<ParcelVertexRow> vertices) =>
      transaction(() async {
        // Percobaan ulang setelah berhasil tidak membuat bidang kedua.
        final saved = await (select(
          parcels,
        )..where((row) => row.id.equals(parcel.id))).getSingleOrNull();
        if (saved != null) return;
        await _checkPhotos(vertices);
        // Induk lebih dulu, karena setiap sudut menunjuk ke bidangnya.
        await into(parcels).insert(parcel);
        await batch((batch) => batch.insertAll(parcelVertices, vertices));
      });

  // Memastikan semua titik foto asal masih ada, di dalam transaksi yang sama.
  Future<void> _checkPhotos(List<ParcelVertexRow> vertices) async {
    final ids = {for (final vertex in vertices) ?vertex.sourcePhotoId};
    if (ids.isEmpty) return;
    final found = await photoIdsIn(ids.toList()).get();
    if (found.length != ids.length) throw DatabaseFailure.missingReference;
  }

  // Menghapus satu bidang. SQLite ikut menghapus sudutnya, bukan fotonya.
  Future<int> deleteParcelById(String id) =>
      (delete(parcels)..where((row) => row.id.equals(id))).go();
}
