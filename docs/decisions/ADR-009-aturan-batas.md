# ADR-009: Foto di garis batas ikut menjadi dokumentasi

**Status:** Proposed. Belum disetujui.

**Catatan implementasi, 29 Desember 2026:** Kode Phase 04 hanya membedakan dalam, luar, dan batas dengan toleransi 0,01 m. Aturan apakah foto di batas ikut **belum** dibuat. Lihat [Mesin hitung spasial](../spatial-engine.md).

**Catatan implementasi, 30 Desember 2026:** Phase 09 menawarkan foto di dalam dan tepat di batas dengan toleransi 0,01 m, sesuai alternatif 2, sebagai keputusan implementasi sementara. Perbedaannya: tidak ada foto yang tertaut sendiri, termasuk foto asal sudut. Aturannya ada di satu fungsi, `canDocument`. Keputusan ini masih menunggu persetujuan. Lihat [Tempel ke foto dan foto dokumentasi](../photo-management-and-association.md).

## Permasalahan

Foto yang tepat berada di garis batas dihitung di dalam atau di luar?

## Konteks

Foto patok sering di-snap tepat ke sudut. Ray casting tidak menentukan hasil untuk titik di batas [P-22].

## Alternatif solusi

1. **Dianggap di luar**
2. **Dianggap di dalam, toleransi 0,01 m**
3. **Dianggap di dalam, toleransi sebesar akurasi GPS**

## Cara kerja setiap alternatif

1. **Dianggap di luar.** Hanya bagian dalam yang dihitung.
2. **Dianggap di dalam, toleransi 0,01 m.** Jarak ke sisi diperiksa lebih dulu.
3. **Dianggap di dalam, toleransi sebesar akurasi GPS.** Batas dilebarkan beberapa meter.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Definisi tegas | Foto patok justru tidak ikut |
| 2 | Foto patok ikut, hasil konsisten | Foto yang meleset beberapa meter tetap di luar |
| 3 | Foto yang meleset ikut | Foto lahan tetangga dapat ikut |

## Trade-off

Kelengkapan dokumentasi ditukar dengan risiko mengambil foto milik lahan lain.

## Rekomendasi

Alternatif 2. Untuk bidang dari titik foto, foto sumber selalu ditautkan tanpa uji lokasi.

## Alasan rekomendasi

Sesuai kebiasaan memotret patok dan mudah dijelaskan.

## Risiko

Pengguna heran karena foto dekat batas tidak ikut.

## Hal yang perlu divalidasi

- Contoh nyata foto di sekitar batas
- Persetujuan BR-13

## Referensi

[P-22]. Rincian di [references.md](../references.md).
