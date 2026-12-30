# ADR-011: Berkas foto: folder aplikasi dan galeri

**Status:** Pending Validation. Bahan diskusi, belum disetujui dan belum diterapkan.

**Catatan Phase 07:** sebagai keputusan implementasi sementara, foto bertulisan disimpan di folder pribadi aplikasi saja, tanpa salinan galeri dan tanpa foto asli. Lihat [Penyimpanan foto](../photo-storage.md). Keputusan ini masih menunggu persetujuan.

## Permasalahan

Di mana foto asli disimpan?

## Konteks

Desain menyebut galeri HP (19.02, 19.06). Kode lama menyimpan di folder aplikasi. Laporan membutuhkan foto.

## Alternatif solusi

1. **Folder aplikasi saja**
2. **Galeri saja**
3. **Salinan kerja dan foto galeri**

## Cara kerja setiap alternatif

1. **Folder aplikasi saja.** Foto hanya terlihat di GeoMetric.
2. **Galeri saja.** Foto disimpan lewat MediaStore.
3. **Salinan kerja dan foto galeri.** Salinan kecil untuk aplikasi, foto penuh di galeri.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Terlindung dan mudah dikelola | Teks tentang galeri menjadi salah, dan foto hilang saat aplikasi dihapus |
| 2 | Hemat ruang | Laporan rusak bila pengguna menghapus foto di galeri |
| 3 | Laporan tetap utuh, teks desain benar | Ruang lebih besar, dua hal harus dihapus |

## Trade-off

Ruang penyimpanan ditukar dengan ketahanan laporan.

## Rekomendasi

Alternatif 3.

## Alasan rekomendasi

Satu-satunya pilihan yang membuat kalimat pada 19.02 dan 19.08 benar.

## Risiko

Menghapus foto galeri dapat memerlukan dialog sistem. Aplikasi dapat mengelola media miliknya sendiri mulai Android 10, tetapi media milik aplikasi lain butuh persetujuan [P-54].

## Hal yang perlu divalidasi

- Simpan dan hapus di versi Android HP uji
- Kepemilikan foto setelah aplikasi dipasang ulang
- Isi EXIF lokasi

## Referensi

[P-54]. Rincian di [references.md](../references.md).
