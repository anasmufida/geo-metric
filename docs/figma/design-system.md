# Design system

Sumber: koleksi variabel **GeoMetric** dan frame Foundations (`2:155`) pada halaman Design System and Draft. Koleksi "Lari Candi" di file yang sama milik proyek lain dan diabaikan.

**Token** adalah nilai bernama. Menulis `Ink` di 200 tempat berarti mengganti warna cukup sekali, sedangkan menulis `#202020` berarti mencari 200 kali. Istilah lain dijelaskan di [README.md](README.md).

## Token dari Figma

| Kelompok | Nilai |
|---|---|
| Netral | Ink `#202020`, Muted `#676970`, Paper `#FFFFFF`, Mist `#F6F7F9` |
| Latar gradasi | Peach `#FFE6D8`, Sky `#DFF1FB`, Lilac `#F1E9FF` |
| Peta | GPS `#245DF4`, Route `#DA7646` |
| Status | Success `#187258`, Warning `#995019`, Error `#B43339` |
| Spasi | 4, 8, 12, 16, 20, 24, 32, 40 |
| Radius | 12, 20, 24, 28, 36, 100 |
| Ukuran huruf | 11, 12, 14, 16, 18, 22, 28, 32 |
| Ukuran komponen | 44, 48, 60 |
| Gerak | 40, 100, 260 ms (daftar, tekan, spring) |

Tidak ada pasangan "primary/secondary" bernama di Figma. Tombol utama memakai Ink, tautan memakai Route. Itu pembacaan dari pemakaian, bukan nama token.

Sejak 27 Desember 2026, 41 teks biru di New Flow (tautan, nomor titik di tabel laporan, dan banner Info) memakai Route `#DA7646`. Biru GPS tersisa untuk titik lokasi, pin bernomor, bingkai foto terpilih, dan lingkaran pilihan di 02.08. Kontras Route di atas putih sekitar 3,2:1, di bawah batas WCAG AA 4,5:1 untuk teks kecil.

### Tipografi (Poppins)

Sejak 27 Desember 2026, seluruh 116 layar New Flow, komponen yang dipakainya, dan logo memakai **Poppins**. Urutan sebelumnya: Inter, lalu Rethink Sans. Ukuran, bobot, dan jarak huruf tidak berubah. Halaman versi lama di Figma masih memakai Inter.

Kode aplikasi masih memakai Inter dan belum diubah. Saat implementasi, bagian berikut perlu disesuaikan:

| Berkas | Isi saat ini | Yang perlu dilakukan |
|---|---|---|
| `pubspec.yaml` | Mendaftarkan `fonts/Inter.ttf` | Tambahkan berkas Poppins (Regular, Medium, SemiBold) dan lisensinya |
| `lib/core/theme/geo_theme.dart` | `fontFamily: 'Inter'` di dua tempat | Ganti nama keluarga font |
| `lib/features/export/export.dart` | Memuat `fonts/Inter.ttf` untuk PDF | Ganti, lalu periksa tanda `²`, `±`, dan `°` di hasil PDF |

Tinggi baris bawaan Poppins 1,5 kali ukuran huruf, sehingga kartu ikut membesar dan sebagian teks terpotong. Karena itu tinggi baris ditulis tetap. Di Flutter, nilainya menjadi `height` pada `TextStyle`, yaitu tinggi baris dibagi ukuran huruf. Contoh: 18 / 14 = 1,29.

| Ukuran | 11 | 12 | 14 | 16 | 18 | 22 | 28 | 32 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Tinggi baris | 14 | 16 | 18 | 21 | 23 | 29 | 36 | 42 |

| Gaya | Ukuran | Bobot | Letter spacing |
|---|---:|---|---:|
| Display | 28 | Regular | −0,85 |
| Heading | 18 | SemiBold | 0 |
| Title | 16 | Medium | 0 |
| Body | 14 | Regular | 0 |
| Caption | 12 | Regular | 0 |
| Micro | 11 | Medium | −0,25 |

Bayangan: `0 7 22`, `#273044` pada 5%, untuk tombol, `MapLabel`, dan bingkai layar. Kartu tidak memakai bayangan ini (lihat Gaya kartu). Ikon: Solar, ukuran 16–20 (inline) dan 24 (navigasi).

### Gaya kartu

Ditetapkan 28 Desember 2026, mengikuti kartu Foto Geotag dan Buat Bidang di Beranda.

| Bagian | Nilai |
|---|---|
| Isi | Gradient lurus dari atas `#FBFBFB` ke bawah `#FFFFFF` |
| Tepi | Garis putih 2 px, hanya di sisi atas |
| Bayangan bawah | Tidak ada |
| Radius | Tetap per jenis: 28 (Beranda), 24 (kartu), 20 (InfoCard, StatusBanner), 12 (baris tabel laporan) |

Berlaku untuk `MetricsCard`, `PhotoPointTile`, `OptionTile`, `InfoCard`, `StatusBanner`, dua kartu Beranda, `Surface/Card`, `Card/Survey`, `Table/Point`, dan `Link/Row`. Tombol, chip, label peta, dan tab tidak ikut, supaya tetap bisa dibedakan dari kartu.

