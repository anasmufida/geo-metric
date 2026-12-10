# ADR-001: Lingkup produk

**Status:** Proposed. Bahan diskusi, belum disetujui dan belum diterapkan.

## Permasalahan

Fitur apa yang termasuk produk, dan apa yang sengaja ditinggalkan?

## Konteks

Brief menetapkan Android, satu pengguna, data lokal, tanpa akun dan backend. New Flow memuat tiga kebutuhan. Kode lama memuat fitur lain: garis, konverter, ekspor GeoJSON, dan tema.

## Alternatif solusi

1. **Tiga FR sesuai New Flow**
2. **Tiga FR ditambah fitur lama**

## Cara kerja setiap alternatif

1. **Tiga FR sesuai New Flow.** Setiap fitur harus tertaut ke FR-01, FR-02, atau FR-03.
2. **Tiga FR ditambah fitur lama.** New Flow menjadi inti, fitur lama tetap tersedia di menu.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Cakupan jelas, setiap layar punya alasan | Fitur lama yang mungkin berguna hilang |
| 2 | Kemampuan lebih banyak | Layar tidak digambar, uji bertambah, cerita produk kabur |

## Trade-off

Kelengkapan ditukar dengan kedalaman. Satu orang dapat menjelaskan tiga fitur dengan baik, sulit menjelaskan delapan.

## Rekomendasi

Alternatif 1.

## Alasan rekomendasi

Spesifikasi bagian 03 sudah mengeluarkan fitur lama, dan tiga FR sudah besar untuk satu orang.

## Risiko

Narasumber ternyata membutuhkan fitur yang dibuang, misalnya pengukuran garis.

## Hal yang perlu divalidasi

- Formulir Analisis Kebutuhan dari dosen
- Wawancara minimal satu surveyor

## Referensi

Sumber internal.
