# ADR-018: Berkas dulu, database kemudian

**Status:** Proposed. Bahan diskusi, belum disetujui dan belum diterapkan.

**Catatan Phase 07:** sebagai keputusan implementasi sementara, urutannya berkas sementara, berkas akhir, lalu data. Sisa berkas dirapikan setelah 1 hari. Lihat [Penyimpanan foto](../photo-storage.md). Keputusan ini masih menunggu persetujuan.

## Permasalahan

Urutan mana yang aman saat berkas dan database tidak dapat disimpan bersamaan?

## Konteks

Satu jepretan menghasilkan berkas foto dan satu baris data. Transaksi SQLite hanya mencakup database [P-53].

## Alternatif solusi

1. **Database dulu**
2. **Berkas dulu**
3. **Foto disimpan di dalam database**

## Cara kerja setiap alternatif

1. **Database dulu.** Baris dibuat, lalu berkas ditulis.
2. **Berkas dulu.** Berkas ditulis, lalu baris dibuat. Bila gagal, berkas dihapus.
3. **Foto disimpan di dalam database.** Foto menjadi BLOB.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Identitas tersedia lebih awal | Gagal di tengah meninggalkan titik tanpa foto |
| 2 | Sisa kegagalan tidak berbahaya | Perlu membersihkan berkas yatim |
| 3 | Satu transaksi | Database membesar dan sulit dibagikan |

## Trade-off

Kebersihan penyimpanan ditukar dengan keutuhan bukti. Berkas berlebih lebih baik daripada bukti yang hilang.

## Rekomendasi

Alternatif 2, ditambah pembersihan berkas yatim saat aplikasi dibuka.

## Alasan rekomendasi

Memenuhi BR-01: hitungan naik hanya setelah keduanya berhasil.

## Risiko

Pembersihan menghapus berkas yang sedang ditulis. Karena itu hanya berkas berumur lebih dari satu hari yang dihapus.

## Hal yang perlu divalidasi

- Perilaku saat penyimpanan penuh (T-55)
- Perilaku saat aplikasi dimatikan paksa

## Referensi

[P-53]. Rincian di [references.md](../references.md).
