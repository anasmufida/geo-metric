# Kebutuhan perangkat lunak

## Bagian A. Materi belajar

**Stage 05 Software Requirements.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**Kebutuhan fungsional (FR)** menyatakan apa yang dilakukan sistem. **Kebutuhan nonfungsional (NFR)** menyatakan seberapa baik dan dalam batas apa. **Kriteria penerimaan** menyatakan bagaimana kita tahu kebutuhan itu terpenuhi.

### 2. Tujuan

Menjadi perjanjian yang dapat diuji antara keinginan pengguna, desain layar, dan kode.

### 3. Permasalahan yang diselesaikan

"Aplikasi harus akurat dan mudah" tidak dapat diuji. Dua orang akan memahaminya berbeda, dan perdebatan baru muncul saat demonstrasi.

### 4. Cara kerja

Ubah keinginan menjadi kebutuhan dengan tiga pertanyaan:

1. Siapa melakukan apa?
2. Data apa yang harus ada sesudahnya?
3. Bagaimana membuktikannya, termasuk saat gagal?

Setiap FR lalu ditautkan ke layar, aturan bisnis, dan kasus uji. Rantai ini disebut *traceability*.

### 5. Hubungan dengan GeoMetric

Tiga FR utama dipecah menjadi 15 butir (FR-01.1 sampai FR-03.5) dan 7 NFR. Rantainya ada di [requirement-traceability.md](figma/requirement-traceability.md).

### 6. Contoh kasus sederhana

Keinginan: "Foto jangan hilang."

Kebutuhan: "Lima jepretan menghasilkan lima titik dan lima berkas, dan semuanya tetap ada setelah aplikasi dibuka ulang." Kalimat kedua dapat diuji oleh siapa pun.

### 7. Contoh teknis

FR-02.5 dalam bentuk Given-When-Then:

```text
Given empat titik foto A, B, C, D
When  pengguna mengetuk A, B, D, C lalu Selesai
Then  aplikasi menampilkan "Batas bersilangan"
And   tidak ada bidang baru di Riwayat
```

### 8. Diagram

```mermaid
flowchart LR
  N["Kebutuhan pengguna"] --> F["FR-02.5"]
  F --> B["BR-07"]
  F --> S["Layar 09.10"]
  B --> G["ALG-06"]
  G --> T["T-14"]
  F --> T2["T-41"]
```

### 9. Alternatif pendekatan

| Bentuk | Cocok untuk | Catatan |
|---|---|---|
| Tabel FR + kriteria (dipilih) | Tugas kuliah, mudah dirujuk | Kurang bercerita |
| User story | Tim dengan backlog | Kriteria sering terlupa |
| Use case lengkap | Alur panjang dengan banyak cabang | Dokumen tebal |

### 10. Kelebihan dan kekurangan

**Kelebihan:** setiap layar dan uji punya alasan. **Kekurangan:** tabel harus diperbarui setiap kali keputusan berubah, atau ia menyesatkan.

### 11. Risiko dan keterbatasan

Formulir Analisis Kebutuhan tidak ditemukan, sehingga kebutuhan resmi dari dosen mungkin berbeda. Target waktu respons juga belum ada, dan tidak boleh dikarang.

### 12. Kesimpulan pembelajaran

Kebutuhan yang tidak dapat diuji adalah harapan. Bila Anda tidak dapat menulis kasus ujinya, kebutuhannya belum selesai dirumuskan.

## Bagian B. Rincian

## Kebutuhan fungsional

| ID | Kebutuhan | Kriteria penerimaan | Sumber |
|---|---|---|---|
| FR-01.1 | Memilih Posisi Saya atau Estimasi Objek | Mode tersimpan pada titik | 03.01 |
| FR-01.2 | Memotret beruntun | Lima jepretan menghasilkan lima titik dan lima berkas, tetap ada setelah aplikasi dibuka ulang | Spek 04 |
| FR-01.3 | Memperkirakan posisi objek | Posisi HP dan sasaran tersimpan terpisah, bidikan tidak valid tidak dapat disimpan | Spek 05 |
| FR-01.4 | Melihat titik di peta dan foto penuh | Pin membuka foto yang tepat | 06.xx |
| FR-02.1 | Memilih metode | Hanya dua metode | 01.03 |
| FR-02.2 | Menyusun bidang dari titik foto | Urutan mengikuti ketukan, pin dapat dilepas, bisa diurungkan | Spek 06 |
| FR-02.3 | Menggambar manual | Tambah, geser, hapus, urungkan. Ukuran ikut berubah | Spek 07 |
| FR-02.4 | Mengisi koordinat dan snap | Hanya sudut terpilih yang berubah | 13.06, 02.10 |
| FR-02.5 | Menyimpan bidang valid | Bidang silang, segaris, atau kurang dari 3 titik unik ditolak | Spek 06 |
| FR-02.6 | Menautkan foto di dalam bidang | Foto di dalam tertaut, di luar tidak | Spek 07 |
| FR-03.1 | Riwayat titik dan bidang | Hitungan sama di Beranda, Peta, Riwayat | Spek 09 |
| FR-03.2 | Mengganti nama | Nama baru muncul di detail dan ekspor | 17.08 |
| FR-03.3 | Menghapus | Hapus foto tidak mengubah bidang, hapus bidang tidak menghapus foto | Spek 09 |
| FR-03.4 | Melihat laporan | Tabel, sketsa, QR, foto sesuai bidang | 23.xx |
| FR-03.5 | Ekspor PDF dan KMZ | Isi cocok dengan detail. Sukses tampil setelah berkas selesai | Spek 10 |

