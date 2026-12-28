# Riset teknis

Dua belas pertanyaan yang sebelumnya bertanda belum terverifikasi. Kode [P-xx] merujuk ke [references.md](references.md).

## Ringkasan

| # | Pertanyaan | Jawaban singkat | Status |
|---|---|---|---|
| 1 | Apa definisi resmi TM-3? | Pasal 3 PMNA/KBPN 3/1997 | Terverifikasi |
| 2 | Apakah parameter di dokumen benar? | Ya, sama dengan peraturan dan EPSG | Terverifikasi |
| 3 | Bagaimana hubungan datum DGN95, WGS84, SRGI2013? | Transformasi nol, ketelitian 1 m. SRGI2013 menggantikan DGN95 | Terverifikasi untuk ketelitian ponsel |
| 4 | Bagaimana zona ditentukan? | Dari meridian tengah UTM ± 1,5° | Terverifikasi |
| 5 | Bolehkah memakai tile OSM? | Boleh dengan syarat, tidak untuk luring | Terverifikasi |
| 6 | Bolehkah memakai World Imagery? | Lewat akun dan kunci ArcGIS Location Platform [P-63] | **Deferred**. Tile asli belum diuji |
| 7 | Bagaimana format KML dan KMZ? | ZIP berisi satu KML utama | Terverifikasi dari Google. Naskah OGC belum |
| 8 | Format QR apa yang dibaca Kimar PDF Maps? | Tidak ada dokumentasi ditemukan | **Pending Validation** |
| 9 | Seberapa akurat GPS ponsel? | Sekitar 5 m, tergantung lingkungan | Terverifikasi secara umum, belum di HP uji |
| 10 | Seberapa akurat arah ponsel? | Pitch beberapa derajat, azimut 1°–90° | Terverifikasi, dan **mengubah penilaian offset** |
| 11 | Apakah rumus offset punya standar? | Trigonometri dasar, tanpa standar khusus | Rumus terhitung, akurasi lapangan pending |
| 12 | Apakah algoritma geometrinya baku? | Ya | Terverifikasi |

## 1–2. TM-3 menurut peraturan

Pasal 3 PMNA/KBPN No. 3 Tahun 1997 [P-01] menetapkan:

| Unsur | Isi pasal | EPSG:23835 [P-02] |
|---|---|---|
| Proyeksi | Transverse Mercator Nasional | Transverse Mercator |
| Lebar zona | 3° | 108°–111° BT |
| Meridian sentral | 1,5° di timur dan barat meridian sentral zona UTM | 109,5° |
| Faktor skala | 0,9999 | 0,9999 |
| Titik nol semu | x = 200.000 m, y = 1.500.000 m | Sama |
| Bidang referensi | Datum WGS-1984, a = 6.378.137 m | Datum DGN95, ellipsoid WGS 84 |

EPSG mencantumkan BPN sebagai sumber dan "Cadastre" sebagai cakupan. Jadi pemilihan TM-3 untuk bidang tanah punya dasar, bukan selera.

**Catatan kritis:** pasal yang sama mengatur pengukuran resmi oleh pihak berwenang. Memakai proyeksi yang sama tidak membuat hasil GeoMetric menjadi pengukuran resmi.

## 3. Datum

```mermaid
flowchart LR
  W["WGS84<br/>dipakai GPS"] ---|"EPSG:15912<br/>geser 0, ketelitian 1 m"| D["DGN95<br/>dipakai EPSG 23830-23845"]
  D -->|"digantikan"| S["SRGI2013<br/>acuan nasional sekarang"]
```

- EPSG:15912 mengisi pergeseran X, Y, Z dengan nol dan menulis ketelitian operasi 1 m [P-04].
- Pasal 3 ayat 5 [P-01] langsung menyebut datum WGS-1984.
- SRGI2013 memakai ITRF2008 pada epoch 2012.0 dan wajib menjadi acuan posisi penyelenggaraan informasi geospasial [P-06].

