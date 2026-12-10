# Konsep produk

## Bagian A. Materi belajar

**Stage 01 Product Concept.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

Konsep produk adalah jawaban singkat atas empat pertanyaan: siapa yang dibantu, masalahnya apa, bantuannya apa, dan apa yang sengaja tidak dikerjakan.

### 2. Tujuan

Memberi satu ukuran untuk menilai setiap ide fitur. Bila sebuah ide tidak membantu surveyor menghubungkan foto, koordinat, dan batas, ide itu ditolak.

### 3. Permasalahan yang diselesaikan

Tanpa konsep yang jelas, proyek mudah berubah menjadi kumpulan fitur peta. Kode lama adalah contohnya: ada konverter koordinat, garis, dan tema, tetapi belum ada cara menyusun bidang dari foto.

### 4. Cara kerja

1. Mulai dari kejadian nyata: surveyor pulang membawa foto dan catatan yang terpisah.
2. Cari kerugiannya: foto tertukar, bentuk bidang salah.
3. Tentukan perubahan yang diinginkan: foto dan koordinat lahir bersama.
4. Pilih kemampuan minimum yang menghasilkan perubahan itu.
5. Tulis batasnya: hasil adalah estimasi.

### 5. Hubungan dengan GeoMetric

Tiga FR adalah tiga langkah dari satu cerita, bukan tiga aplikasi: **kumpulkan bukti** (FR-01), **bentuk bidang** (FR-02), **serahkan hasil** (FR-03).

### 6. Contoh kasus sederhana

Bu Rini mengukur kebun berpatok empat. Dengan cara lama ia memotret empat patok, menulis empat koordinat, lalu mencocokkannya di rumah. Dengan GeoMetric ia memotret empat kali, mengetuk empat pin sesuai keliling, lalu membagikan PDF. Bu Rini adalah tokoh contoh, bukan hasil wawancara.

### 7. Contoh teknis

Uji sebuah ide dengan tabel kecil:

| Ide | Membantu FR | Ada di New Flow? | Putusan |
|---|---|---|---|
| Snap sudut ke foto | FR-02 | Ya, 02.10 | Masuk |
| Konverter koordinat | Tidak langsung | Tidak | Di luar cakupan |
| Mengenali patok dengan AI | Tidak | Tidak | Di luar cakupan |

### 8. Diagram

```mermaid
flowchart LR
  A["Foto dan koordinat terpisah"] --> B["Urutan tertukar"]
  B --> C["Bentuk dan luas salah"]
  C --> D["Laporan diragukan"]
  E["FR-01: foto + posisi"] -.->|mencegah| A
  F["FR-02: urutan terlihat"] -.->|mencegah| B
  G["FR-03: laporan dengan sumber"] -.->|mencegah| D
```

### 9. Alternatif pendekatan

| Pendekatan | Kapan cocok |
|---|---|
| Aplikasi khusus alur bidang tanah (dipilih) | Pengguna mengulang pekerjaan yang sama |
| Aplikasi GIS umum seperti QGIS atau QField | Pengguna sudah paham layer dan CRS |
| Kamera bergeotag ditambah spreadsheet | Jumlah titik sangat sedikit |
| Alat GNSS geodetik | Batas resmi |

### 10. Kelebihan dan kekurangan

**Kelebihan:** alur pendek, istilah sederhana, sumber setiap titik terlihat.

**Kekurangan:** tidak seluwes aplikasi GIS umum, dan ketelitiannya terbatas pada ponsel.

### 11. Risiko dan keterbatasan

Masalah pengguna masih berupa asumsi. Bila wawancara menunjukkan surveyor sudah puas dengan alatnya, nilai pembeda GeoMetric harus ditulis ulang. Risiko kedua, pengguna mengira hasilnya resmi.

### 12. Kesimpulan pembelajaran

Konsep yang baik lebih banyak menolak daripada menambah. Anda harus dapat menjelaskan GeoMetric dalam satu kalimat: *aplikasi yang membuat foto patok, koordinat, dan batas bidang menjadi satu data yang dapat diperiksa*.

## Bagian B. Rincian

## Masalah

Bayangkan surveyor pulang dengan 20 foto patok di galeri dan 20 koordinat di buku catatan. Ia harus menebak foto mana milik sudut mana. Satu urutan tertukar mengubah bentuk dan luas bidang.

GeoMetric menyatukan foto, koordinat, dan urutan batas dalam satu data.

**Asumsi:** masalah ini diambil dari spesifikasi sebagai hipotesis. Belum ada wawancara yang membuktikannya.

## Pengguna

**Disepakati:** surveyor lapangan, satu pengguna, tanpa akun, admin, atau sinkronisasi.

## Tiga kemampuan

| | Apa | Mengapa | Hasil |
|---|---|---|---|
| FR-01 Foto Geotag | Memotret sambil merekam posisi HP atau perkiraan posisi objek | Bukti foto tidak terpisah dari koordinat | Titik foto |
| FR-02 Buat Bidang | Menyusun titik foto atau menggambar di peta | Batas menjadi poligon yang dapat dihitung | Luas, keliling, panjang sisi |
| FR-03 Riwayat dan Laporan | Membuka kembali, mengelola, mengekspor | Hasil dapat diserahkan | PDF, KMZ, QR |

## Nilai pembeda

- Kamera beruntun: satu sesi untuk semua sudut.
- Bidang menyimpan salinan koordinat, sehingga tidak rusak saat foto dihapus.
- Sumber setiap titik selalu terlihat: GPS, estimasi, atau manual.

## Di luar cakupan

**Fakta (spesifikasi):** pengukuran garis mandiri, titik GPS tanpa foto, konverter koordinat, impor foto bebas, ekspor GeoJSON/KML terpisah, tema khusus, pengurutan foto dengan seret.

**Disepakati:** login, admin, cloud, dan backend. Estimasi objek bukan computer vision, sehingga YOLO, OpenCV, dan LiDAR tidak dibutuhkan.

## Batas penggunaan

Hasil adalah estimasi untuk pendataan awal. Hasil bukan dasar hukum batas atau kepemilikan tanah. Kalimat ini harus tampil di detail, PDF, dan layar Tentang.

## Ukuran keberhasilan demonstrasi

1. Pengguna menemukan foto asal sebuah sudut.
2. Bidang yang disimpan dapat dibuka lagi setelah aplikasi ditutup.
3. Nama, urutan titik, luas, dan keliling sama di peta, PDF, dan KMZ.
4. Mahasiswa dapat menjelaskan rumus luas dan zona TM-3 yang dipakai.

## Yang perlu divalidasi ke narasumber

Cara mengukur sekarang, data yang dicatat per patok, penerima laporan, format yang diterima, dan apakah Kimar PDF Maps benar dipakai.

## Referensi

Sumber internal: spesifikasi `GeoMetric.md` v1.0 dan New Flow. Bagian ini tidak memakai sumber luar. Klaim tentang kebutuhan surveyor berstatus **Asumsi**.
