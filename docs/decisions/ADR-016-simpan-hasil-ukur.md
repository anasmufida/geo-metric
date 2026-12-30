# ADR-016: Luas dan keliling disimpan dengan versi rumus

**Status:** Proposed. Belum disetujui.

**Catatan Phase 06:** kode memakai alternatif 3 sebagai keputusan implementasi sementara. `calc_version` berupa teks `tm3-grid-null-1`, dan angka lama tidak dihitung ulang diam-diam. Keputusan ini masih menunggu persetujuan.

**Catatan Phase 08:** bidang dari titik foto memakai cara yang sama. Ukurannya tidak berubah saat foto asalnya dihapus.

## Permasalahan

Luas dan keliling disimpan atau dihitung setiap kali?

## Konteks

Daftar Riwayat (18.02) menampilkan luas dan keliling.

## Alternatif solusi

1. **Selalu hitung**
2. **Hanya simpan**
3. **Simpan dengan versi rumus**

## Cara kerja setiap alternatif

1. **Selalu hitung.** Semua sudut dibaca saat daftar dibuka.
2. **Hanya simpan.** Angka disimpan sekali.
3. **Simpan dengan versi rumus.** Angka disimpan beserta `calc_version`, koordinat tetap acuan.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Tidak pernah basi | Kerja berulang |
| 2 | Daftar cepat | Salah selamanya bila rumus diperbaiki |
| 3 | Cepat dan dapat diperbaiki | Satu kolom dan satu aturan tambahan |

## Trade-off

Kesederhanaan ditukar dengan kemampuan memperbaiki rumus tanpa merusak data lama.

## Rekomendasi

Alternatif 3.

## Alasan rekomendasi

Temuan rumus bola pada kode lama menunjukkan bahwa rumus memang dapat berubah.

## Risiko

Versi lupa dinaikkan.

## Hal yang perlu divalidasi

- Apakah jumlah bidang cukup besar untuk membutuhkan salinan ini

## Referensi

Sumber internal.
