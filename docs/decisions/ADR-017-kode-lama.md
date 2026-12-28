# ADR-017: Kedudukan kode lama

**Status:** Proposed. Bahan diskusi, belum disetujui dan belum diterapkan.

## Permasalahan

Bagaimana kedudukan kode lama terhadap rancangan baru?

## Konteks

Kode lama berjalan, tetapi mengikuti konsep sebelum New Flow. Brief terbaru menetapkan kode lama hanya referensi tambahan dan seluruh proyek di luar `docs/` tidak boleh diubah.

## Alternatif solusi

1. **Kode lama menjadi acuan**
2. **Kode lama menjadi bahan belajar**
3. **Kode lama diabaikan**

## Cara kerja setiap alternatif

1. **Kode lama menjadi acuan.** Rancangan menyesuaikan yang sudah ada.
2. **Kode lama menjadi bahan belajar.** Rancangan mengikuti New Flow. Kode lama dibaca untuk menemukan contoh baik dan buruk.
3. **Kode lama diabaikan.** Tidak dibaca.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Perubahan sedikit | Bertentangan dengan brief, kesalahan lama ikut terbawa |
| 2 | Rancangan bebas, pelajaran tetap didapat | Pekerjaan lama tidak langsung terpakai |
| 3 | Paling bebas | Kesalahan yang sama dapat terulang |

## Trade-off

Pemakaian ulang ditukar dengan kejernihan rancangan.

## Rekomendasi

Alternatif 2. Cara membangun nanti sengaja **tidak diputuskan** di ADR ini.

## Alasan rekomendasi

Sesuai brief terbaru. Kode lama tetap memberi pelajaran nyata: zona per titik, rumus bola, dan berkas 663 baris.

## Risiko

Temuan disalahartikan sebagai perintah memperbaiki kode.

## Hal yang perlu divalidasi

- Keputusan Anda tentang kode lama bila kelak masuk tahap development
- Kebutuhan memindahkan data lama

## Referensi

Sumber internal.