**Akibat:** menganggap DGN95 = WGS84 wajar selama galat ponsel beberapa meter. Untuk alat geodetik, anggapan ini tidak cukup, karena lempeng bumi bergerak dan acuan nasional sudah berganti. [ADR-007](decisions/ADR-007-datum.md) mempertahankan status Pending Validation sampai Anda menyetujui kalimatnya bersama dosen.

## 4. Penentuan zona

Aturan resmi dimulai dari zona UTM. Zona UTM 49 punya meridian tengah 111°. Ke barat 1,5° menjadi 109,5° (zona 49.1), ke timur 1,5° menjadi 112,5° (zona 49.2). Rumus di dokumen 03 menghasilkan angka yang sama:

```text
n = floor((110,35 - 93) / 3) = 5
CM = 94,5 + 3 x 5 = 109,5      EPSG = 23830 + 5 = 23835
```

Peraturan menulis kode zona tiga digit, misalnya 491. EPSG dan desain menulis 49.1. Maksudnya sama.

## 5. OpenStreetMap

Dari Tile Usage Policy [P-30]:

| Aturan | Akibat untuk rancangan |
|---|---|
| Alamat harus `https://tile.openstreetmap.org/{z}/{x}/{y}.png` | Jangan memakai alamat subdomain lama |
| User-Agent unik yang menyebut nama aplikasi | Wajib diatur. User-Agent bawaan library diblokir |
| Atribusi terlihat, tidak tersembunyi di balik tombol | Tampil di pojok peta, bukan hanya di Tentang |
| Ikuti header cache, atau simpan minimal 7 hari | Cache biasa boleh |
| Unduh massal dan pemakaian luring dilarang | Jangan menjanjikan peta luring |
| Tidak ada jaminan layanan | Penyedia harus dapat diganti |

Untuk gambar statis dan cetak [P-31], kredit diletakkan di samping peta dan alamat openstreetmap.org/copyright ikut dicetak. Ada pengecualian untuk area kecil, tetapi menulis kredit selalu lebih aman.

## 6. Esri World Imagery

Yang terbaca [P-32]: lisensinya Esri Master License Agreement, teks atribusinya "Esri, Vantor, Earthstar Geographics, and the GIS User Community", dan layer ini tidak ditujukan untuk ekspor tile luring. Cuplikan dokumentasi [P-34] menyebut kewajiban "Powered by Esri".

Pemakaian tanpa akun: dokumentasi Esri mewajibkan akun ArcGIS untuk layanannya [P-60], dan kunci atau identitas ArcGIS untuk memakai kontennya di Leaflet [P-61]. Ketentuan situsnya membolehkan pemakaian nonkomersial, tetapi melarang akses di luar browser atau produk Esri [P-62]. Tidak ada izin tanpa akun yang ditemukan, jadi integrasinya **Deferred** dan disembunyikan dari pengguna. Keadaannya di kode dijelaskan di [home-and-basemap.md](home-and-basemap.md).

Perjanjian ArcGIS Location Platform sudah dibaca [P-63]: hasil statis seperti PDF diperbolehkan, cache mengikuti header server, dan kredit wajib. Halaman harga mencantumkan alamat tile World Imagery yang dipakai aplikasi [P-64]. Yang belum: tile asli dengan kunci sendiri.

## 7. KML dan KMZ

- KMZ adalah ZIP. Berkas utamanya biasa bernama `doc.kml`, dan cukup satu KML [P-35].
- Gambar diletakkan di subfolder dan dirujuk dengan alamat relatif terhadap `doc.kml` [P-35].
- Koordinat ditulis `bujur,lintang[,ketinggian]` [P-36].
- `LinearRing` berisi minimal empat pasangan, dan yang terakhir sama dengan yang pertama [P-36]. Bidang empat sudut ditulis lima pasangan.

## 8. Kimar PDF Maps

