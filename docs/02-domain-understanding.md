# Pemahaman domain GIS

## Bagian A. Materi belajar

**Stage 02 Domain Understanding.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

GIS (Geographic Information System) adalah sistem untuk menyimpan, menghitung, dan menampilkan data yang punya lokasi di bumi. Data itu selalu terdiri dari dua bagian: **di mana** (geometri) dan **apa** (atribut).

### 2. Tujuan

Memberi bahasa yang sama untuk membahas foto, titik, bidang, dan peta, sehingga keputusan teknis dapat dijelaskan tanpa menyebut nama library.

### 3. Permasalahan yang diselesaikan

Angka `293768, 648519` tidak berarti apa pun sendirian. Konsep GIS menjawab: ini meter atau derajat, dihitung dari mana, seberapa dapat dipercaya, dan titik ini mewakili apa.

### 4. Cara kerja

Bayangkan lima lapis penjelasan, dari dunia nyata ke berkas:

1. **Dunia nyata:** kebun dengan empat patok.
2. **Geometri:** empat titik terurut yang menutup menjadi poligon.
3. **Acuan:** titik ditulis dalam WGS84, lalu dihitung dalam TM-3.
4. **Analisis:** luas, keliling, dan foto yang berada di dalam.
5. **Pertukaran:** KMZ yang dapat dibuka aplikasi lain.

Bila satu lapis salah, semua lapis di bawahnya ikut salah.

### 5. Hubungan dengan GeoMetric

Setiap layar New Flow memakai lapis itu. Kamera menghasilkan titik dan atribut (07.04), penyusunan bidang membentuk poligon (09.05), laporan memperlihatkan hasil dan acuannya (23.02).

### 6. Contoh kasus sederhana

Tulis alamat rumah Anda dengan tiga cara: "sebelah masjid", nomor jalan, dan lat/lon. Ketiganya menunjuk tempat yang sama dengan acuan berbeda. CRS adalah kesepakatan agar orang lain membaca alamat itu dengan benar.

### 7. Contoh teknis

Satu titik foto dengan geometri dan atribut dalam bentuk mudah dibaca:

```text
geometri : POINT(110.351088 -7.700000)      WGS84, urutan lon lat
atribut  : nama = "Saluran timur"
           sumber = gps, akurasi = 4 m, waktu = 20 Des 2026 08.15
```

Hapus baris atribut `sumber` dan `akurasi`, maka pembaca tidak tahu lagi apakah titik itu hasil GPS atau tebakan di citra.

### 8. Diagram

```mermaid
flowchart TD
  P["Point<br/>pin foto"] --> L["LineString<br/>2 titik, belum menutup"]
  L --> Y["Polygon<br/>3+ titik, menutup"]
  Y --> A["Luas, keliling"]
  Y --> R["Hubungan: foto di dalam?"]
  B["Raster<br/>citra satelit"] -.->|dijiplak| Y
```

### 9. Alternatif pendekatan

| Pilihan | Dipakai GeoMetric | Alternatif | Kapan alternatif lebih baik |
|---|---|---|---|
| Model data | Vektor untuk bidang | Raster | Data permukaan seperti ketinggian |
| Perhitungan | Bidang datar TM-3 | Geodesik | Wilayah sangat luas atau lintas zona |
| Digitasi | Manual oleh pengguna | Ekstraksi otomatis | Ribuan objek dan citra seragam |

### 10. Kelebihan dan kekurangan

**Vektor:** ringkas dan dapat dihitung, tetapi batasnya tampak setegas garis walaupun posisinya tidak pasti.

**Raster:** kaya informasi visual, tetapi tidak tahu mana yang disebut "bidang".

### 11. Risiko dan keterbatasan

Geometri terlihat meyakinkan. Garis hijau yang rapi tidak menandakan titiknya akurat. Citra juga dapat bergeser terhadap posisi sebenarnya, sehingga hasil digitasi mewarisi pergeseran itu.

### 12. Kesimpulan pembelajaran

Selalu sebut tiga hal saat menunjukkan koordinat: **acuan, sumber, dan ketelitian**. RFC 7946 bahkan melarang jumlah desimal ditafsirkan sebagai tingkat ketidakpastian [P-38].

## Bagian B. Rincian

## Empat hal yang sering tercampur

| Jenis | Pertanyaan | Contoh GeoMetric |
|---|---|---|
| Konsep GIS | Apa maknanya di dunia nyata? | Poligon, CRS, datum |
| Algoritma | Bagaimana menghitungnya? | Shoelace, ray casting |
| Library | Kode siapa yang dipakai? | proj4dart, flutter_map |
| Teknologi | Di mana berjalan? | Android, SQLite |

Mengganti proj4dart tidak mengubah konsep TM-3. Mengganti TM-3 mengubah angka hasil.

## Konsep

### Data

| Konsep | Definisi | Cara kerja | Di GeoMetric | Mengapa perlu | Risiko bila salah |
|---|---|---|---|---|---|
| Spatial data | Data yang punya lokasi | Koordinat + acuan | Titik foto, sudut bidang | Inti aplikasi | Angka tanpa acuan tidak bermakna |
| Attribute data | Keterangan non-lokasi | Kolom biasa | Nama, waktu, akurasi, metode | Menjelaskan titik | Titik tidak dapat dilacak |
| Vector data | Objek dari titik koordinat | Titik, garis, poligon | Bidang "Kebun Sleman" | Dapat dihitung luasnya | - |
| Raster data | Gambar dari piksel | Kisi berwarna | Citra satelit | Latar untuk digitasi | Citra dapat bergeser beberapa meter, sudut ikut bergeser |

