// Kotak hitam dan putih satu kode QR, belum terikat cara menggambarnya.
class QrMatrix {
  // Isi teks dan kotaknya wajib dikirim.
  QrMatrix({required this.data, required List<List<bool>> rows})
    : rows = List.unmodifiable(rows.map(List<bool>.unmodifiable));

  // Tepi putih minimal di sekeliling kode, dalam satuan kotak.
  static const quietZone = 4;

  // Teks yang terbaca pemindai.
  final String data;

  // True berarti hitam, dari baris paling atas.
  final List<List<bool>> rows;

  // Jumlah kotak satu sisi beserta tepi putihnya.
  int get side => rows.length + quietZone * 2;

  // Deretan kotak hitam yang bersambung: kolom, baris, dan panjangnya.
  // Digambar sekaligus supaya tidak ada celah di antara kotak.
  Iterable<(int, int, int)> get runs sync* {
    for (final (y, row) in rows.indexed) {
      for (var x = 0; x < row.length; x++) {
        if (!row[x]) continue;
        final start = x;
        while (x < row.length && row[x]) {
          x++;
        }
        yield (start + quietZone, y + quietZone, x - start);
      }
    }
  }
}

// Isi terlalu panjang untuk satu kode QR. Tidak pernah dipotong diam-diam.
class QrTooLong implements Exception {
  const QrTooLong();
}
