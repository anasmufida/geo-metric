# ADR-007: DGN95 dianggap sama dengan WGS84

**Status:** Pending Validation. Belum disetujui.

**Catatan implementasi, 29 Desember 2026:** Phase 04 memakai alternatif 1. Perubahan ketiga PMNA 3/1997 sudah dibaca dan tidak menyentuh Pasal 3 [P-69]. Lihat [Mesin hitung spasial](../spatial-engine.md).

## Permasalahan

Apakah perlu transformasi datum antara WGS84 dari GPS dan DGN95 pada kode EPSG?

## Konteks

EPSG 23830–23845 memakai DGN95. Acuan nasional sekarang SRGI2013 [P-06]. Pasal 3 ayat 5 PMNA 3/1997 menyebut datum WGS-1984 [P-01].

## Alternatif solusi

1. **Transformasi nol**
2. **Transformasi dengan parameter khusus**
3. **Memakai SRGI2013**

## Cara kerja setiap alternatif

1. **Transformasi nol.** DGN95 dianggap sama dengan WGS84.
2. **Transformasi dengan parameter khusus.** Pergeseran dan rotasi diterapkan.
3. **Memakai SRGI2013.** Acuan mengikuti epoch 2012.0 dan model pergerakan lempeng.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Sederhana, sama dengan EPSG:15912 | Ketelitian anggapan 1 m [P-04] |
| 2 | Lebih teliti bila parameternya tepat | Parameter selain nol tidak ditemukan untuk pasangan ini |
| 3 | Sesuai acuan nasional | Kode TM-3 pada EPSG berbasis DGN95, dan ponsel tidak memberi epoch |

## Trade-off

Ketelitian di bawah 1 m ditukar dengan kesederhanaan. Pertukaran itu masuk akal karena galat ponsel sekitar 5 m [P-12].

## Rekomendasi

Alternatif 1, dengan asumsi ditulis di laporan.

## Alasan rekomendasi

EPSG sendiri mencantumkan pergeseran nol untuk pemakaian ketelitian sedang dan rendah.

## Risiko

Hasil dibandingkan dengan titik kontrol geodetik lalu dianggap salah.

## Hal yang perlu divalidasi

- Persetujuan dosen atas kalimat asumsi
- Apakah laporan perlu menyebut SRGI2013
- Apakah perubahan PMNA 3/1997 menyentuh Pasal 3

## Referensi

[P-01], [P-04], [P-05], [P-06]. Rincian di [references.md](../references.md).
