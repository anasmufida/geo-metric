import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

// Nama berkas database di penyimpanan pribadi aplikasi.
const databaseFileName = 'geometric.sqlite';

// Membuka berkas saat pertama kali dibutuhkan, di luar isolate tampilan.
QueryExecutor openDatabaseFile([
  Future<File> Function() locate = locateDatabaseFile,
]) =>
    LazyDatabase(() async => NativeDatabase.createInBackground(await locate()));

// Folder data pribadi aplikasi, dipakai database dan berkas foto.
// Tidak terlihat aplikasi lain dan tidak dibersihkan seperti cache.
Future<Directory> locateDataFolder() => getApplicationSupportDirectory();

// Folder cache pribadi aplikasi untuk berkas ekspor. Sistem boleh
// membersihkannya, dan isinya tidak ikut dicadangkan.
Future<Directory> locateExportRoot() => getTemporaryDirectory();

// Letak berkas database.
Future<File> locateDatabaseFile() async {
  final folder = await locateDataFolder();
  return File('${folder.path}/$databaseFileName');
}
