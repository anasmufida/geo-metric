# Kerangka aplikasi, halaman Peta, dan lokasi

Dokumen ini menjelaskan kerangka tab, halaman Peta, dan layanan lokasi yang sudah ada di kode. Desainnya dari New Flow 01.01 (`28:44829`), 01.02 (`28:44862`), dan 02.01 (`28:45073`).

**Phase 03, 29 Desember 2026**

| Bagian | Status |
|---|---|
| Kerangka tab, halaman Peta, lokasi di Beranda dan Peta, panel, skala | **Completed** |
| Uji emulator Android dan simulator iOS | **Completed**, dengan pengecualian di [Pengujian](#pengujian) |
| Akurasi GPS nyata, HP fisik, pembaca layar, performa | **Pending Verification** |

## Susunan kode

| Berkas | Tanggung jawab |
|---|---|
| `lib/app/app_shell.dart` | Tab, tombol kembali, sheet pilihan peta dasar |
| `lib/core/map/widgets/geo_map.dart` | Peta bersama: tile, batas waktu, gagal, coba lagi, ganti peta dasar |
| `lib/core/map/map_load.dart` | Tahap pemuatan dan pesannya |
| `lib/core/map/map_scale.dart` | Rumus skala |
| `lib/core/map/widgets/user_location_layer.dart` | Titik biru, lingkaran akurasi, dan tulisannya. Dipakai Beranda dan Peta |
| `lib/core/platform/location/location_source.dart` | Kontrak pengambil lokasi |
| `.../location_text.dart` | Tulisan akurasi, kegagalan, dan pengaturan |
| `.../location_fix.dart`, `location_failure.dart` | Hasil dan penyebab gagal, tanpa tipe plugin |
| `.../geolocator_location_source.dart` | Satu-satunya berkas yang memakai `geolocator` |
| `lib/core/providers/infrastructure_providers.dart`, `basemap_provider.dart` | Penyedia lokasi dan pilihan peta dasar |
| `lib/core/providers/current_location_provider.dart`, `current_location_state.dart` | Posisi bersama, umurnya, dan keadaan pencarian |
| `lib/core/providers/locate_on_map.dart` | Alur tombol lokasi yang sama untuk semua halaman berpeta |
| `lib/features/map/presentation/pages/map_page.dart` | Susunan halaman Peta |
| `.../widgets/` | Skala, panel survei, panel posisi |
| `lib/shared/widgets/sheets/settings_sheet.dart` | Menawarkan pengaturan HP |
| `lib/shared/widgets/map/` | Label dan bagian bawah peta, tanpa `flutter_map` |

## Kerangka tab

`AppShell` memakai `IndexedStack`: semua tab tetap hidup, tetapi hanya satu yang digambar. Karena itu posisi peta dan zoom tidak hilang saat berpindah tab.

- **Peta dibuat saat pertama kali dibuka.** Pengguna yang hanya melihat Beranda tidak mengunduh tile kedua.
- **Tab tersembunyi dibungkus `TickerMode`.** Animasinya berhenti, dan `GeoMap` menunda pergantian peta dasar sampai tabnya tampil. Permintaan tile yang sudah berjalan tetap diselesaikan.
- **Riwayat** punya halaman sejak Phase 06, lihat [Penyimpanan bidang dan Riwayat](parcel-persistence.md).
- **Tombol kembali Android:** tutup panel Posisi saya, lalu ke Beranda, lalu keluar.

**Kenapa belum GoRouter?** GoRouter berguna saat ada alamat halaman, tautan dari luar, atau tumpukan halaman per tab. Sekarang hanya ada dua halaman tanpa keduanya. Harga `IndexedStack` adalah memori: dua peta hidup bersamaan setelah Peta dibuka.

## GeoMap dan arah dependensi

Beranda dan Peta memakai peta yang sama. Fitur tidak boleh saling mengimpor, jadi `GeoMap` ada di `core/map`, bukan di `features/map`. `core` juga tidak boleh mengenal `shared`. Pemisahannya:

```text
features/home ─┐                 ┌─> core/map      (peta, tile, kegagalan)
               ├─ menggabungkan ─┤
features/map  ─┘                 └─> shared/widgets (pesan, tombol, label)
```

Halaman mengirim tiga hal ke `GeoMap`: pengendali, `layers` (ikut bergerak bersama peta), dan `overlay` (diam di atas peta). `GeoMap` tidak tahu soal survei, foto, atau lokasi.

Setiap halaman punya `MapController` sendiri dan melepasnya di `dispose`. Pilihan peta dasar dipakai bersama lewat `basemapProvider`, tetapi posisi kedua peta tidak disamakan. Pilihan tidak disimpan ke HP.

**Cara `FlutterMap` bekerja:** kamera berisi titik tengah dan zoom. Dari situ dihitung tile mana yang terlihat, lalu `TileLayer` memintanya. Naik satu zoom berarti lebar dunia dua kali lipat, jadi satu tile diganti empat tile yang lebih rinci.

## Posisi bersama Beranda dan Peta

Kedua halaman membaca `currentLocationProvider` yang sama. Satu tekanan tombol berarti satu pengambilan GPS, dan hasilnya langsung digambar di kedua peta.

```mermaid
flowchart LR
  B["Tombol lokasi Beranda"] --> P["currentLocationProvider"]
  T["Tombol lokasi Peta"] --> P
  P --> S["LocationSource, satu pengambilan"]
  S --> P
  P --> TB["Titik biru di Beranda"]
  P --> TP["Titik biru di Peta"]
```

| Dipakai bersama | Milik masing-masing halaman |
|---|---|
| Posisi, akurasi, umur, keadaan pencarian | `MapController`, titik tengah, zoom |
| `UserLocationLayer` | Tempat menulis akurasi |
| Alur tombol di `LocateOnMap` | Panel Posisi saya (hanya Peta) |

- Peta yang digeser hanya milik halaman tempat tombol ditekan. Zoom tidak berubah.
- Jika Peta baru dibuka setelah posisi didapat, peta itu mulai di posisi pengguna. Jika Peta sudah pernah dibuka, kameranya tidak diganggu. Menekan label "GPS ±" membawanya ke titik tanpa pengambilan baru.
- Selama pencarian berjalan, tombol di kedua halaman terkunci.
- Sebelum ada posisi, tidak ada titik biru. Pusat awal Pontianak hanya titik tengah peta.
- Satu menit setelah diukur, tulisan di kedua halaman berubah menjadi "Posisi lama" berwarna peringatan. Posisi tidak diambil ulang sendiri.

**Kenapa state dipindah ke `core/providers`?** Dua fitur memerlukannya, dan fitur tidak boleh saling mengimpor. `LocateOnMap` berupa mixin karena alurnya terikat umur halaman: halaman yang ditinggalkan tidak boleh menggeser peta.

## Layanan lokasi

### Alur satu kali ambil

```mermaid
flowchart TD
  T["Tekan tombol lokasi"] --> S{"Lokasi HP menyala?"}
  S -->|Tidak| O["Tawarkan pengaturan lokasi"]
  S -->|Ya| I{"Izin ada?"}
  I -->|Belum| D["Dialog sistem"]
  D -->|Ditolak| X["Pesan, bisa meminta lagi"]
  D -->|Ditolak permanen| A["Tawarkan pengaturan aplikasi"]
  I -->|Ditolak permanen| A
  I -->|Ada| F["Minta satu posisi, paling lama 20 detik"]
  D -->|Diizinkan| F
  F --> V{"Angkanya masuk akal?"}
  V -->|Tidak| E["Pesan gagal, bisa dicoba lagi"]
  V -->|Ya| M["Titik, lingkaran, geser peta, buka panel"]
```

- Izin hanya diminta setelah tombol ditekan, dan hanya untuk saat aplikasi dipakai. Tidak ada izin latar belakang atau notifikasi. Izin kamera baru ada sejak Phase 07, saat layar kamera dibuka.
- **Izin dan layanan berbeda.** Izin adalah hak satu aplikasi. Layanan lokasi adalah sakelar untuk seluruh HP. Keduanya harus menyala, dan pengaturannya ada di halaman yang berbeda.
- **Satu kali, bukan terus-menerus.** Halaman ini hanya menjawab "saya di mana". Aliran posisi akan menghabiskan baterai dan perlu dihentikan dengan benar.
- Tekanan berulang diabaikan selama pencarian berjalan.
- Peta tidak bergerak jika pengguna sempat berpindah tab atau meninggalkan aplikasi. Hasilnya tetap bisa dibuka lewat label "GPS ±".
- Setelah kembali dari pengaturan, izin hanya **diperiksa**. Pencarian baru dimulai jika tombol ditekan lagi.

### Dari mana koordinat berasal

HP menerima sinyal satelit GNSS dan menghitung posisi dari waktu tempuhnya. Sistem juga bisa memperkirakan posisi dari Wi-Fi dan menara seluler, yang lebih cepat tetapi lebih kasar. Penerima satelit tidak butuh internet, jadi posisi tetap didapat saat offline. Gambar peta berbeda: tile diunduh, sehingga butuh internet atau cache.

### Hasil dan akurasi

| Data | Arti |
|---|---|
| Lintang, bujur | Derajat WGS84. Lintang negatif berarti selatan khatulistiwa |
| Akurasi mendatar | Perkiraan jari-jari ketidakpastian dalam meter, **bukan batas kesalahan yang dijamin**. Di Android, peluang posisi sebenarnya ada di dalamnya sekitar 68% [P-10] |
| Waktu ukur | Waktu posisi diukur, bukan waktu tombol ditekan |
| Ketinggian | Disimpan jika diukur, belum ditampilkan |

- Akurasi yang tidak diukur ditulis "Akurasi tidak diketahui". Plugin mengisi angka 0 pada keadaan itu, jadi tandanya diperiksa dulu lewat `hasAccuracy`.
- Posisi yang umurnya lebih dari 1 menit ditandai "Posisi lama", termasuk posisi yang tadinya baru.
- Jika pengguna hanya memberi lokasi perkiraan, label dan panel menulis "Lokasi perkiraan" dengan warna peringatan.
- Belum ada ambang 5 m, karena [ADR-015](decisions/ADR-015-ambang-gps.md) belum diputuskan.
- Lingkaran akurasi memakai meter (`useRadiusInMeter`), jadi ukurannya di layar berubah saat diperbesar. Pada zoom rendah, lingkaran ± 5 m tertutup titiknya.

### Kegagalan

| Penyebab | Yang tampil |
|---|---|
| Lokasi HP mati | Sheet dengan tombol pengaturan lokasi, lalu pesan di peta |
| Izin ditolak | Pesan. Menekannya meminta izin lagi |
| Izin ditolak permanen | Sheet dengan tombol pengaturan aplikasi, lalu pesan di peta |
| Waktu habis, tidak tersedia, tidak sah, galat sistem | Pesan yang berbeda. Menekannya mencoba lagi |

Pesan dipakai saat peta masih berguna dan pengguna bisa langsung mencoba lagi. Sheet dipakai saat pengguna harus keluar ke pengaturan. Pengaturan tidak pernah dibuka tanpa persetujuan. Kegagalan GPS tidak pernah disebut masalah internet.

### Kenapa memakai layanan bawaan Android

Saat uji emulator, `geolocator` memakai layanan Google dan memunculkan dialog "Location Accuracy". Jika ditolak, plugin melaporkan lokasi HP mati, padahal menyala. Adaptor sekarang memakai `forceLocationManager: true`:

- **Untung:** tidak ada dialog tambahan, tidak wajib memakai layanan Google, dan pesan kesalahannya benar.
- **Rugi:** posisi bisa lebih lama didapat, terutama di dalam ruangan. Perbedaannya di HP nyata belum diukur.

## Kontrak dan Riverpod

`LocationSource` adalah **kontrak**. Halaman Peta mengenal kontrak itu, bukan `geolocator`. Inilah pembalikan dependensi: bagian yang mudah berubah (plugin) mengikuti bentuk yang ditentukan aplikasi. Fitur geotag nanti memakai kontrak yang sama.

| Bagian | Peran |
|---|---|
| `ProviderScope` di `main.dart` | Tempat semua state bersama disimpan |
| `locationSourceProvider` | `Provider` biasa, karena hanya menyediakan objek |
| `basemapProvider` | `Notifier`, karena nilainya berubah lewat tindakan pengguna |
| `currentLocationProvider` | `Notifier` dengan `autoDispose`, hidup selama ada halaman berpeta. Dipakai Beranda dan Peta |

State pencarian berupa `sealed class`: `LocationIdle`, `LocationLoading`, `LocationReady`, `LocationFailed`. Kompilator mengingatkan jika satu keadaan lupa ditangani. Setiap keadaan membawa posisi terakhir, sehingga titik di peta tidak hilang saat pencarian baru gagal.

- `ref.watch` dipakai untuk menyusun ulang tampilan. `ref.read` dipakai di dalam aksi tombol.
- `ref.mounted` diperiksa setelah `await`, supaya hasil yang terlambat tidak mengubah state yang sudah dibuang.
- `isReliable` dan `describe` ada di `LocatedFix`, supaya kedua halaman memberi tulisan yang sama untuk posisi yang sama.
- Tab aktif, panel terbuka, status tile, dan `MapController` tetap memakai `setState`, karena hanya dipakai satu widget.
- Saat tes, `locationSourceProvider.overrideWithValue(...)` mengganti GPS dengan tiruan.

## Skala peta

```text
meter per piksel = keliling bumi × cos(lintang) / (256 × 2^zoom)
```

**Contoh:** di khatulistiwa pada zoom 15, hasilnya 40.075.017 / (256 × 32.768) = 4,777 m per piksel. Garis paling panjang 64 piksel mewakili 305,8 m. Angka bulat terbesar yang muat adalah 200 m, jadi garisnya 200 / 4,777 = 41,9 piksel.

Cosinus diperlukan karena peta web melebar menjauhi khatulistiwa. Piksel di sini piksel logis, jadi kerapatan layar tidak memengaruhi hasil. Skala hanya untuk membaca peta. Skala **bukan** pengukuran tanah, yang nanti memakai TM-3.

## Perbedaan dengan Figma

Semuanya keputusan implementasi sementara. File Figma tidak diubah.

| Figma | Kode | Alasan |
|---|---|---|
| Citra satelit | OpenStreetMap | Esri ditunda |
| 01.01 tidak punya tombol lokasi dan peta dasar | Dua tombol di kanan atas, bentuknya dari 01.02 | Posisi hanya diambil atas tindakan pengguna |
| 01.01 titik dengan panah arah | Titik biru yang sama dengan 01.02 | Arah HP memerlukan sensor yang belum dibuat |
| 01.01 lingkaran berukuran tetap 96 | Dihitung dari akurasi dalam meter | Ukuran tetap tidak menggambarkan akurasi |
| Foto, bidang, label bidang, jumlah titik | Tidak ada | Datanya belum ada |
| Tombol mata dan tambah | Tidak ada | Bergantung pada data bidang |
| Skala di kiri bawah, 0 sampai 30 m tetap | Kanan bawah, dihitung | Kiri bawah dipakai kredit yang wajib terlihat |
| Label "GPS ± 3 m" selalu ada | Muncul setelah posisi didapat | Tidak menampilkan angka karangan |
| "GPS aktif" | "Posisi ditemukan" | Posisi diambil satu kali, GPS tidak terus aktif |
| Baris TM-3 | Baris waktu ukur | TM-3 belum dibuat |
| 02.01 tanpa navigasi bawah | Navigasi tetap ada | Panel berada di tab yang sama |
| 27.01 halaman penuh | Sheet dan pesan | Peta tetap bisa dipakai |
| 27.05 halaman mencari lokasi | Pesan di atas peta | Peta tetap bisa dipakai |
| 27.03 peringatan di atas 5 m | Tidak ada | ADR-015 belum diputuskan |
| Bayangan label peta | Tidak ada | Sangat tipis, dan bentuk label Beranda dipertahankan |

## Pengujian

Tes otomatis memakai GPS tiruan dan tile tiruan. Tidak ada tes yang memakai GPS asli atau server peta publik.

| Folder | Yang diperiksa |
|---|---|
| `test/app/` | Tab, tombol kembali, kamera, titik, panel, kegagalan, offline, ukuran layar, posisi bersama Beranda dan Peta |
| `test/core/providers/` | Keadaan pencarian, izin, tekanan berulang, hasil terlambat, umur posisi |
| `test/core/platform/location/` | Perubahan hasil dan galat plugin |
| `test/core/map/map_scale_test.dart` | Rumus skala dan hitungan tangan |
| `test/shared/widgets/map/` | Kredit dan pesan peta |
| `test/architecture/` | Aturan baru: hubungan antar fitur dan plugin lokasi |

Lokasi pada tabel ini adalah **lokasi simulasi**.

| Pemeriksaan, 29 Desember 2026 | Android 17, emulator | iOS 27.2, simulator |
|---|---|---|
| Splash, Beranda, tab Peta | Berhasil | Berhasil |
| Izin baru diminta setelah tombol ditekan | Berhasil | Berhasil |
| Izin ditolak | Bisa diminta lagi, lalu sheet pengaturan | Langsung sheet pengaturan |
| Kembali dari pengaturan | Pesan hilang, tidak mencari sendiri | Pesan hilang, tidak mencari sendiri |
| Posisi, titik, dan panel | Berhasil, ± 5 m | Berhasil, ± 5 m |
| Tombol lokasi di Beranda | Berhasil | Berhasil |
| Posisi dari Beranda tampil di Peta | Berhasil | Berhasil |
| Posisi dari Peta tampil di Beranda, kameranya tetap | Berhasil | Berhasil |
| Tulisan berubah menjadi "Posisi lama" | Berhasil di kedua halaman | Hanya tes otomatis |
| Lingkaran akurasi sesuai skala | Berhasil di zoom dekat | Hanya tes otomatis |
| Skala berubah saat diperbesar | 200 m menjadi 10 m | Hanya tes otomatis |
| Lokasi perkiraan | "Lokasi perkiraan · ± 2000 m" | Hanya tes otomatis |
| Lokasi HP mati | Berhasil | Hanya tes otomatis |
| Posisi tanpa internet, lalu peta pulih | Berhasil | Hanya tes otomatis |
| Tab berpindah, zoom dan panel tetap | Berhasil | Panel tetap |
| Sheet peta dasar hanya berisi OpenStreetMap | Berhasil | Berhasil |
| Waktu habis | Hanya tes otomatis | Hanya tes otomatis |

Android 17 menampilkan peringatan sistem sendiri setelah lokasi HP dimatikan. Peringatan itu bukan dari GeoMetric dan harus ditutup sebelum tombol di aplikasi bisa ditekan.

Jumlah tes saat Phase 03 selesai: 370, semuanya lulus.

## Batasan

- Akurasi nyata, waktu tunggu GPS, dan pemakaian baterai belum diukur di HP fisik.
- Di simulator, tombol pengaturan membuka halaman utama aplikasi Settings, bukan halaman GeoMetric. Di iPhone fisik belum diperiksa.
- iOS tidak menyediakan jalan langsung ke sakelar lokasi. Tombolnya membuka pengaturan aplikasi.
- Memori dua peta yang hidup bersamaan belum diukur.
- Tulisan akurasi di Beranda menempel pada titik, sehingga tidak terlihat saat peta digeser jauh.
- Titik posisi tidak mengikuti pengguna yang berjalan. Tekan tombol lagi untuk memperbarui.

## Referensi

[P-10] sampai [P-18], [P-67]. Rincian di [references.md](references.md).