### Geometri

| Konsep | Definisi | Cara kerja | Di GeoMetric | Mengapa perlu | Risiko bila salah |
|---|---|---|---|---|---|
| Point | Satu lokasi | Satu pasang koordinat | Pin foto | Bukti lapangan | Posisi HP dianggap posisi patok |
| LineString | Urutan titik terhubung | Minimal dua titik | Garis sebelum bidang tertutup | Umpan balik saat menyusun | Diperlakukan sebagai bidang |
| Polygon | Garis yang menutup | Titik terakhir kembali ke awal | Bidang tanah | Punya luas | Sisi penutup lupa dihitung: keliling 320 m, bukan 400 m |
| Vertex | Sudut poligon | Koordinat + nomor urut | Sudut 1–4 | Urutan menentukan bentuk | A-B-D-C menjadi bentuk silang |

### Acuan koordinat

| Konsep | Definisi | Cara kerja | Di GeoMetric | Mengapa perlu | Risiko bila salah |
|---|---|---|---|---|---|
| CRS | Aturan membaca koordinat | Datum + sistem sumbu + proyeksi | EPSG:4326, EPSG:23835 | Angka dapat dibandingkan | Bidang pindah lokasi |
| Geographic CS | Posisi pada bumi lengkung | Sudut derajat | GPS, penyimpanan | Universal | Derajat dipakai seolah meter |
| Projected CS | Posisi pada bidang datar | Meter timur dan utara | Perhitungan luas | Rumus datar berlaku | Salah zona, angka kacau |
| Datum | Kaitan ellipsoid dengan bumi | Titik acuan | WGS84, DGN95 | Titik yang sama punya angka yang sama | Bergeser, pada datum lama bisa ratusan meter |
| Ellipsoid | Bentuk bumi yang dipepatkan | Sumbu a dan pepatan f | WGS84: a = 6.378.137 m | Dasar proyeksi | Memakai bola: luas contoh meleset 0,42% |
| Latitude/Longitude | Sudut utara-selatan dan timur-barat | Derajat | −7,700000, 110,350000 | Bahasa GPS | Tertukar, titik pindah benua |
| Easting/Northing | Jarak ke timur dan utara dari asal semu | Meter | E 293768, N 648519 | Masuk rumus Euclidean | Tertukar pada tabel laporan |
| WGS84 | Acuan yang dipakai GPS | Datum + ellipsoid | Nilai baku tersimpan | Satu sumber kebenaran | - |
| Map projection | Meratakan bumi | Fungsi matematis | Lat/lon ke E/N | Kertas dan layar datar | Selalu ada distorsi |
| Transverse Mercator | Silinder rebah di sepanjang satu meridian | Akurat dekat meridian tengah. Skala 0,9999 membuat silinder sedikit memotong ellipsoid | Dasar TM-3 | Distorsi kecil pada zona sempit | Dipakai jauh dari zona |
| TM-3 | Transverse Mercator dengan zona 3° | 16 zona Indonesia | Zona 49.1 untuk Sleman | Ditetapkan Pasal 3 PMNA/KBPN 3/1997 untuk pendaftaran tanah [P-01] | Zona dikunci 49.1 untuk semua daerah |

### Kegiatan

| Konsep | Definisi | Cara kerja | Di GeoMetric | Mengapa perlu | Risiko bila salah |
|---|---|---|---|---|---|
| Geotagging | Memberi lokasi pada foto | Pasangkan foto dan posisi | FR-01 | Bukti berlokasi | Posisi lama melekat ke foto baru |
| Digitization | Menjiplak objek dari peta | Ketuk, simpan koordinat | Gambar Manual | Mengukur tanpa ke lokasi | Diberi akurasi GPS palsu |
| Spatial analysis | Menghitung dari lokasi | Luas, keliling, pusat | Panel ukuran | Tujuan produk | Menghitung geometri tidak valid |
| Spatial relationship | Hubungan antar objek | Di dalam, di luar, di batas | Foto dalam bidang | Dokumentasi otomatis | Foto milik bidang lain ikut laporan |
| Spatial accuracy | Kedekatan dengan posisi sebenarnya | Dinyatakan ± meter | ± 3 m | Pengguna tahu batasnya | Angka 9.600,00 dikira pasti |
| Interoperability | Data dapat dibaca aplikasi lain | Format terbuka | KMZ | Dapat dibuka di aplikasi GIS lain | Urutan lon, lat tertukar |

## Kesalahan paling mahal

**Presisi bukan akurasi.** Enam desimal berarti langkah sekitar 0,11 m di Sleman. Ponsel dengan akurasi ± 3 m tetap ± 3 m walaupun ditampilkan sepuluh desimal.

## Referensi

[P-01] dan [P-02] untuk TM-3, [P-38] untuk makna desimal, [P-24] untuk istilah geometri. Rincian di [references.md](references.md).