Di Figma, garis atas dibuat sebagai *inner shadow* putih (y 2, blur 0). Di Beranda garisnya berupa stroke asli. Tampilannya sama.

Di Flutter, cukup satu widget `SurfaceCard` di `shared/widgets/`: `ClipRRect` berisi `DecoratedBox` dengan `LinearGradient`, lalu garis putih setinggi 2 di atas. `Border(top: ...)` tidak bisa digabung langsung dengan `borderRadius` karena Flutter mensyaratkan warna tepi yang seragam untuk sudut membulat. Kartu lain memakai `SurfaceCard` ini, sehingga gayanya hanya ditulis sekali.

### Ikon duotone

Foto pada dua kartu Beranda dan dua pilihan posisi (03.01) diganti ikon Solar *bold duotone*, yaitu ikon dengan dua tingkat kepekatan dari satu warna.

| Kartu | Ikon | Warna | Berkas |
|---|---|---|---|
| Foto Geotag | `solar:camera-bold-duotone` | Route `#DA7646` | [SVG](icons/solar-camera-bold-duotone.svg) |
| Buat Bidang | `solar:ruler-angular-bold-duotone` | Route `#DA7646` | [SVG](icons/solar-ruler-angular-bold-duotone.svg) |
| Posisi Saya (GPS), layar 03.01 | `solar:gps-bold-duotone` | Route `#DA7646` | [SVG](icons/solar-gps-bold-duotone.svg) |
| Estimasi Objek, layar 03.01 | `solar:target-bold-duotone` | Route `#DA7646` | [SVG](icons/solar-target-bold-duotone.svg) |

Ikon 32 px berada di kotak 56 px, radius 20, warna `#F0F0F0`. Sumber: Solar oleh 480 Design lewat Iconify, lisensi CC BY 4.0, jadi nama pembuatnya perlu dicantumkan.

Di layar 03.01, ikon 32 px berada di kotak 52 px, radius 12, warna `#F0F0F0`, menggantikan foto contoh. Komponennya `Icon/Tile/gps` dan `Icon/Tile/target`, berisi `Solar/Duotone/gps` dan `Solar/Duotone/target`. Ikon `target` dipilih karena sama dengan tanda bidik di layar Estimasi objek (04.01).

Di Figma, ikon ini adalah komponen `Solar/Duotone/camera` dan `Solar/Duotone/measure`. Isinya bentuk vektor yang digambar ulang mengikuti SVG Solar, bukan hasil impor SVG, karena alat Figma yang dipakai tidak bisa mengimpor SVG. Warnanya terikat ke token `Color/Route`. Lengkung kecil di sekitar punuk kamera dan sudut dalam penggaris sedikit berbeda dari aslinya. Untuk Flutter, pakai berkas SVG di tabel karena itu bentuk aslinya. Versi PNG lama disimpan sebagai `camera-png` dan `measure-png`.

### Splash dan ikon aplikasi

Pembukaan aplikasi terdiri dari tiga keadaan, mengikuti pola Mokapin:

| Layar | Isi | Siapa yang menampilkan |
|---|---|---|
| 00.01 Splash / Native (`81:7609`) | Latar putih dan simbol di tengah | Android atau iOS, sebelum Flutter siap |
| 00.02 Splash / Memuat (`81:7593`) | Simbol yang sama, bar loading, dan nama aplikasi | Flutter |
| 00.03 Splash / Siap (`81:7619`) | Bar penuh, lalu memudar ke Beranda | Flutter |

Simbolnya berada di titik dan ukuran yang sama di ketiga layar, sehingga perpindahan dari splash native ke splash Flutter tidak terlihat meloncat. Karena itu splash native hanya berisi simbol: posisi teks di splash sistem berbeda-beda antar versi Android. Bar berukuran 96 × 3, jalur `#F0F0F0`, isi Ink.

**Yang dimuat di balik splash (diputuskan 28 Desember 2026):** data dan Beranda saja. Urutannya: buka database, baca daftar titik foto dan bidang, baca status izin lokasi dan kamera, lalu susun Beranda di belakang splash. Membaca status izin tidak memunculkan dialog izin.

Halaman lain, termasuk Peta, Riwayat, dan kamera, dibuat saat dibuka. Alasannya: menyusun semua halaman sekaligus membuat aplikasi lebih lama terbuka, memakai lebih banyak memori, dan bisa menyalakan kamera atau GPS sebelum dibutuhkan.

**Aturan bar:** maju sesuai langkah yang selesai, bukan pewaktu palsu. Splash tidak menunggu internet atau sinyal GPS, supaya aplikasi tetap terbuka saat offline. Jika database gagal dibuka, tampilkan pesan dan tombol coba lagi; layar ini belum digambar.

**Sudah dipasang di kode (28 Desember 2026):**

