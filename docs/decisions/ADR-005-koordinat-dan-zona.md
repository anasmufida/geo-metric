# ADR-005: WGS84 disimpan, satu zona TM-3 per bidang

**Status:** Proposed. Belum disetujui.

**Catatan implementasi, 29 Desember 2026:** Phase 04 memakai alternatif 3 di `core/geospatial`. Zona dipilih dari tengah rentang bujur, dan bidang yang melintasi batas diberi tanda. Lihat [Mesin hitung spasial](../spatial-engine.md).

## Permasalahan

Koordinat apa yang disimpan, dan zona mana yang dipakai menghitung?

## Konteks

GPS memberi WGS84. Luas butuh meter. Indonesia terbagi 16 zona TM-3.

## Alternatif solusi

1. **Simpan TM-3 saja**
2. **Simpan WGS84, zona per titik**
3. **Simpan WGS84, satu zona per bidang**

## Cara kerja setiap alternatif

1. **Simpan TM-3 saja.** Koordinat diubah saat masuk, derajatnya dibuang.
2. **Simpan WGS84, zona per titik.** Setiap titik diproyeksikan ke zonanya sendiri.
3. **Simpan WGS84, satu zona per bidang.** Zona dari tengah bujur bidang dipakai semua sudut, kode EPSG ikut disimpan.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Perhitungan langsung | Tanpa nama zona angkanya ambigu, dan peta membutuhkan derajat lagi |
| 2 | Benar untuk satu titik | Rusak bila bidang melintasi batas zona |
| 3 | Luas tetap benar di batas zona | Sisi di luar zona sedikit lebih terdistorsi |

## Trade-off

Distorsi kecil di tepi ditukar dengan bentuk yang utuh. Pada uji di bujur 111°, alternatif 2 menghasilkan 26 juta m² untuk bidang 9.605 m².

## Rekomendasi

Alternatif 3.

## Alasan rekomendasi

Data asli GPS terjaga dan hasil dapat dihitung ulang. Parameter zonanya sesuai peraturan [P-01] dan EPSG [P-02].

## Risiko

Titik tunggal di bujur batas dapat tampil dengan zona berbeda dari bidangnya.

## Hal yang perlu divalidasi

- Pembanding QGIS atau PROJ pada beberapa zona
- Cara menulis zona di laporan: 49.1 atau 491

## Referensi

[P-01], [P-02], [P-03]. Rincian di [references.md](../references.md).
