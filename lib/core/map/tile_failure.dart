import 'dart:async';
import 'dart:io';

import 'package:flutter/painting.dart';

// Penyebab tile gagal dimuat. Tidak menyimpan URL, supaya kunci tidak bocor.
enum TileFailure implements Exception {
  // HP tidak bisa menyambung ke server.
  network,
  // Server terlalu lama menjawab.
  timeout,
  // Kunci tidak ada, salah, atau kedaluwarsa.
  unauthorized,
  // Kunci dikenal, tetapi tidak punya hak.
  forbidden,
  // Terlalu banyak permintaan atau kuota habis.
  rateLimited,
  // Server penyedia bermasalah.
  server,
  // Penyebab lain, misalnya gambar rusak.
  unknown;

  // Mengubah kode HTTP atau kode galat Esri menjadi penyebab.
  factory TileFailure.fromCode(int code) => switch (code) {
    // 498 dan 499 adalah kode khusus Esri untuk kunci.
    401 || 498 || 499 => unauthorized,
    403 => forbidden,
    429 => rateLimited,
    >= 500 => server,
    _ => unknown,
  };

  // Mengubah galat apa pun menjadi penyebab.
  factory TileFailure.from(Object error) => switch (error) {
    TileFailure() => error,
    NetworkImageLoadException(:final statusCode) => TileFailure.fromCode(
      statusCode,
    ),
    TimeoutException() => timeout,
    // Batas waktu sambungan juga dilaporkan sebagai SocketException.
    SocketException(:final message) when message.contains('timed out') =>
      timeout,
    IOException() => network,
    _ => unknown,
  };
}
