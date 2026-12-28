# Sistem koordinat dan transformasi

## Bagian A. Materi belajar

**Stage 03 Coordinate Reference System.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**CRS** (Coordinate Reference System) adalah aturan membaca koordinat. **WGS84** adalah acuan GPS dengan satuan derajat. **TM-3** adalah proyeksi Transverse Mercator dengan zona selebar 3°, satuannya meter.

Definisi resmi TM-3 ada di Pasal 3 PMNA/KBPN No. 3 Tahun 1997 [P-01].

### 2. Tujuan

Mengubah lokasi menjadi angka yang dapat dihitung dengan rumus bidang datar, sambil menjaga supaya kesalahannya tetap kecil.

### 3. Permasalahan yang diselesaikan

Satu derajat bujur tidak punya panjang tetap: sekitar 111 km di khatulistiwa dan nol di kutub. Karena itu lat/lon tidak dapat langsung dimasukkan ke rumus luas.

### 4. Cara kerja

Empat langkah, dari bumi ke meter:

1. **Ellipsoid.** Bumi dianggap bola yang dipepatkan, a = 6.378.137 m.
2. **Datum.** Ellipsoid ditempelkan pada posisi tertentu terhadap bumi.
3. **Proyeksi.** Bayangkan kertas digulung menjadi silinder rebah mengelilingi satu garis bujur. Titik bumi dipindah ke kertas itu, lalu kertas dibuka.
4. **Penomoran.** Asal digeser 200.000 m dan 1.500.000 m supaya tidak ada angka negatif di Indonesia.

Faktor skala 0,9999 sengaja membuat meridian tengah sedikit terlalu pendek. Akibatnya kesalahan dibagi rata: agak pendek di tengah, tepat pada jarak sekitar 0,8° dari tengah, dan agak panjang di tepi.

### 5. Hubungan dengan GeoMetric

Koordinat disimpan sebagai WGS84 karena itulah keluaran GPS. TM-3 dihitung saat dibutuhkan untuk luas, keliling, dan tabel laporan. Judul proyek menyebut TM-3, sehingga angka hasil harus benar-benar berasal dari sana.

### 6. Contoh kasus sederhana

Kulit jeruk utuh tidak dapat diratakan tanpa sobek. Potong tipis dari atas ke bawah, maka setiap potongan hampir rata. Satu potongan adalah satu zona TM-3.

### 7. Contoh teknis

Titik 110,35° BT:

```text
n    = floor((110,35 - 93) / 3) = floor(5,78) = 5
CM   = 94,5 + 3 x 5 = 109,5
EPSG = 23830 + 5 = 23835            nama zona 49.1
jarak dari CM = 0,85 derajat, sekitar 93,8 km ke timur
E    = 200.000 + 93.768 = 293.768 m  cocok dengan desain
```

Periksa dengan aturan resmi: meridian tengah UTM 49 adalah 111°, dikurangi 1,5° menjadi 109,5°.

### 8. Diagram

Diagram alur ada pada Bagian B. Diagram ini menunjukkan pembagian zona:

```mermaid
flowchart LR
  U["UTM zona 49<br/>CM 111"] -->|"- 1,5"| A["TM-3 zona 49.1<br/>CM 109,5<br/>108-111 BT"]
  U -->|"+ 1,5"| B["TM-3 zona 49.2<br/>CM 112,5<br/>111-114 BT"]
```

### 9. Alternatif pendekatan

Bidang contoh yang sama, dihitung dengan lima cara:

| Cara | Luas | Selisih dari TM-3 |
|---|---:|---:|
| **TM-3 zona 49.1** | 9.597,78 m² | - |
| UTM zona 49 | 9.591,15 m² | −0,07% |
| Bola bumi (kode lama) | 9.638,38 m² | +0,42% |
| Web Mercator | 9.836,57 m² | +2,49% |
| Rumus luas pada derajat | Bukan meter persegi | Tidak bermakna |

Alternatif kelima yang sah adalah luas geodesik di ellipsoid. Tepat untuk wilayah luas, tetapi sulit dihitung ulang dengan tangan.

### 10. Kelebihan dan kekurangan

**Kelebihan TM-3:** diatur untuk pertanahan, satuan meter, distorsi luas paling besar sekitar 0,05% di dalam zona.

**Kekurangan:** Indonesia terbagi 16 zona. Koordinat dari zona berbeda tidak boleh dicampur, dan angka E/N tanpa nama zona menjadi ambigu.

### 11. Risiko dan keterbatasan

- Bidang melintasi bujur batas zona. Solusi: satu zona untuk seluruh bidang.
- Lat dan lon tertukar. Solusi: tipe data dengan nama.
- DGN95 dianggap sama dengan WGS84. EPSG menulis ketelitian 1 m untuk anggapan ini [P-04].
- DGN95 sudah digantikan SRGI2013 [P-05], [P-06]. Untuk ponsel dampaknya kecil, tetapi harus disebut di laporan.

### 12. Kesimpulan pembelajaran

Proyeksi adalah pilihan kesalahan yang disengaja dan terukur. Yang perlu Anda kuasai saat sidang: **mengapa meter, mengapa zona 49.1, mengapa satu zona per bidang, dan mengapa hasilnya 9.598, bukan 9.600.**

## Bagian B. Rincian

## Analogi

Lat/lon seperti alamat pada kulit jeruk. TM-3 seperti kulit yang diratakan per potongan sempit supaya bisa diukur dengan penggaris. Makin sempit potongannya, makin kecil sobekannya.

## Alur

