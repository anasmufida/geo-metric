# ADR-013: Esri World Imagery dan OpenStreetMap

**Status:** Pending Validation. OpenStreetMap sudah diterapkan di Beranda atas persetujuan Phase 02. Citra Esri **Deferred** sejak 29 Desember 2026: kodenya disimpan, tetapi disembunyikan dan tidak diminta. Rinciannya di [home-and-basemap.md](../home-and-basemap.md).

## Permasalahan

Peta dasar mana yang boleh dan layak dipakai?

## Konteks

New Flow memakai citra satelit Esri dan peta jalan OpenStreetMap.

## Alternatif solusi

1. **Tile OSM publik dan Esri World Imagery**
2. **Penyedia dengan API key**
3. **OSM saja**

## Cara kerja setiap alternatif

1. **Tile OSM publik dan Esri World Imagery.** Aplikasi mengambil tile langsung dari kedua server.
2. **Penyedia dengan API key.** Tile diambil dengan kunci akun.
3. **OSM saja.** Hanya peta jalan.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Sesuai desain, tanpa server sendiri | OSM tanpa jaminan layanan, izin Esri belum jelas |
| 2 | Ketentuan dan kuota jelas | Kunci harus dijaga, mungkin berbiaya |
| 3 | Ketentuannya sudah dibaca | Digitasi lahan tanpa citra hampir tidak mungkin |

## Trade-off

Kesederhanaan ditukar dengan kepastian izin.

## Rekomendasi

Alternatif 1 bila perjanjian Esri mengizinkan. Bila tidak, alternatif 2 untuk citra.

## Alasan rekomendasi

Sesuai New Flow, dan daftar peta dirancang mudah diganti.

## Risiko

Akses dapat dicabut. OSM mewajibkan User-Agent unik dan atribusi terlihat, serta melarang pemakaian luring [P-30].

## Hal yang perlu divalidasi

- Akun dan kunci ArcGIS, lalu uji tile asli. Alamat berkunci dipilih karena alamat tanpa kunci tidak punya izin resmi yang jelas [P-60], [P-61], [P-63]
- Ketentuan bagi pengguna aplikasi, bila dibagikan. Cetak citra di PDF diperbolehkan sebagai hasil statis [P-63]
- Tempat atribusi di Figma. Di kode, kredit sudah selalu tampil di kiri bawah peta

## Referensi

[P-30], [P-31], [P-32], [P-34], [P-60], [P-61], [P-63]. Rincian di [references.md](../references.md).