Tiga pencarian tidak menemukan dokumentasi format QR. Satu-satunya petunjuk: cuplikan AppBrain [P-42] menyebut aplikasi Geotag and Measure (TM3) menambahkan kode QR di laporan PDF untuk dibuka di Google Maps dan Kimar PDF Maps, dan kedua aplikasi tampak dari pengembang yang sama.

Artinya fitur itu nyata, tetapi formatnya tidak diketahui. "WKT" di desain adalah **contoh**, dan teks desain sendiri menulis "contoh WKT".

**Cara memvalidasi tanpa menebak:** buat satu laporan dengan aplikasi referensi, pindai QR-nya dengan pemindai umum, lalu baca teksnya.

## 9. Akurasi GPS ponsel

| Sumber | Angka | Catatan |
|---|---|---|
| GPS.gov [P-12] | Radius 4,9 m di langit terbuka | Memburuk di dekat bangunan, jembatan, dan pohon |
| Zandbergen dan Barbeau 2011 [P-13] | Median 5,0–8,5 m | Ponsel lama, luar ruang, diam |
| Android [P-10] | `accuracy` = radius 68% | Kira-kira 1 dari 3 posisi berada di luar radius itu |

Contoh ± 2 sampai ± 4 m di desain adalah keadaan baik, bukan keadaan yang boleh dijanjikan.

## 10. Akurasi arah

Elias dan Maas [P-14] membandingkan ponsel dengan alat inersia yang lebih teliti:

- Pitch dan roll: beberapa derajat, rata-rata di bawah 2°.
- Azimut: antara 1° dan 90°. Terburuk saat bergerak atau dekat gangguan magnet.
- Metode fusi terbaik mereka memberi galat di bawah 30° pada **setengah** pengukuran.

Dampak pada sasaran, dihitung dengan `2·d·sin(galat/2)`:

| Jarak | Azimut meleset 5° | 10° | 30° |
|---:|---:|---:|---:|
| 3 m | 0,26 m | 0,52 m | 1,55 m |
| 5 m | 0,44 m | 0,87 m | 2,59 m |
| 10 m | 0,87 m | 1,74 m | 5,18 m |

Pitch meleset 2° pada tinggi 1,5 m dan sudut 8,5° mengubah jarak 10,0 m menjadi 13,2 m. Batas 8,5° dari analisis pertama memakai galat 1°, sehingga **mungkin terlalu longgar**. Nilai akhirnya tetap harus dari uji perangkat.

## 11. Offset

Rumusnya trigonometri segitiga siku-siku. Tidak ditemukan standar resmi untuk pengukuran offset memakai tinggi dan kemiringan ponsel. Rumus dan angka contoh dihitung sendiri di [07-spatial-algorithms.md](07-spatial-algorithms.md), sedangkan akurasi lapangan belum diketahui.

## 12. Algoritma geometri

| Algoritma | Dasar | Hal penting dari sumber |
|---|---|---|
| Transverse Mercator | [P-07], [P-08] | Deret Krüger yang diperluas punya galat di bawah 5 nm dalam 3.900 km dari meridian tengah |
| Shoelace | [P-20], [P-21] | Dinyatakan untuk poligon sederhana |
| Ray casting | [P-22] | Titik **tepat di batas** dapat terbaca dalam atau luar. Karena itu batas harus diperiksa terpisah |
| Uji orientasi | [P-23] | Pembulatan dapat membalik hasil bila nilainya dekat nol. Karena itu perlu toleransi |
| Centroid | [P-24] | Tidak selalu berada di dalam poligon |
| Point on surface | [P-24] | Dijamin berada di dalam |

## Pertanyaan yang tersisa

1. Tile Esri asli dengan kunci sendiri. Perjanjiannya sudah dibaca, dan hasil statis seperti PDF diperbolehkan [P-63].
2. Format QR Kimar PDF Maps.
3. Akurasi GPS, pitch, dan azimut pada HP uji.
4. Apakah perubahan PMNA 3/1997 menyentuh Pasal 3.
5. Apakah dosen meminta SRGI2013 disebut di laporan.
