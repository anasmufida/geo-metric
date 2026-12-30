# Roadmap

## Bagian A. Materi belajar

**Stage 13 Implementation Planning.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**Perencanaan implementasi** adalah penentuan urutan kerja, ketergantungan, dan bukti selesai. Ia belum mengerjakan apa pun.

### 2. Tujuan

Membuat risiko terbesar ketahuan paling awal, dan membuat setiap langkah menghasilkan sesuatu yang dapat diperiksa.

### 3. Permasalahan yang diselesaikan

Membangun layar demi layar terasa cepat, sampai ternyata rumus luas salah dan semua layar ukuran harus diperbaiki.

### 4. Cara kerja

1. Daftar bagian dan gambar ketergantungannya.
2. Dahulukan yang dibutuhkan banyak bagian lain.
3. Beri percobaan kecil untuk hal yang belum pasti.
4. Tulis bukti selesai sebelum mulai.

### 5. Hubungan dengan GeoMetric

`core/geospatial` tidak bergantung pada apa pun, tetapi dibutuhkan kamera, bidang, dan laporan. Karena itu ia berada paling depan. Offset berada di belakang karena paling tidak pasti, sedangkan percobaan sensornya di depan.

### 6. Contoh kasus sederhana

Membangun rumah: fondasi dulu, cat terakhir. Namun periksa air tanah sebelum fondasi, karena hasilnya dapat mengubah seluruh rencana. Itulah gunanya percobaan awal.

### 7. Contoh teknis

Kartu satu langkah:

```text
Langkah    : 1, core/geospatial
Masukan    : ADR-005, 006, 009, 010 disetujui
Bukti      : T-01 sampai T-28 lulus
Risiko     : R-04 zona
Tidak masuk: UI, database, sensor
```

### 8. Diagram

```mermaid
flowchart LR
  G["1 geospatial"] --> M["5 Gambar Manual"]
  D["2 database"] --> S["3 shell dan riwayat"]
  S --> M
  S --> K["4 kamera"]
  K --> F["6 Dari Titik Foto"]
  M --> F
  F --> L["8 laporan"]
  F --> H["7 hapus dan nama"]
  K --> O["9 offset"]
```

### 9. Alternatif pendekatan

| Strategi | Kelebihan | Kekurangan |
|---|---|---|
| Fondasi lalu irisan vertikal (usulan) | Risiko rumus hilang dini, demo tetap ada | Langkah pertama tanpa tampilan |
| Layar dulu dengan data palsu | Cepat terlihat | Kesalahan data muncul akhir |
| Semua lapisan bertahap | Rapi di atas kertas | Tidak ada yang dapat dicoba sampai akhir |

### 10. Kelebihan dan kekurangan

**Kelebihan:** kemajuan dapat dibuktikan. **Kekurangan:** rencana perlu diperbarui saat percobaan mengubah asumsi.

### 11. Risiko dan keterbatasan

Tenggat tugas tidak diketahui, sehingga dokumen ini tidak memuat perkiraan durasi. Cakupan tiga FR besar untuk satu orang (R-09).

### 12. Kesimpulan pembelajaran

Rencana yang baik menjawab "apa yang paling mungkin menggagalkan kita?" sebelum menjawab "apa yang paling mudah dikerjakan?".

## Bagian B. Rincian

## Status 15 tahap

Status menggambarkan **dokumentasi**, bukan aplikasi. Tahap ini hanya pembelajaran, dan tidak ada langkah pembangunan yang berjalan.

