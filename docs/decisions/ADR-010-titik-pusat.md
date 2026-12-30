# ADR-010: Centroid dengan titik pengganti

**Status:** Proposed. Belum disetujui.

**Catatan implementasi, 29 Desember 2026:** Kode Phase 04 hanya menghitung centroid luas. Titik pengganti dan pilihan untuk QR belum dibuat di tahap itu. Lihat [Mesin hitung spasial](../spatial-engine.md).

**Catatan implementasi, 30 Desember 2026:** Phase 10 memakai alternatif 3 sebagai keputusan implementasi sementara. Laporan memberi catatan setiap kali titik pengganti dipakai. Statusnya tetap Proposed. Lihat [Laporan](../report-generation-and-export.md#titik-pengganti-untuk-bidang-cekung).

## Permasalahan

Titik mana yang mewakili bidang pada QR Google Maps?

## Konteks

23.02 menampilkan satu titik pusat. Bidang cekung dapat memiliki centroid di luar bidang.

## Alternatif solusi

1. **Rata-rata sudut**
2. **Centroid luas**
3. **Centroid dengan titik pengganti**

## Cara kerja setiap alternatif

1. **Rata-rata sudut.** Jumlah koordinat dibagi jumlah sudut.
2. **Centroid luas.** Rata-rata berbobot luas.
3. **Centroid dengan titik pengganti.** Centroid dipakai bila di dalam, bila tidak dipilih titik di dalam.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Sangat sederhana | Bergeser bila sudut rapat di satu sisi |
| 2 | Cocok dengan angka desain | Dapat berada di luar bidang |
| 3 | Selalu di dalam bidang | Satu fungsi tambahan |

## Trade-off

Satu definisi sederhana ditukar dengan jaminan bahwa QR menunjuk ke lahan yang benar.

## Rekomendasi

Alternatif 3.

## Alasan rekomendasi

PostGIS juga membedakan centroid dan titik yang dijamin di dalam [P-24].

## Risiko

Titik pengganti terasa tidak di tengah.

## Hal yang perlu divalidasi

- Apakah laporan perlu memberi catatan saat titik pengganti dipakai

## Referensi

[P-24]. Rincian di [references.md](../references.md).