- **Splash native:** Android 12 ke atas memakai `values-v31/styles.xml`, Android 7 sampai 11 memakai `launch_background.xml`, dan iOS memakai `LaunchScreen.storyboard`.
- **Splash Flutter:** `lib/features/splash/`. Splash native ditahan sampai logo selesai dibaca, dan bar baru bergerak setelah splash Flutter tampil di layar.
- **Animasi penutup Android 12 dimatikan** di `MainActivity.kt`, karena membuat logo berkedip saat berganti.
- **Pekerjaan awal** didaftarkan di `lib/app/startup.dart`. Daftarnya masih kosong karena database belum dibuat, jadi saat ini bar hanya menunggu Beranda sementara.
- **Jika gagal**, splash menampilkan "Data gagal dimuat" dan tombol "Coba lagi". Tampilannya masih sederhana karena belum digambar di Figma.

Splash memakai `assets/logo/geometric-mark.png` (192, tersedia 1x sampai 4x). Logo SVG resmi juga disalin ke `assets/logo/`. Font Poppins ada di `assets/fonts/poppins/`, dari ketebalan 100 sampai 900 tanpa versi miring.

Ikon aplikasi memakai versi gelap (simbol putih, latar hitam) dan sudah dipasang di proyek:

| Platform | Berkas | Catatan |
|---|---|---|
| Android 8 ke atas | `mipmap-anydpi-v26/ic_launcher.xml` | Ikon adaptif: latar `#000000`, simbol vektor `drawable/ic_launcher_foreground.xml`, dan versi satu warna untuk ikon bertema |
| Android 7 | `mipmap-*/ic_launcher.png` | PNG 48 sampai 192 dengan sudut membulat |
| iOS | `AppIcon.appiconset` | PNG 20 sampai 1024, persegi penuh tanpa transparansi, karena iOS yang membulatkan sudutnya |

### Susunan Beranda

| Bagian | Posisi dan ukuran | Isi |
|---|---|---|
| Header | y 24, tinggi 48, sama dengan layar lain | Logo 44, "GeoMetric", "Pemetaan lahan" |
| Peta | 358 × 488, radius 36 | Posisi pengguna, label akurasi |
| Dua kartu aksi | 175 × 144 | Foto Geotag, Buat Bidang |

Jarak antar bagian 16. Bar "Buka peta survei" sudah tidak ditampilkan. Gambar peta contohnya kawasan Bundaran HI.

## Nilai dipakai tetapi belum menjadi token

Persentase ikatan variabel dari audit awal tidak lagi berlaku karena desain sudah dirapikan, dan belum dihitung ulang.

| Nilai | Pemakaian | Usulan nama token |
|---|---|---|
| `#FFCD58` | Garis sketsa yang sedang dibuat | `mapDraft` |
| `#61E3A2`, `#35CB86` 25% | Garis dan isi bidang tersimpan | `mapParcel`, `mapParcelFill` |
| `#111821` 85% | Latar watermark | `watermark` |
| `#000000` | Tab aktif | `navigationActive` |
| `#F0F0F0` | Latar pil navigasi dan jalur tab Riwayat | `navigationPill` |
| `#ECECF0` | Tombol nonaktif, garis | `divider` |
| `#102017` 13% | Bayangan pada peta | `mapShadow` |

Penamaan di atas adalah rekomendasi dan belum diterapkan di Figma.

## Perapian ukuran, 27 Desember 2026

| Sebelum | Sesudah | Dipakai pada |
|---|---|---|
| Huruf 13, 17, 20, 24 | 14, 18, 18, 22 | Tautan, koordinat, judul Beranda |
| Radius 16, 18, 26 | 20, 20, 28 | Watermark, peta kecil, peta |
| Radius 10, 14 | 12 | Foto dan baris tabel laporan |
| Jarak 2, 5, 6, 9, 10, 14 | 4, 4, 8, 8, 8, 16 | Kartu dan sheet |
| Padding 3, 6, 7, 10, 14, 15, 18, 22 | 4, 8, 8, 8, 16, 16, 16, 24 | Kartu, chip, sheet, tepi layar |

Pengecualian yang disengaja: pin peta (radius 8–17), garis peta (radius 2), dan jarak 2 di dalam pil navigasi. Text style Figma belum dibuat dan harus dibuat manual.

## Pemetaan ke Flutter

| Figma | Flutter |
|---|---|
| Ink, Paper, Error | `ColorScheme` |
| Tipografi | `TextTheme` |
| Tombol, input, sheet, dialog | `FilledButtonTheme`, `InputDecorationTheme`, `BottomSheetTheme`, `DialogTheme` |
| Warna peta, watermark, gradasi, Success, Warning | `ThemeExtension<GeoColors>` |
| Spasi, radius, durasi | Konstanta `GeoSpace`, `GeoRadius`, `GeoMotion` |

`ThemeExtension` dipakai karena Material tidak punya slot untuk warna seperti "garis bidang tersimpan". Spasi cukup konstanta karena nilainya tidak berubah antar tema.

Kode saat ini sudah punya `lib/core/theme/geo_theme.dart` dan `design/tokens.json` dengan nilai yang sama. Keduanya layak dipertahankan. Tema gelap ada di kode tetapi tidak ada di New Flow.
