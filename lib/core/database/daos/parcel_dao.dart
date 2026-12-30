import 'package:drift/drift.dart';

import '../app_database.dart';
import '../database_failure.dart';

part 'parcel_dao.g.dart';

// Semua perintah SQL untuk bidang dan sudutnya.
@DriftAccessor(include: {'parcel_queries.drift'})
class ParcelDao extends DatabaseAccessor<AppDatabase> with _$ParcelDaoMixin {
  // Database wajib dikirim.
  ParcelDao(super.attachedDatabase);

  // Menyimpan bidang, semua sudut, dan foto dokumentasinya,
  // atau tidak sama sekali.
  Future<void> insertParcel(
    ParcelRow parcel,
    List<ParcelVertexRow> vertices, {
    List<ParcelPhotoRow> documentation = const [],
  }) => transaction(() async {
    // Percobaan ulang setelah berhasil tidak membuat bidang kedua.
    if (await _hasParcel(parcel.id)) return;
    await _checkPhotos({
      for (final vertex in vertices) ?vertex.sourcePhotoId,
    }, DatabaseFailure.missingReference);
    await _checkDocumentation(documentation);
    // Induk lebih dulu, karena sudut dan relasi menunjuk ke bidangnya.
    await into(parcels).insert(parcel);
    await batch((batch) {
      batch
        ..insertAll(parcelVertices, vertices)
        ..insertAll(parcelPhotos, documentation);
    });
  });

  // Membaca bidang, sudut, dan fotonya dalam satu transaksi, supaya perubahan
  // di antara kedua perintah tidak ikut terbaca.
  Future<(List<ParcelVertexJoin>, List<PhotoPointRow>)> readRecord(String id) =>
      transaction(
        () async => (
          await parcelOutlineById(id).get(),
          await parcelDocumentation(id).get(),
        ),
      );

  // Menautkan foto ke bidang yang sudah ada, semuanya atau tidak sama sekali.
  Future<void> insertDocumentation(
    String parcelId,
    List<ParcelPhotoRow> documentation,
  ) => transaction(() async {
    if (!await _hasParcel(parcelId)) throw DatabaseFailure.missingParent;
    await _checkDocumentation(documentation);
    await batch(
      // Foto yang sudah tertaut dilewati, jadi aman diulang.
      (batch) => batch.insertAll(
        parcelPhotos,
        documentation,
        mode: InsertMode.insertOrIgnore,
      ),
    );
  });

  // Melepas satu foto. Hanya baris relasinya yang dihapus.
  Future<int> deleteDocumentation(String parcelId, String photoId) =>
      (delete(parcelPhotos)..where(
            (row) =>
                row.parcelId.equals(parcelId) & row.photoId.equals(photoId),
          ))
          .go();

  // Memeriksa apakah bidang ada.
  Future<bool> _hasParcel(String id) async =>
      await (select(
        parcels,
      )..where((row) => row.id.equals(id))).getSingleOrNull() !=
      null;

  // Memastikan semua foto dokumentasi masih ada.
  Future<void> _checkDocumentation(List<ParcelPhotoRow> rows) => _checkPhotos({
    for (final row in rows) row.photoId,
  }, DatabaseFailure.missingAttachment);

  // Memastikan semua titik foto masih ada, di dalam transaksi yang sama.
  Future<void> _checkPhotos(Set<String> ids, DatabaseFailure missing) async {
    if (ids.isEmpty) return;
    final found = await photoIdsIn(ids.toList()).get();
    if (found.length != ids.length) throw missing;
  }

  // Menghapus satu bidang. SQLite ikut menghapus sudut dan relasinya,
  // bukan titik fotonya.
  Future<int> deleteParcelById(String id) =>
      (delete(parcels)..where((row) => row.id.equals(id))).go();
}
