# Gambaran proyek

GeoMetric adalah aplikasi Android untuk memetakan dan mengukur bidang tanah dari foto bergeotag atau dari gambar manual di peta. Satu pengguna, satu perangkat, data lokal. Proyek individu mata kuliah Sistem Informasi Geografis.

**Judul:** Rancang Bangun Aplikasi Mobile GIS untuk Pemetaan dan Pengukuran Bidang Tanah Berbasis Foto Geotagging dan Digitasi Poligon Menggunakan Proyeksi TM-3.

## Label bukti

| Label | Arti |
|---|---|
| **Fakta** | Terbaca di sumber, atau dihitung/dijalankan pada 27 Desember 2026 |
| **Disepakati** | Ditulis di brief Anda |
| **Asumsi** | Belum ada buktinya |
| **Rekomendasi** | Usulan, menunggu persetujuan |
| **Belum terverifikasi** | Butuh perangkat, sumber resmi, atau narasumber |
| **Pending Validation** | Sumbernya diketahui tetapi belum dapat dibuka, atau fakta harus dibuktikan sebelum keputusan |

## Sumber yang diperiksa

| Sumber | Status |
|---|---|
| Brief analisis | Dibaca penuh |
| `GeoMetric.md`, spesifikasi v1.0 (22 Des 2026) | Dibaca. Versi PDF 138 halaman tidak dibuka terpisah |
| `GeoMetric-UI.json` | Dibaca, dicocokkan dengan teks Figma |
| Figma New Flow (`28:44828`) | 116 layar, 21 kelompok, tiga tab. Semua layar awal dilihat sebagai gambar |
| Figma Design System and Draft (`0:1`) | Token, Foundations, daftar komponen, papan komponen global |
| Repository | `lib/`, `test/`, manifest, dan pubspec dibaca, sebagian kecil widget hanya sekilas |
| pub.dev | Versi, lisensi, dan syarat SDK paket |
| Formulir Analisis Kebutuhan Proyek Akhir | **Tidak ditemukan** |
| Geotag and Measure (TM3) 1.13 | **Tidak tersedia**, belum dibandingkan |
| Peraturan TM-3, EPSG, SRGI2013, ketentuan OSM, dokumentasi Android dan Flutter | Dibaca, rincian di [references.md](references.md) |
| Perjanjian lisensi Esri | **Pending Validation** |
| Format QR Kimar PDF Maps | Dokumentasi resmi **tidak ditemukan** |

## Peta dokumen

| Berkas | Isi |
|---|---|
| [analysis-summary.md](analysis-summary.md) | Pintu masuk utama |
| [learning-guide.md](learning-guide.md) | Urutan belajar Stage 01–15 dan soal latihan |
| 01–04 | Konsep produk, GIS, koordinat, GPS dan sensor |
| 05–07 | Kebutuhan, aturan bisnis, algoritma |
| 08–12 | Model data, database, arsitektur, teknologi, struktur folder |
| 13–14 | Rencana implementasi dan strategi pengujian |
| 15–17 | Design pattern, keamanan dan keandalan, metodologi |
| [glossary.md](glossary.md) | Arti istilah |
| [technical-research.md](technical-research.md) | Jawaban riset teknis |
| [references.md](references.md) | Pustaka dan status verifikasi |
| [figma/](figma/README.md) | Layar, navigasi, analisis alur, token, komponen, state, audit |
| [diagrams/](diagrams/README.md) | Semua diagram Mermaid |
| [decisions/](decisions/README.md) | 18 ADR |
| [risks/](risks/risk-register.md) | Daftar risiko |

## Keadaan repository

Kode lama hanya referensi tambahan. Temuannya bahan belajar, bukan daftar perbaikan.

- **Fakta:** proyek belum memakai git, sehingga perubahan tidak dapat dikembalikan.
- **Fakta:** kode sekitar 3.250 baris Dart mengikuti konsep lama, bukan New Flow.
- **Fakta:** pada analisis pertama, `flutter analyze` bersih dan 5 widget test lulus. Tidak satu pun menguji perhitungan GIS.
