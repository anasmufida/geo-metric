import 'package:drift/drift.dart';

import '../app_database.dart';

part 'photo_dao.g.dart';

// Semua perintah SQL untuk titik foto.
@DriftAccessor(include: {'photo_queries.drift'})
class PhotoDao extends DatabaseAccessor<AppDatabase> with _$PhotoDaoMixin {
  // Database wajib dikirim.
  PhotoDao(super.attachedDatabase);

  // Menyimpan satu titik dengan nomor berikutnya.
  Future<void> insertPhoto(PhotoPointRow Function(int number) build) =>
      // Nomor dibaca dan dipakai dalam satu transaksi, supaya tidak ganda.
      transaction(() async {
        final number = await nextPhotoNumber().getSingle();
        await into(photoPoints).insert(build(number));
      });

  // Menghapus satu titik. SQLite mengosongkan rujukan di sudut bidang dan
  // menghapus relasi dokumentasinya, sedangkan koordinat sudutnya tetap.
  Future<int> deletePhotoById(String id) =>
      (delete(photoPoints)..where((row) => row.id.equals(id))).go();
}
