# ADR-014: Isi dua kode QR

**Status:** Pending Validation. Belum disetujui.

**Catatan implementasi, 30 Desember 2026:** Phase 10 memakai alternatif 3 sebagai keputusan implementasi sementara: satu QR berisi tautan Google Maps, dan bentuk bidang dikirim lewat KMZ. QR untuk Kimar tidak dibuat karena formatnya tetap tidak ditemukan.

## Permasalahan

Apa isi dua kode QR agar terbaca aplikasi penerima?

## Konteks

QR 01 untuk Google Maps, QR 02 untuk Kimar PDF Maps. Desain menulis "contoh WKT". Dokumentasi Kimar tidak ditemukan.

## Alternatif solusi

1. **Tautan pusat dan WKT WGS84**
2. **Tautan pusat saja**
3. **Tautan pusat, bentuk lewat KMZ**

## Cara kerja setiap alternatif

1. **Tautan pusat dan WKT WGS84.** QR 02 memuat poligon sebagai teks.
2. **Tautan pusat saja.** Hanya satu lokasi.
3. **Tautan pusat, bentuk lewat KMZ.** QR hanya lokasi, bentuk dikirim sebagai berkas.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Bentuk ikut terbawa | Format belum terbukti, teks panjang untuk banyak sudut |
| 2 | Pasti terbaca Google Maps [P-40] | Bentuk tidak terbawa |
| 3 | Format KMZ terbuka | Penerima kertas tidak mendapat bentuk |

## Trade-off

Kelengkapan isi ditukar dengan kemudahan pindai. WKT empat sudut sekitar 120 karakter, 100 sudut sekitar 2.234. Kapasitas QR terbesar pada koreksi M 2.331 byte [P-41], jadi 100 sudut hampir penuh dan sulit dipindai dari kertas.

## Rekomendasi

Alternatif 1 bila format terbukti, dengan alternatif 2 untuk bidang besar.

## Alasan rekomendasi

Mengikuti desain. New Flow juga sudah punya pesan "QR memuat pusat saja".

## Risiko

QR terbaca kamera tetapi ditolak Kimar.

## Hal yang perlu divalidasi

- Pindai QR dari laporan aplikasi referensi untuk melihat formatnya
- Urutan bujur-lintang yang diharapkan Kimar
- Batas jumlah sudut dari uji cetak

## Referensi

[P-39], [P-40], [P-41], [P-42]. Rincian di [references.md](../references.md).
