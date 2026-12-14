# ADR-002: Feature-first dengan tiga lapisan

**Status:** Accepted, 28 Desember 2026. Baru sebagian ada di kode.

**Bentuk akhir:** mengikuti Pragmatic Clean Architecture proyek SiberHD Outlet, dengan lapisan `data`, `domain`, dan `presentation`. Penyesuaiannya ada di [README.md](../README.md).

## Permasalahan

Bagaimana memisahkan tampilan, aturan, dan perangkat tanpa membuat proyek kecil menjadi rumit?

## Konteks

Satu pengembang harus dapat menjelaskan setiap bagian. Rumus GIS harus teruji tanpa ponsel (NFR-07).

## Alternatif solusi

1. **Layered murni**
2. **Clean Architecture penuh**
3. **Feature-first dengan modul geospatial**

## Cara kerja setiap alternatif

1. **Layered murni.** Folder dibagi menurut lapisan untuk seluruh aplikasi.
2. **Clean Architecture penuh.** Setiap aksi melewati controller, use case, kontrak, repository, sumber data, dan mapper.
3. **Feature-first dengan modul geospatial.** Folder mengikuti fitur, lapisan dibuat bila perlu, rumus berada di Dart murni.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Mudah dimulai | Satu fitur tersebar di banyak folder |
| 2 | Pemisahan sangat tegas | 5–6 berkas untuk satu aksi sederhana |
| 3 | Mudah dicari, rumus teruji sendiri | Aturan arah impor dijaga dengan disiplin |

## Trade-off

Ketegasan batas ditukar dengan jumlah berkas. Alternatif 3 mengambil ketegasan hanya di tempat paling berisiko, yaitu geometri.

## Rekomendasi

Alternatif 3.

## Alasan rekomendasi

Folder mengikuti FR. Panduan Flutter juga menganggap lapisan domain opsional dan dipakai saat logika rumit [P-50], dan geometri memenuhi syarat itu.

## Risiko

Batas dilanggar perlahan, misalnya widget memanggil SQL.

## Hal yang perlu divalidasi

- Tinjau satu alur contoh di atas kertas: simpan bidang

## Referensi

[P-50]. Rincian di [references.md](../references.md).
