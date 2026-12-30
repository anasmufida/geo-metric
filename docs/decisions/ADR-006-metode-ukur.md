# ADR-006: Luas dan keliling pada bidang TM-3

**Status:** Proposed. Belum disetujui.

**Catatan implementasi, 29 Desember 2026:** Phase 04 memakai alternatif 2 di `core/geospatial`. Lihat [Mesin hitung spasial](../spatial-engine.md).

## Permasalahan

Rumus mana yang menjadi hasil resmi aplikasi?

## Konteks

Judul menyebut TM-3, tetapi kode lama menghitung di bola bumi.

## Alternatif solusi

1. **Bola bumi**
2. **Shoelace dan Euclidean di TM-3**
3. **Geodesik di ellipsoid**

## Cara kerja setiap alternatif

1. **Bola bumi.** Bumi dianggap bola sempurna.
2. **Shoelace dan Euclidean di TM-3.** Sudut diubah menjadi meter, lalu dihitung dengan rumus bidang datar.
3. **Geodesik di ellipsoid.** Luas dihitung pada permukaan ellipsoid.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Tanpa zona | Contoh meleset 0,42% (9.638 m²) |
| 2 | Sesuai judul, dapat dihitung dengan tangan | Distorsi sampai sekitar 0,05% |
| 3 | Tanpa zona dan distorsi proyeksi | Rumus sulit dijelaskan dan diperiksa manual |

## Trade-off

Sedikit ketelitian teoretis ditukar dengan kemudahan menjelaskan. Distorsi 5 m² per hektare jauh di bawah pengaruh galat GPS.

## Rekomendasi

Alternatif 2.

## Alasan rekomendasi

Cocok dengan judul, spesifikasi, dan peraturan pendaftaran tanah.

## Risiko

Pengguna membandingkan dengan aplikasi lain yang memakai rumus berbeda.

## Hal yang perlu divalidasi

- Kalimat di laporan yang menyebut metode dan zona
- Persetujuan memakai luas grid tanpa koreksi ke permukaan tanah

## Referensi

[P-01], [P-20]. Rincian di [references.md](../references.md).
