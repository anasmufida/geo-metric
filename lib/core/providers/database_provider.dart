import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_connection.dart';

// Satu database untuk seluruh aplikasi. Diganti database memori saat tes.
// Tidak dibuang saat halaman ditutup, hanya saat dibuka ulang setelah gagal.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(openDatabaseFile());
  ref.onDispose(database.close);
  return database;
});
