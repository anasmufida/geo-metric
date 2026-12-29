# ADR-004: sqflite dengan tabel relasional

**Status:** Proposed. Belum disetujui.

**Catatan Phase 06:** kode memakai alternatif 2, Drift, sebagai keputusan implementasi sementara. SQL tetap terlihat karena ditulis di berkas `.drift`. Yang mengubah rekomendasi adalah kebutuhan daftar yang berubah sendiri dan pencatatan versi skema. Lihat [Database lokal](../local-database.md). Keputusan ini masih menunggu persetujuan.

## Permasalahan

Bagaimana menyimpan foto, sudut, dan bidang sehingga hubungannya tetap benar?

## Konteks

Kode lama menyimpan JSON dalam satu tabel. BR-12, BR-15, dan BR-16 adalah aturan hubungan.

## Alternatif solusi

1. **sqflite, empat tabel**
2. **Drift, empat tabel**
3. **JSON satu tabel**

## Cara kerja setiap alternatif

1. **sqflite, empat tabel.** Menulis SQL langsung, hubungan dijaga foreign key.
2. **Drift, empat tabel.** Tabel ditulis dalam Dart, kode dihasilkan otomatis.
3. **JSON satu tabel.** Seluruh objek disimpan sebagai teks.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | SQL dapat ditunjukkan, sudah dikenal | Salah nama kolom baru terlihat saat dijalankan |
| 2 | Query diperiksa saat kompilasi, migrasi terbantu | Tambah build_runner dan satu lapisan untuk dijelaskan |
| 3 | Paling cepat dibuat | Hubungan tidak dijaga, pencarian membaca semuanya |

## Trade-off

Pemeriksaan otomatis ditukar dengan keterbukaan. Untuk belajar, SQL yang terlihat lebih bernilai.

## Rekomendasi

Alternatif 1.

## Alasan rekomendasi

Hanya empat tabel. Skemanya sudah dicoba di SQLite sementara dan aturan hapus bekerja.

## Risiko

Lupa menyalakan foreign key, karena SQLite mematikannya secara bawaan [P-52].

## Hal yang perlu divalidasi

- Pilihan Anda: SQL terlihat atau pemeriksaan kompilasi
- Kebutuhan memindahkan data lama

## Referensi

[P-52], [P-53]. Rincian di [references.md](../references.md).