| Fase | Stage | Status | Yang masih kurang |
|---|---|---|---|
| A | 01 Product Concept | Konsep ada | Wawancara |
| A | 02 Domain Understanding | Didokumentasikan | - |
| A | 03 Coordinate System | Didokumentasikan, parameter terverifikasi | Pembanding QGIS di zona lain |
| A | 04 GPS dan sensor | Didokumentasikan | Pengukuran perangkat |
| B | 05 Requirement | Didokumentasikan | Formulir tugas tidak ditemukan |
| B | 06 Aturan dan alur | Didokumentasikan | Persetujuan BR baru |
| B | 07 Algoritma | Angka contoh terverifikasi | Unit test Dart |
| C | 08–12 | Rancangan awal | Review Anda |
| C | 13 Implementation Planning | Rencana ada | Review Anda |
| D | 14 Development | Metodologi ditulis di dokumen 17. Development **tidak dimulai** | Di luar tahap ini |
| D | 15 Testing | Rencana ada | - |

## Urutan pembangunan yang diusulkan

Tabel ini bahan belajar menyusun rencana, bukan instruksi kerja.

Setiap langkah menghasilkan sesuatu yang dapat ditunjukkan.

| # | Isi | Bukti selesai | Bergantung |
|---|---|---|---|
| 0 | Version control dan versi SDK dikunci | Riwayat commit pertama | Keputusan Anda |
| 1 | `core/geospatial` + unit test. ALG-01 sampai 08 selesai di Phase 04 | T-01 sampai T-24 lulus, T-23 menyusul di Phase 10. Offset (T-25 sampai T-28) lulus di Phase 11 | ADR-005, 006, 009, 010 |
| 2 | Skema, repository. Bidang selesai di Phase 06, foto di Phase 07 | T-44 dan T-49 lulus | ADR-004, 011 |
| 3 | Shell, tema, peta, Riwayat. Selesai, daftar bidang memakai data asli | 01.01, 01.02, 18.01 | 2 |
| 4 | Kamera beruntun. Selesai di Phase 07, belum diuji di HP fisik | T-40 lulus, U01–U02 di HP belum | 2, 3 |
| 5 | Gambar Manual. Menggambar selesai di Phase 05, menyimpan di Phase 06, tempel ke foto dan foto dokumentasi di Phase 09 | T-42 | 1, 3 |
| 6 | Dari Titik Foto. Selesai di Phase 08, belum diuji di HP fisik | T-41 lulus | 4, 5 |
| 7 | Hapus dan ganti nama. Bidang selesai di Phase 06, foto di Phase 07, foto yang dipakai bidang di Phase 08, melepas foto di Phase 09 | T-43 lulus, T-45 sebagian | 6 |
| 8 | Laporan, PDF, KMZ, QR. Selesai di Phase 10, belum dibuka di Google Earth | T-46 lulus, T-47 sebagian | 6 |
| 9 | Estimasi Objek. Kode selesai di Phase 11, ketelitian lapangan belum | T-28 lulus, T-51 dan T-52 menunggu Phase 12 | 4 |
| 10 | Kondisi gagal, aksesibilitas, uji lapangan | T-50 sampai T-55 | Semua |

**Mengapa algoritma dulu:** paling mudah diuji, tidak butuh HP, dan semua layar ukuran bergantung padanya.

**Mengapa offset hampir terakhir:** risikonya paling tinggi, dan FR-01 tetap berguna tanpanya. Namun lakukan percobaan sensor kecil sejak langkah 1, supaya kabar buruk datang lebih awal.

## Percobaan sebelum development

| Percobaan | Menjawab | Memblokir |
|---|---|---|
| Buka PDF berisi QR di Kimar PDF Maps | Format QR | ADR-014 |
| Baca azimut dan pitch di HP uji | Kelayakan offset | ADR-012 |
| Simpan dan hapus foto di galeri Android versi HP uji | Penyimpanan foto | ADR-011 |
| Baca perjanjian Esri. Ketentuan OSM sudah dibaca | Basemap | ADR-013 |
| Bandingkan TM-3 dengan QGIS di beberapa zona | Hasil proyeksi di luar zona 49.1 | ADR-005 |

Tidak ada perkiraan durasi. Tenggat tugas belum disebutkan di sumber mana pun.

## Referensi

Sumber internal: ADR, kasus uji, dan daftar risiko. Cara kerja sehari-hari dijelaskan di [17-development-methodology.md](17-development-methodology.md).