## Kebutuhan nonfungsional

| ID | Kebutuhan | Ukuran |
|---|---|---|
| NFR-01 | Peta jalan dan citra daring dengan atribusi | Atribusi tampil pada setiap basemap |
| NFR-02 | Data lokal | Tanpa akun dan server aplikasi |
| NFR-03 | Kamera, GPS, sensor arah | Diuji pada minimal satu perangkat fisik |
| NFR-04 | Koneksi terbatas | Mode pesawat: Riwayat terbuka, foto dapat diambil bila GPS mendapat posisi |
| NFR-05 | Privasi | Izin diminta saat dipakai, peringatan lokasi sebelum berbagi |
| NFR-06 | Ketahanan | Tidak ada foto berstatus tersimpan tanpa berkas |
| NFR-07 | Perhitungan dapat diuji | Unit test tanpa Flutter, kamera, GPS, atau database |

NFR-07 adalah tambahan rekomendasi dari brief. Target waktu respons dan kapasitas belum ditetapkan, dan spesifikasi meminta pengukuran dulu.

## Perbedaan antar sumber

| # | Perbedaan | Usulan |
|---|---|---|
| 1 | Spek menyebut Android sebagai usulan, brief menetapkan Android | Ikuti brief |
| 2 | Spek ingin data sasaran dikonfirmasi, brief menetapkan surveyor lapangan | Ikuti brief, tetap wawancarai |
| 3 | Judul menyebut TM-3, kode menghitung di bola bumi | Hitung di TM-3 |
| 4 | Desain menyebut galeri HP, kode menyimpan di folder aplikasi | [ADR-011](decisions/ADR-011-penyimpanan-foto.md) |
| 5 | Brief menyebut generate KML, spek melarang ekspor KML terpisah | KML hanya isi di dalam KMZ |
| 6 | Desain 0,1–100 m, sudut dangkal tidak dapat dipercaya | Batasi depresi, [ADR-012](decisions/ADR-012-offset.md) |
| 7 | "Dua halaman" pada 24.01, foto bisa lebih banyak | Halaman berlanjut otomatis |
| 8 | Teks titik 3 berbeda 1 m dari hitungan | Tampilkan hasil hitungan |

## Evaluasi kode lama terhadap New Flow

Bagian ini bahan belajar. Kode lama bukan acuan rancangan dan tidak diubah.

| Area | Kode saat ini | New Flow | Gap |
|---|---|---|---|
| Luas dan keliling | Bola bumi. Contoh menghasilkan 9.638 m² dan 400,57 m | TM-3: 9.598 m² dan 399,98 m | Besar |
| Zona | Per titik | Satu per bidang | Besar |
| Kamera | Satu foto, pratinjau, simpan | Beruntun, simpan otomatis | Besar |
| Offset | Tidak ada | 04.xx | Belum ada |
| Bidang dari foto | Tidak ada | 09.xx | Belum ada |
| Snap dan taut foto | Tidak ada | 02.10, 13.05 | Belum ada |
| Model | Satu `Survey` untuk semua | Titik foto dan bidang | Besar |
| Database | Satu kolom JSON, tanpa relasi | Relasi foto, bidang, sudut | Besar |
| Ekspor | GeoJSON, KML, PDF lat/lon | PDF dengan TM-3 dan QR, KMZ | Besar |
| Basemap | OSM, CARTO, kosong | Esri, OSM | Sedang |
| Fitur lama | Garis, titik GPS, konverter, filter, tema | Di luar cakupan | Perlu dikeluarkan setelah disetujui |
| Token tema | Sesuai Figma | Sama | Tidak ada |
| Uji GIS | Tidak ada | Wajib | Belum ada |

Bagian kode lama yang baik untuk dipelajari: tema, parameter TM-3, logika undo/redo, pembungkus peta, watermark, dan alur izin.

## Referensi

Sumber internal: spesifikasi v1.0, New Flow, dan brief. Tidak ada sumber luar yang dipakai.
