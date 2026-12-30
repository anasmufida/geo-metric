# Beranda dan peta dasar

Dokumen ini menjelaskan halaman Beranda dan peta dasar yang sudah ada di kode. Desainnya dari New Flow 01.01 (`28:44829`) dan sheet 02.08 (`28:45295`).

**Phase 02.1, 29 Desember 2026: Completed with Deferred Scope**

| Bagian | Status |
|---|---|
| OpenStreetMap | **Completed**, dengan beberapa uji iOS yang tertunda |
| Citra satelit Esri | **Deferred**. Kodenya disimpan, tidak ditawarkan ke pengguna |
| Sisa uji iOS | **Pending Verification**, daftarnya di [Pengujian](#pengujian) |

## Susunan kode

| Berkas | Tanggung jawab |
|---|---|
| `lib/core/map/basemap.dart` | Daftar peta dasar: nama, alamat tile, kredit, batas zoom, kebutuhan kunci |
| `lib/core/map/map_config.dart` | Titik awal, zoom awal, kunci, User-Agent, ukuran cache, batas waktu |
| `lib/core/map/network_tiles.dart` | Mengambil tile: batas waktu, cache, dan galat tanpa URL |
| `lib/core/map/tile_failure.dart` | Daftar penyebab gagal dan cara mengenalinya |
| `lib/core/map/widgets/geo_map.dart`, `lib/core/map/map_load.dart` | Peta bersama dan tahap pemuatannya, sejak Phase 03 |
| `lib/shared/widgets/map/map_footer.dart` | Pesan pemuatan dan kredit |
| `lib/shared/widgets/sheets/option_sheet.dart` | Sheet pilihan, dipakai untuk peta dasar |
| `lib/features/home/presentation/pages/guide_page.dart` | Halaman Bantuan: tujuan aplikasi, tiga langkah, dan keadaan lain |
| `lib/features/home/presentation/pages/home_page.dart` | Susunan halaman |
| `.../widgets/home_header.dart` | Logo, nama aplikasi, tombol bantuan |
| `.../widgets/home_map_preview.dart` | Bingkai peta, tombol lokasi, tombol ganti peta |
| `.../widgets/home_action_cards.dart` | Kartu Foto Geotag dan Buat Bidang |

Pengaturan peta ada di `core/map`, bukan di `home`, supaya halaman Peta memakainya tanpa mengimpor Beranda. Navigasi bawah ada di `AppShell`, dijelaskan di [Kerangka, halaman Peta, dan lokasi](map-and-location.md). Tes arsitektur menolak `core` yang mengimpor fitur.

## Peta

- **Titik awal** Pontianak, `-0.0263, 109.3425`, zoom 15. Ini nilai tetap, **bukan posisi pengguna**. Titik biru baru muncul setelah tombol lokasi ditekan dan posisi didapat. Caranya dijelaskan di [Posisi bersama Beranda dan Peta](map-and-location.md#posisi-bersama-beranda-dan-peta).
- **Gerakan:** geser, cubit, dan ketuk dua kali. Putar dimatikan.
- **Tinggi peta** mengikuti sisa layar, paling kecil 280. Halaman hanya bergulir jika isinya tidak muat. Menggeser di atas peta menggerakkan peta, jadi halaman digulir dari header atau kartu.
- **`MapController`** dibuat sekali di State `HomeMapPreview` dan dilepas di `dispose`. Pengendali tidak dibuat ulang saat peta diganti.

## State

Status tile dan pengendali memakai `setState`, karena hanya dipakai satu widget. Pilihan peta dasar dipakai Beranda dan Peta, jadi sejak Phase 03 disimpan di `basemapProvider` (Riverpod). Pilihan tidak disimpan ke HP dan kembali ke OpenStreetMap saat aplikasi dibuka lagi.

## Ganti peta dasar

1. Tombol Layer membuka sheet. Pilihan baru dipakai setelah **Terapkan**.
2. Titik tengah tetap. Zoom diturunkan jika melewati batas penyedia baru.
3. `TileLayer` mendapat `key` baru, sehingga tile lama dibuang dan pengambil tile lama ditutup.
4. Setiap pemuatan punya nomor. Kabar dari tile lama diabaikan.

## Keadaan pemuatan

| Keadaan | Arti | Tampilan |
|---|---|---|
| `loading` | Belum ada tile tampil | "Memuat peta" |
| `ready` | Tile tampil | Tanpa pesan |
| `partial` | Sebagian tile gagal | Peringatan, bisa ditekan untuk mencoba lagi |
| `failed` | Tidak ada tile tampil | Kesalahan, bisa ditekan untuk mencoba lagi |

- Peta dianggap gagal 1 detik setelah tile pertama gagal, atau setelah 15 detik tanpa hasil.
- Setiap tile dibatasi 15 detik, dari diminta sampai gambarnya siap. Waktu menyambung juga dibatasi 15 detik dengan `HttpOverrides`, supaya sambungan macet dilepas. Permintaan yang sudah tersambung tidak dibatalkan saat waktunya habis. Hasilnya hanya diabaikan.
- Pesan `partial` tetap ada sampai pengguna mencoba lagi, walau tile yang gagal sudah tidak terlihat.
- Penyebab yang ditampilkan adalah kegagalan **pertama** pada pemuatan itu.

| Penyebab | Dikenali dari | Saran di layar |
|---|---|---|
| Internet | `SocketException`, `ClientException` | Periksa internet, lalu coba lagi |
| Batas waktu | 15 detik terlewati | Server terlalu lama menjawab, coba lagi |
| Kunci ditolak | 401, 498, 499 | Kunci Esri salah atau kedaluwarsa |
| Akses ditolak | 403 | Penyedia peta menolak akses |
| Terlalu sering | 429 | Permintaan terlalu banyak, coba lagi nanti |
| Server | 500 ke atas | Server peta bermasalah, coba lagi nanti |
| Lainnya | Gambar rusak, kode lain | Coba lagi |

Esri mengirim galat kunci dengan status HTTP 200. Karena itu isi balasan diperiksa sebelum disimpan, sehingga pesan galat tidak masuk cache sebagai tile. Baris kunci hanya berlaku untuk Esri, jadi belum bisa muncul selama Esri ditunda.

## Penyedia

| | OpenStreetMap | Esri World Imagery |
|---|---|---|
| Status | Dipakai | Deferred, disembunyikan |
| Kunci akun | Tidak perlu | Wajib |
| Urutan alamat | `z/x/y` | `z/y/x` |
| Batas zoom di aplikasi | 19 | 19. Server punya 0 sampai 23, tetapi citra Pontianak tidak ada di zoom 20 |
| Kredit | © OpenStreetMap contributors | Powered by Esri dan daftar sumber |

### OpenStreetMap

Sesuai Tile Usage Policy [P-30]: alamat resmi, User-Agent `GeoMetric/1.0 (Flutter mobile GIS)`, cache mengikuti header server dengan batas 100 MB, dan kredit selalu terlihat. Tidak ada unduhan massal dan tidak ada janji peta luring. Server ini tanpa jaminan layanan.

### Esri (Deferred)

Integrasi Esri ditunda atas keputusan pemilik proyek. `BasemapType.offered` hanya berisi OpenStreetMap, jadi pilihan Satelit tidak tampil dan aplikasi **tidak mengirim permintaan ke Esri**, walau kunci dipasang. Alur Esri tetap dijaga oleh tes.

Untuk melanjutkan: pasang kunci, tambahkan `esriWorldImagery` ke `BasemapType.offered`, sesuaikan tes yang memastikan Esri disembunyikan, lalu uji tile asli di Android dan iOS.

Bagian di bawah adalah hasil penelitian untuk fase itu.

**Keputusan:** citra diambil dari layanan berkunci, bukan alamat tanpa kunci. Diperiksa 29 Desember 2026.

```text
https://ibasemaps-api.arcgis.com/arcgis/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}?token=<kunci>
```

| | `server.arcgisonline.com` | `ibasemaps-api.arcgis.com` |
|---|---|---|
| Tanpa kunci | Gambar terkirim, HTTP 200 | HTTP 200 berisi galat 499 |
| Kunci salah | Tidak diuji | HTTP 200 berisi galat 498 |
| Izin untuk aplikasi ini | Tidak ditemukan pernyataan resmi | Lewat akun dan perjanjian ArcGIS Location Platform [P-63] |
| Dipakai | Tidak | Ya |

Gambar yang terkirim hanya membuktikan akses teknis, bukan izin. Esri menulis bahwa layanannya memerlukan akun [P-60], dan konten Esri di pustaka terbuka harus dilisensikan dengan kunci [P-61].

Yang mengikat dari perjanjian [P-63]:

- Kredit Esri dan pemilik data wajib tampil (3.1.d.4).
- Tile tidak boleh diunduh massal. Cache hanya boleh mengikuti header server (3.1.d.6.A). Aplikasi memakai cache bawaan yang mengikuti header itu, jadi **tidak ada peta satelit luring**.
- Hasil statis seperti PDF dan JPEG diperbolehkan (3.1.d.6.B).
- Aplikasi yang dibagikan harus punya ketentuan untuk penggunanya (3.1.c.5). Ini belum dibuat.
- Uji beban atau pengukuran kinerja layanan perlu izin tertulis (3.1.c.6.F).

**Biaya:** halaman harga [P-64] menulis 2 juta tile gratis, lalu 0,15 dolar per 1.000 tile. Periode hitungannya dan perilaku setelah batas tidak tertulis jelas. Jangan menganggapnya gratis tanpa batas. Periksa penagihan di akun.

**Belum pasti:** alamat `ibasemaps-api` tercantum di halaman harga, tetapi dokumentasi pengembang lebih menganjurkan Basemap Styles [P-65]. Layanan gaya itu tidak dipakai karena memerlukan peta vektor, sedangkan aplikasi memakai tile gambar.

#### Memasang kunci, saat integrasi dilanjutkan

1. Buat akun ArcGIS Location Platform sendiri dan baca perjanjiannya.
2. Buat **API key credentials** sesuai panduan [P-66]. Beri hanya hak **Basemap styles service**, tanpa akses item. Masa berlaku paling lama satu tahun. Kunci hanya diperlihatkan sekali.
3. Buat berkas `config/local.json`. Berkas ini sudah diabaikan Git.

   ```json
   { "ESRI_API_KEY": "<YOUR_API_KEY>" }
   ```

4. Jalankan aplikasi.

   ```bash
   fvm flutter run --dart-define-from-file=config/local.json
   ```

   Cara lain: `--dart-define=ESRI_API_KEY=<YOUR_API_KEY>`. Kunci akan tersimpan di riwayat terminal.

5. Uji tile, kredit, dan zoom di perangkat sebelum menyatakan Esri selesai.

#### Keamanan kunci

- Kunci dikirim lewat `?token=` karena server ini tidak membaca kunci dari header saat dicoba dengan kunci palsu.
- `NetworkTiles` mengganti galat asli dengan `TileFailure` yang tidak memuat URL. Log Android sudah diperiksa saat kunci ditolak: kunci tidak muncul.
- `--dart-define` **bukan** penyimpanan rahasia. Kunci ikut di dalam aplikasi dan bisa diambil dengan membongkarnya. Batasi hak, pasang masa berlaku, dan pantau pemakaian. Pembatasan referrer hanya untuk alamat web.

## Kredit

Kredit selalu tampil di kiri bawah peta dan berganti bersama peta. Menekannya membuka penjelasan lisensi dan alamat yang bisa disalin. Alamat belum membuka browser karena aplikasi belum memakai `url_launcher`. Ketentuan yang terbaca mewajibkan kredit terlihat, dan tidak ditemukan kewajiban tautan aktif untuk aplikasi HP.

Kredit Esri memakai teks dari metadata World Imagery. Esri juga menyediakan daftar sumber per wilayah dan zoom, tetapi aplikasi belum memakainya.

## Perbedaan dengan Figma

| Figma 01.01 | Kode | Alasan |
|---|---|---|
| Tidak ada tombol Layer | Tombol bulat 40 di kanan atas peta | Ganti peta diminta tersedia di Beranda |
| Tidak ada kredit | Kapsul kredit, bentuknya dari 02.04 | Kewajiban penyedia |
| Penanda "Lokasi saya ± 3 m" selalu ada | Muncul setelah posisi didapat, dengan akurasi sebenarnya | Nilai palsu menyesatkan |
| Peta contoh Bundaran HI | Pontianak | Titik awal yang disepakati sementara |
| Tinggi peta 488 | Mengikuti layar | Ukuran HP berbeda-beda |
| 02.08: baris "Citra satelit tidak muncul?" | Tidak ada | Pesan kegagalan peta sudah menjelaskan masalahnya. Bantuan ada di Beranda |
| 02.08: pilihan Satelit dan Jalan, Satelit terpilih | Hanya Jalan | Esri ditunda |
| 02.08: tulisan pilihan 12 | 14 | Mudah dibaca dan ditekan |

## Data tersimpan dan Bantuan

Ditambahkan 30 Desember 2026.

| Hal | Perilaku |
|---|---|
| Bidang dan titik foto | Tampil di peta Beranda. Menekannya membuka Detail |
| Foto yang sudah menjadi sudut bidang | Tidak digambar di Beranda, supaya nama bidang tidak tertutup. Di Peta tetap tampil |
| Letak awal peta | Diarahkan ke data tersimpan sekali saja. Peta yang sudah digeser tidak dipindahkan |
| Tombol mata di halaman Peta | Ikut menyembunyikan titik foto di Beranda |
| Bantuan | Menjelaskan urutan Foto patok, Jadikan bidang, Kirim laporan. Tombolnya membuka pilihan foto |

Alurnya diuji di emulator Android: Bantuan, tiga foto, Buat Bidang, simpan, Beranda, laporan, dan foto penuh. Di simulator iOS baru Beranda kosong dan Bantuan yang diperiksa.

Beranda membaca database sejak aplikasi dibuka. Jika pembacaannya gagal, peta tetap tampil tanpa data, dan pesan kesalahannya ada di Peta dan Riwayat.

## Pengujian

`test/core/map/` menguji data peta, penyebab gagal, dan pengambil tile. Pengambil tile diuji dengan server tiruan di komputer sendiri. `test/features/home/` menguji halaman dengan `FakeTiles`. Tidak ada tes yang menghubungi server peta publik.

| Pemeriksaan, 28 dan 29 Desember 2026 | Android 17, emulator | iOS 27.2, simulator |
|---|---|---|
| Splash ke Beranda | Berhasil | Berhasil |
| Tile OpenStreetMap | Penuh | Penuh |
| Geser dan cubit | Berhasil | Berhasil |
| Sheet peta dasar dan kredit | Berhasil | Berhasil |
| Tab yang belum tersedia | Berhasil | Berhasil |
| Kembali dari latar belakang | Posisi tetap | Posisi tetap |
| Gagal total tanpa internet | Pesan tampil | Pending Verification |
| Gagal sebagian | Pesan tampil | Pesan tampil |
| Coba lagi setelah internet kembali | Peta penuh | Pending Verification |
| Esri dengan kunci yang sengaja salah | Pesan kunci tampil, sebelum disembunyikan | Deferred |
| OSM ke Esri lalu kembali, setelah dicubit | Posisi dan zoom tetap, sebelum disembunyikan | Deferred |
| Tile Esri asli | Deferred | Deferred |
| Sheet hanya berisi OpenStreetMap | Berhasil, di Phase 03 | Berhasil, di Phase 03 |
| Gulir halaman | Pending Verification, lulus di tes otomatis | Pending Verification, lulus di tes otomatis |

Baris splash, sheet, tab, dan latar belakang diuji 28 Desember dan tidak diulang.

**Pending Verification di kedua platform:** perangkat fisik, pembaca layar, dan performa. Tanpa internet di iOS belum bisa diuji karena simulator memakai jaringan Mac. Pergantian cepat berulang baru lulus di tes otomatis.

## Batasan

- Isi peta tidak bisa dibaca pembaca layar. Hanya nama peta, tombol, status, dan kredit yang punya label.
- Citra satelit belum tersedia. Sheet peta dasar hanya berisi satu pilihan.
- Buram sheet di atas peta terlihat benar, tetapi kelancarannya belum diukur (T12).

## Referensi

[P-30], [P-32], [P-60], [P-61], [P-63], [P-64], [P-65], [P-66]. Rincian di [references.md](references.md).
