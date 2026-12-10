# Panduan belajar

Mulai dari sini bila tujuan Anda **memahami**, bukan mencari satu informasi.

## Cara belajar

1. Baca Bagian A sebuah dokumen. Setiap materi memakai 12 bagian yang sama.
2. Tutup dokumennya, lalu jawab soal pada tabel di bawah dengan suara keras.
3. Buka Bagian B untuk rincian rancangan.
4. Kerjakan satu latihan dengan kertas atau kalkulator.

Tanda paham bukan "sudah dibaca", melainkan dapat menjelaskan **mengapa pilihan lain tidak dipakai**.

## Peta 15 stage

```mermaid
flowchart TD
  subgraph A["Fase A. Memahami masalah dan bumi"]
    S1["01 Konsep produk"] --> S2["02 Domain GIS"] --> S3["03 Koordinat"] --> S4["04 GPS dan sensor"]
  end
  subgraph B["Fase B. Merumuskan aturan dan hitungan"]
    S5["05 Kebutuhan"] --> S6["06 Aturan dan alur"] --> S7["07 Algoritma"]
  end
  subgraph C["Fase C. Merancang"]
    S8["08 Domain"] --> S9["09 Database"] --> S10["10 Arsitektur"] --> S11["11 Teknologi"] --> S12["12 Struktur"] --> S13["13 Rencana"]
  end
  subgraph D["Fase D. Cara kerja dan pembuktian"]
    S14["14 Metodologi"] --> S15["15 Pengujian"]
  end
  S4 --> S5
  S7 --> S8
  S13 --> S14
```

| Stage | Dokumen | Prasyarat | Setelah selesai Anda dapat |
|---|---|---|---|
| 01 | [Konsep produk](01-product-concept.md) | - | Menjelaskan GeoMetric dalam satu kalimat |
| 02 | [Domain GIS](02-domain-understanding.md) | 01 | Membedakan geometri, atribut, acuan |
| 03 | [Koordinat](03-coordinate-system.md) | 02 | Menghitung zona TM-3 dari bujur |
| 04 | [GPS dan sensor](04-gps-and-mobile-sensors.md) | 03 | Menjelaskan arti ± 3 m |
| 05 | [Kebutuhan](05-software-requirements.md) | 01 | Menulis kebutuhan yang dapat diuji |
| 06 | [Aturan dan alur](06-business-rules-and-flow.md) | 05 | Menjelaskan mengapa bidang tidak rusak saat foto dihapus |
| 07 | [Algoritma](07-spatial-algorithms.md) | 03 | Menghitung luas dengan tangan |
| 08 | [Model domain](08-domain-data-modeling.md) | 06 | Membedakan entity dan value object |
| 09 | [Database](09-database-design.md) | 08 | Menjelaskan `SET NULL` dan `CASCADE` |
| 10 | [Arsitektur](10-system-architecture.md), [design pattern](15-design-patterns.md), [keamanan](16-security-and-reliability.md) | 08 | Menunjuk letak sebuah tanggung jawab |
| 11 | [Teknologi](11-technology-selection.md) | 10 | Membela pilihan paket |
| 12 | [Struktur proyek](12-flutter-project-structure.md) | 10 | Menebak lokasi kode |
| 13 | [Rencana implementasi](13-implementation-roadmap.md) | 07–12 | Menjelaskan urutan kerja |
| 14 | [Metodologi](17-development-methodology.md) | 13 | Memecah kebutuhan menjadi potongan kecil |
| 15 | [Strategi pengujian](14-testing-strategy.md) | 07, 13 | Membedakan rumus benar dan posisi akurat |

Pendamping: [desain UI/UX](figma/README.md), [glosarium](glossary.md), [riset teknis](technical-research.md), [keputusan](decisions/README.md), [pustaka](references.md).

## Jalur singkat

| Tujuan | Baca |
|---|---|
| Presentasi 10 menit | 01, 03 bagian A, 07 (ALG-04, ALG-06), ringkasan |
| Pertanyaan sidang tentang GIS | 02, 03, 04, 07, riset teknis |
| Pertanyaan sidang tentang perangkat lunak | 08, 09, 10, 15-design-patterns, ADR |
| Membahas desain | figma/README, ui-ux-audit |

## Bentuk materi

Setiap dokumen stage, algoritma, dan materi pendamping memakai: definisi, tujuan, permasalahan, cara kerja, hubungan dengan GeoMetric, contoh sederhana, contoh teknis, diagram, alternatif, kelebihan dan kekurangan, risiko, dan kesimpulan.

Konsep kecil di dalam dokumen, misalnya baris tabel di dokumen 02 atau tiap pola di dokumen 15, ditulis lebih ringkas. ADR memakai format sendiri karena isinya keputusan, bukan materi.

## Soal periksa pemahaman

| # | Soal | Jawaban ada di |
|---|---|---|
| 1 | Mengapa hasil aplikasi bukan bukti batas legal walaupun memakai TM-3 yang sama dengan BPN? | Riset 1–2 |
| 2 | Hitung zona dan EPSG untuk bujur 106,8°. | Dokumen 03 |
| 3 | Mengapa luas contoh 9.597,78 m² dan bukan 9.600 m²? | Dokumen 03 |
| 4 | Apa yang terjadi pada luas bila setiap sudut memakai zonanya sendiri di bujur 111°? | Dokumen 03 |
| 5 | Apa arti `accuracy = 3` di Android? | Dokumen 04 |
| 6 | Mengapa offset 100 m tidak dapat dipercaya? | ALG-09 |
| 7 | Hitung luas A-B-C dengan Shoelace. | ALG-04 |
| 8 | Mengapa titik di batas diperiksa sebelum ray casting? | ALG-07 |
| 9 | Kapan centroid berada di luar bidang? | ALG-08 |
| 10 | Mengapa sudut menyalin koordinat, padahal normalisasi melarang penggandaan? | Dokumen 09 |
| 11 | Mengapa berkas ditulis sebelum database? | ADR-018 |
| 12 | Kapan use case tidak perlu dibuat? | Dokumen 15 |

<details>
<summary>Jawaban soal hitungan</summary>

**Nomor 2.** n = floor((106,8 − 93) / 3) = floor(4,6) = 4. CM = 94,5 + 12 = 106,5. EPSG = 23834, zona 48.2.

**Nomor 7.** Suku A→B 0, B→C 9.600, C→A 0. Jumlah 9.600, dibagi 2 menjadi 4.800 m².

</details>

## Latihan kertas

1. Gambar A-B-D-C. Tandai titik potongnya, lalu hitung luasnya dengan Shoelace. Mengapa hasilnya nol?
2. Bidik sesuatu dengan tinggi mata 1,5 m dan sudut 10°. Hitung jaraknya, lalu ulangi dengan 9°.
3. Tulis satu bidang sebagai WKT. Pastikan titik terakhir sama dengan yang pertama.

## Menjelaskan saat sidang

Pakai urutan ini untuk setiap keputusan: **masalah → pilihan → alasan → batasnya**. Contoh: "GPS memberi derajat, sedangkan luas butuh meter. Pilihannya bola bumi, UTM, atau TM-3. Saya memilih TM-3 karena ditetapkan untuk pendaftaran tanah dan distorsinya di dalam zona di bawah 0,05%. Batasnya, galat GPS jauh lebih besar daripada distorsi itu."
