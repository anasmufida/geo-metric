import 'package:drift/drift.dart';

import 'app_database.steps.dart';
import 'database_failure.dart';

part 'app_database.g.dart';

// Database lokal aplikasi. Hanya ada satu selama aplikasi berjalan.
@DriftDatabase(include: {'tables/parcels.drift', 'tables/photo_points.drift'})
class AppDatabase extends _$AppDatabase {
  // Penghubung ke berkas atau memori dikirim dari luar, supaya bisa dites.
  AppDatabase(super.executor);

  // Nomor bentuk tabel. Naik setiap tabel berubah.
  @override
  int get schemaVersion => 6;

  // Yang dikerjakan saat database dibuka.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Pemasangan baru: semua tabel dibuat, atau tidak sama sekali.
    onCreate: (migrator) => transaction(migrator.createAll),
    // Data tidak pernah dihapus untuk menyesuaikan bentuk tabel.
    onUpgrade: (migrator, from, to) async {
      // Berkas dari aplikasi yang lebih baru tidak disentuh.
      if (from > to) throw DatabaseFailure.newerVersion;
      if (from < 1) throw DatabaseFailure.migrationMissing;
      // Semua langkah berhasil, atau database tetap seperti semula.
      await transaction(() => _upgrade(migrator, from, to));
    },
    // SQLite mematikan pemeriksaan relasi di setiap sambungan baru.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  // Mengambil keterangan dari foto asal yang masih ada. Letaknya harus persis
  // sama, supaya terbukti sudutnya disalin dari foto itu. Selain itu kosong.
  static Expression<T> _fromSourcePhoto<T extends Object>(String column) =>
      CustomExpression<T>(
        '(SELECT photo_points.$column FROM photo_points '
        'WHERE photo_points.id = parcel_vertices.source_photo_id '
        'AND photo_points.latitude = parcel_vertices.latitude '
        'AND photo_points.longitude = parcel_vertices.longitude)',
      );

  // Langkah dari setiap versi ke versi berikutnya.
  static final _upgrade = stepByStep(
    // Versi 2 hanya menambah tabel titik foto. Tabel bidang tidak disentuh.
    from1To2: (migrator, schema) async {
      await migrator.createTable(schema.photoPoints);
      await migrator.create(schema.ixPhotoPointsCaptured);
    },
    // Versi 3 mencatat asal setiap sudut. Tabel sudut disusun ulang, supaya
    // kolom asal tidak punya nilai bawaan. Koordinat disalin apa adanya.
    from2To3: (migrator, schema) async {
      final vertices = schema.parcelVertices;
      await migrator.alterTable(
        TableMigration(
          vertices,
          newColumns: [vertices.sourceType, vertices.sourcePhotoId],
          // Semua sudut lama ditandai di peta.
          columnTransformer: {
            vertices.sourceType: const Constant('manual'),
            vertices.sourcePhotoId: const Constant<String>(null),
          },
        ),
      );
      await migrator.create(schema.ixParcelVerticesPhoto);
      // Batalkan semuanya jika ada sudut yang kehilangan bidangnya.
      final broken = await migrator.database
          .customSelect('PRAGMA foreign_key_check(parcel_vertices)')
          .get();
      if (broken.isNotEmpty) throw DatabaseFailure.corrupt;
    },
    // Versi 4 hanya menambah tabel foto dokumentasi, dan dibiarkan kosong.
    // Bidang lama tidak pernah ditautkan ke foto tanpa pilihan pengguna.
    from3To4: (migrator, schema) async {
      await migrator.createTable(schema.parcelPhotos);
      await migrator.create(schema.ixParcelPhotosPhoto);
    },
    // Versi 5 menyalin akurasi dan waktu foto asal ke setiap sudut. Tabel
    // disusun ulang karena aturan antarkolomnya ikut berubah.
    from4To5: (migrator, schema) async {
      final vertices = schema.parcelVertices;
      await migrator.alterTable(
        TableMigration(
          vertices,
          newColumns: [vertices.sourceAccuracyM, vertices.sourceCapturedAt],
          columnTransformer: {
            vertices.sourceAccuracyM: _fromSourcePhoto('accuracy_m'),
            vertices.sourceCapturedAt: _fromSourcePhoto('captured_at'),
          },
        ),
      );
      // Batalkan semuanya jika ada rujukan yang rusak.
      final broken = await migrator.database
          .customSelect('PRAGMA foreign_key_check(parcel_vertices)')
          .get();
      if (broken.isNotEmpty) throw DatabaseFailure.corrupt;
    },
    // Versi 6 menampung Estimasi Objek. Kedua tabel disusun ulang karena
    // aturan antarkolomnya ikut berubah. Tidak ada angka lama yang berubah.
    from5To6: (migrator, schema) async {
      final photos = schema.photoPoints;
      await migrator.alterTable(
        TableMigration(
          photos,
          // Foto lama adalah GPS langsung, jadi catatan estimasinya kosong.
          newColumns: [
            photos.deviceLatitude,
            photos.deviceLongitude,
            photos.lensHeightM,
            photos.depressionDeg,
            photos.distanceM,
            photos.magneticHeadingDeg,
            photos.declinationDeg,
            photos.trueHeadingDeg,
            photos.convergenceDeg,
            photos.gridHeadingDeg,
            photos.offsetEpsg,
            photos.compassQuality,
            photos.headingErrorDeg,
            photos.aimedAt,
            photos.offsetStatus,
            photos.offsetVersion,
          ],
        ),
      );
      final vertices = schema.parcelVertices;
      await migrator.alterTable(
        TableMigration(
          vertices,
          newColumns: [vertices.sourceMethod],
          // Sampai versi 5 tabel foto menolak cara selain direct, jadi asal
          // sudut lama terbukti, termasuk yang fotonya sudah dihapus.
          columnTransformer: {
            vertices.sourceMethod: const CustomExpression<String>(
              "CASE source_type WHEN 'photo' THEN 'direct' END",
            ),
          },
        ),
      );
      // Batalkan semuanya jika ada rujukan yang rusak di tabel mana pun.
      final broken = await migrator.database
          .customSelect('PRAGMA foreign_key_check')
          .get();
      if (broken.isNotEmpty) throw DatabaseFailure.corrupt;
    },
  );
}
