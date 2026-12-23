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
  int get schemaVersion => 3;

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
  );
}