```mermaid
flowchart LR
  A["GPS atau ketukan peta<br/>WGS84 lat, lon"] --> B["Simpan apa adanya"]
  B --> C["Pilih satu zona<br/>untuk seluruh bidang"]
  C --> D["Proyeksikan semua sudut<br/>E, N meter"]
  D --> E["Luas, keliling, sisi, pusat"]
  E --> F["Pusat dikembalikan ke lat, lon<br/>untuk QR"]
```

Peta memakai Web Mercator (EPSG:3857) hanya untuk tampilan. Jangan menghitung luas dari koordinat layar atau Web Mercator.

## Parameter TM-3

| Parameter | Nilai |
|---|---|
| Lebar zona | 3° |
| Lintang asal | 0° |
| Meridian tengah | 94,5° + 3n, n = 0..15 |
| Faktor skala k₀ | 0,9999 |
| False easting | 200.000 m |
| False northing | 1.500.000 m |
| Ellipsoid | WGS84 |
| EPSG | 23830 (46.2) sampai 23845 (54.1) |

**Terverifikasi** pada 27 Desember 2026: sama dengan Pasal 3 PMNA/KBPN 3/1997 [P-01] dan EPSG [P-02], [P-03]. Rumus zona di bawah memberi hasil yang sama dengan aturan "1,5° di barat dan timur meridian tengah UTM".

### Mencari zona

```text
n    = floor((lon - 93) / 3)        untuk 93 ≤ lon < 141
CM   = 94,5 + 3n
EPSG = 23830 + n
```

Contoh: lon 110,35 → n = 5 → CM 109,5 → EPSG 23835 → zona 49.1.

## Hasil verifikasi angka desain

Dihitung dua kali: deret Krüger yang ditulis terpisah, dan proj4dart 3.0.1. Keduanya sama sampai milimeter.

| Titik | Lat, lon | E hitung | N hitung | Teks desain |
|---|---|---:|---:|---|
| 1 | −7,700000, 110,350000 | 293767,979 | 648518,736 | 293768, 648519 ✓ |
| 2 | −7,700000, 110,351088 | 293888,011 | 648518,497 | 293888, 648518 ✓ |
| 3 | −7,700723, 110,351088 | 293887,852 | 648438,537 | 293888, 648438 ✗ (seharusnya 648439) |
| 4 | −7,700723, 110,350000 | 293767,820 | 648438,776 | 293768, 648439 ✓ |

Titik 3 berbeda 1 m pada digit terakhir karena pembulatan. Aplikasi harus menampilkan hasil hitungan, bukan meniru teks desain.

Luas dari koordinat itu **9.597,78 m²** dan keliling **399,98 m**, bukan tepat 9.600 dan 400. Selisihnya berasal dari pembulatan lat/lon enam desimal pada contoh. Angka 9.600 hanya boleh menjadi harapan uji pada koordinat datar terkontrol.

## Satu zona untuk satu bidang

Kode saat ini memilih zona **per titik** (`project()` di `lib/core/gis/coordinates.dart`). Untuk titik tunggal itu benar. Untuk bidang yang melintasi batas zona, hasilnya rusak.

Uji: bidang 120 × 80 m tepat di bujur 111°.

| Cara | Luas |
|---|---:|
| Satu zona 49.1 untuk semua sudut | 9.604,58 m² |
| Zona per titik | 26.474.187 m² |

**Rekomendasi:** pilih zona dari titik tengah bujur bidang, pakai untuk semua sudut, lalu simpan kode EPSG-nya bersama bidang. Saat sudut digeser, zona ditentukan ulang dari seluruh bentuk.

## Distorsi

| Posisi | Skala |
|---|---:|
| Meridian tengah | 0,99990 |
| Lokasi contoh Sleman | 1,0000083 |
| Tepi zona di khatulistiwa | sekitar 1,00024 |

Dampak luas dua kali lipat selisih skala: paling besar sekitar 0,05%, atau 5 m² pada satu hektare. Jauh lebih kecil daripada galat GPS. **Rekomendasi:** laporkan luas pada bidang TM-3 dan sebutkan zonanya, tanpa koreksi ke permukaan tanah.

## Tiga arah utara

| Utara | Acuan | Dipakai |
|---|---|---|
| Magnetik | Jarum kompas | Bacaan sensor |
| Sebenarnya | Kutub geografis | Azimut yang disimpan |
| Grid | Sumbu N TM-3 | Perhitungan offset di TM-3 |

Selisih utara grid dan sebenarnya di lokasi contoh 0,114°. Pada jarak 3 m pergeserannya 6 mm, pada 100 m 0,20 m. Kecil, tetapi tetap dimasukkan agar rumusnya benar.

## Datum

DGN95 dan WGS84 dianggap sama (transformasi nol). EPSG:15912 memakai anggapan yang sama dengan ketelitian 1 m [P-04], dan Pasal 3 ayat 5 langsung menyebut datum WGS-1984 [P-01]. Untuk akurasi ponsel beberapa meter ini wajar. Untuk pengukuran teliti tidak cukup, karena acuan nasional sudah menjadi SRGI2013 [P-06]. Lihat [ADR-007](decisions/ADR-007-datum.md).

## Urutan sumbu

| Tempat | Urutan |
|---|---|
| Layar | lat, lon |
| `LatLng` | lat, lon |
| proj4dart `Point(x, y)` | lon, lat |
| KML/KMZ | lon, lat |
| WKT | lon lat |
| Tautan Google Maps | lat, lon |

Pakai tipe `GeoCoordinate` dengan parameter bernama. Jangan mengirim dua `double` tanpa nama.

## Referensi

[P-01] sampai [P-08]. Parameter, batas zona contoh, dan transformasi datum **terverifikasi**. Halaman EPSG yang dibuka hanya zona 46.2, 49.1, dan 54.1, bukan ke-16 zona. Angka perbandingan luas dihitung sendiri dengan deret Krüger.
