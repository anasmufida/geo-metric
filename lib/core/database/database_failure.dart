import 'package:drift/drift.dart';
import 'package:drift/isolate.dart';
import 'package:sqlite3/common.dart';

// Penyebab database gagal dipakai, tanpa isi perintah SQL.
enum DatabaseFailure implements Exception {
  // Ruang penyimpanan HP habis.
  storageFull,
  // Database sedang dikunci proses lain.
  busy,
  // Isi berkas rusak atau bukan database.
  corrupt,
  // Berkas dibuat aplikasi yang lebih baru.
  newerVersion,
  // Bentuk tabel lama belum punya langkah pembaruan.
  migrationMissing,
  // Data melanggar aturan tabel.
  constraint,
  // Data menunjuk baris lain yang sudah tidak ada.
  missingReference,
  // Bidang yang akan diubah sudah tidak ada.
  missingParent,
  // Foto dokumentasi yang dipilih sudah tidak ada.
  missingAttachment,
  // Berkas tidak bisa dibuka, dibaca, atau ditulis.
  unavailable;

  // Mengenali penyebab dari kesalahan Drift atau SQLite.
  static DatabaseFailure from(Object error) => switch (error) {
    DatabaseFailure() => error,
    // Kesalahan dari isolate database dibungkus lebih dulu.
    DriftRemoteException(:final remoteCause) => from(remoteCause),
    DriftWrappedException(:final cause?) => from(cause),
    // SQLite sudah membatalkan transaksi sendiri, misalnya saat ruang habis.
    CouldNotRollBackException(:final cause) => from(cause),
    // Kode hasil utama dari dokumentasi SQLite.
    SqliteException(:final resultCode) => switch (resultCode) {
      5 || 6 => busy,
      11 || 26 => corrupt,
      13 => storageFull,
      19 => constraint,
      _ => unavailable,
    },
    _ => unavailable,
  };
}
