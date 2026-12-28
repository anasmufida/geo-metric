# ADR-003: Riverpod untuk state dan DI

**Status:** Accepted, 28 Desember 2026, sebagai bagian dari [ADR-002](ADR-002-arsitektur.md). Dipasang di Phase 03, 29 Desember 2026, dengan `flutter_riverpod` 3.5.0. Pemakaiannya dijelaskan di [Kerangka, halaman Peta, dan lokasi](../map-and-location.md).

## Permasalahan

Alat apa yang mengelola state, merangkai kebutuhan kelas, dan mudah diganti saat uji?

## Konteks

Riverpod 3.4.3 ada di proyek lama. Banyak layar membaca data yang sama. Ada proses bertahap: mencari posisi, siap, menyimpan.

## Alternatif solusi

1. **Riverpod**
2. **Bloc + GetIt**
3. **setState dan InheritedWidget**

## Cara kerja setiap alternatif

1. **Riverpod.** Provider menyimpan state dan memberi tahu layar yang mendengarkan.
2. **Bloc + GetIt.** Event masuk, state keluar. GetIt menyediakan objek.
3. **setState dan InheritedWidget.** State disimpan di widget dan diturunkan.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | State dan DI dalam satu alat, mudah diganti saat uji | Konsep `ref` dan umur provider perlu dipelajari |
| 2 | Urutan kejadian sangat eksplisit | Dua alat, lebih banyak kode. Versi terbaru meminta Dart 3.14, terpasang 3.12.1 |
| 3 | Tanpa paket | Sulit dipakai bersama lintas layar |

## Trade-off

Kejelasan urutan kejadian pada Bloc ditukar dengan kode yang lebih sedikit pada Riverpod.

## Rekomendasi

Alternatif 1, dengan state berupa `sealed class`.

## Alasan rekomendasi

Memenuhi dua kebutuhan sekaligus dan cocok dengan SDK terpasang.

## Risiko

Provider yang tidak dilepas membuat GPS tetap menyala.

## Hal yang perlu divalidasi

- Anda dapat menjelaskan perbedaan `watch`, `read`, dan `listen`
- Perilaku pelepasan aliran posisi saat layar ditutup

## Referensi

[P-56]. Rincian di [references.md](../references.md).
