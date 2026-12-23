import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/database/app_database.dart';

// Database sungguhan di memori, ditutup setelah tes selesai.
AppDatabase openMemoryDatabase() {
  final database = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      // Tes widget tidak boleh meninggalkan penghitung waktu.
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(database.close);
  return database;
}

// Berkas database di folder sementara, bukan milik aplikasi.
File temporaryDatabaseFile() {
  final folder = Directory.systemTemp.createTempSync('geo_metric_db_');
  addTearDown(() => folder.deleteSync(recursive: true));
  return File('${folder.path}/uji.sqlite');
}

// Membuat SQLite menolak satu jenis perintah, seperti gagal di tengah jalan.
Future<void> failOn(AppDatabase database, String event, {String? when}) =>
    database.customStatement(
      'CREATE TEMP TRIGGER gagal BEFORE $event '
      '${when == null ? '' : 'WHEN $when '}'
      "BEGIN SELECT RAISE(ABORT, 'gagal buatan'); END",
    );

// Mengembalikan database ke keadaan normal.
Future<void> stopFailing(AppDatabase database) =>
    database.customStatement('DROP TRIGGER gagal');

// Membaca satu angka dari perintah SQL.
Future<int> count(GeneratedDatabase database, String table) async {
  final row = await database
      .customSelect('SELECT count(*) AS n FROM $table')
      .getSingle();
  return row.read<int>('n');
}
