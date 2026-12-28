# Design system GeoMetric

Titik masuk untuk semua hal tentang tampilan: nilai desain, komponen, showcase, dan cara mengujinya.

| Ingin tahu | Buka |
|---|---|
| Cara memakai setiap komponen, variant, dan beda dari Figma | [Komponen global](components.md) |
| Aturan dependensi, gerakan, aksesibilitas, dan checklist review | [Aturan arsitektur komponen](architecture-rules.md) |
| Daftar ikon, cara menambah, dan lisensi Solar | [Ikon](icons.md) |

## Isi

| Bagian | Jumlah | Tempat |
|---|---:|---|
| Komponen publik | 16 | `lib/shared/widgets/` |
| Widget pendukung | 3 | `AppIcon`, `PressScale`, `StateMessage` |
| Ikon Solar lokal | 31 | `assets/icons/` |
| Halaman showcase | 8 | `showcase/pages/` |

`PressScale` dan `StateMessage` bersifat internal. `AppIcon` boleh dipakai fitur.

## Warna

Semua ada di `AppColors`, file `lib/core/theme/app_colors.dart`.

| Nama | Nilai | Pakai untuk |
|---|---|---|
| `ink` | `#202020` | Tulisan dan tombol utama |
| `navActive` | `#000000` | Tab aktif di navigasi bawah |
| `muted` | `#676970` | Tulisan pendamping |
| `paper` | `#FFFFFF` | Permukaan putih |
| `surfaceMuted` | `#F0F0F0` | Tombol kedua, input, kapsul navigasi |
| `divider` | `#ECECF0` | Garis pemisah |
| `disabled` | `#E5E6EC` | Kontrol nonaktif |
| `handle` | `#B6B8C0` | Pegangan panel di halaman Peta |
| `scrim` | `#101018` 28% | Area gelap di belakang sheet |
| `accent` | `#DA7646` | Ikon. Bukan tulisan kecil, kontrasnya hanya sekitar 3,2 |
| `success`, `warning`, `error` | `#187258`, `#995019`, `#B43339` | Status |
| `gps` | `#245DF4` | Posisi pengguna di peta |
| `parcelLine`, `parcelFill` | `#61E3A2`, `#35CB86` 25% | Bidang tersimpan |
| `draftLine`, `draftFill` | `#FFCD58`, `#FFB238` 28% | Bidang yang sedang digambar |

## Tipografi

Font Poppins. Ambil gayanya dari `Theme.of(context).textTheme`, jangan menulis `fontSize` sendiri.

| Gaya | Ukuran / tinggi baris | Ketebalan |
|---|---|---|
| `displayLarge` | 32 / 42 | 500 |
| `headlineLarge` | 28 / 36 | 600 |
| `headlineMedium` | 22 / 29 | 600 |
| `titleLarge` | 18 / 23 | 600 |
| `titleMedium` | 16 / 21 | 600 |
| `titleSmall` | 14 / 18 | 600 |
| `bodyLarge`, `labelLarge` | 14 / 18 | 500 |
| `bodyMedium` | 14 / 21 | 400 |
| `bodySmall` | 12 / 16 | 400 |
| `labelMedium` | 12 / 16 | 500 |
| `labelSmall` | 11 / 14 | 500 |

## Jarak dan ukuran

File `lib/core/theme/app_dimens.dart`.

- **`AppSpacing`:** `s4`, `s8`, `s12`, `s16`, `s20`, `s24`, `s32`, `s40`. Angkanya adalah nilainya.
- **`AppRadius`:** `thumbnail` 12, `cardSmall` 20, `card` 24, `sheet` 28, `map` 36, `mapPage` 28, `panel` 36, `pill` 100.
- **`AppSizes`, komponen:** `touchTarget` 44, `field` 48, `button` 54, `chip` 36, `navBar` 58, `navTab` 54, `thumbnail` 52.
- **`AppSizes`, ikon:** `iconSmall` 16, `iconMedium` 20, `iconButton` 22, `iconLarge` 24, `iconFeature` 32.

`touchTarget` adalah ukuran yang terlihat. Area sentuhnya tetap 48.

## Bayangan, gradasi, dan gerakan

File `lib/core/theme/app_effects.dart`.

| Class | Isi |
|---|---|
| `AppShadows` | `floating` untuk tombol mengambang, `activeTab` untuk tab aktif |
| `AppGradients` | `card`, `screen`, `sheet`, `navFade` |
| `AppMotion` | `press` 100 ms, `release` pegas, `move` 260 ms, `dissolve` 160 ms, `sheetOpen` 340 ms, `sheetClose` 240 ms, `enter`, `exit`, `sheetBlur` 3 |

`AppMotion.isReduced(context)` memeriksa pengaturan kurangi gerakan. `ReducedMotionScope` di `lib/app/` meneruskan perubahan Reduce Motion iOS selama aplikasi terbuka.

## Showcase

Aplikasi kecil untuk melihat dan mencoba semua komponen. Datanya hanya contoh.

```bash
fvm flutter run -t showcase/main.dart
```

- Halaman pertama punya pilihan huruf 1,5x dan 2x serta "Kurangi gerakan". Keduanya berlaku di semua halaman.
- Showcase memakai ID aplikasi yang sama. Menjalankannya menggantikan GeoMetric di HP itu sampai `fvm flutter run` dijalankan lagi.

**Kenapa di luar `lib/`:** `lib/main.dart` tidak mengimpor showcase, jadi kodenya tidak ikut ke build biasa dan tidak ada jalan ke sana dari navigasi. Tes arsitektur gagal jika kode di `lib/` mengimpor file di luar `lib/`. Cara ini lebih sederhana daripada tombol tersembunyi atau flavor Android dan iOS.

## Tes

```bash
fvm flutter test
```

| Kelompok | Yang diperiksa |
|---|---|
| `test/core/` | Tema dan daftar ikon |
| `test/shared/widgets/` | Ukuran, callback, keadaan, gerakan, dan semantik setiap komponen |
| `test/showcase/` | Semua halaman di 5 ukuran layar dan 3 ukuran huruf, area sentuh, label, kontras, keyboard, sheet |
| `test/core/map/`, `test/features/home/` | Peta dasar dan halaman Beranda, dengan tile tiruan |
| `test/app/`, `test/core/providers/`, `test/core/platform/` | Kerangka tab, halaman Peta, dan lokasi, dengan GPS tiruan |
| `test/architecture/` | Arah import dan isolasi showcase |
| `test/splash_gate_test.dart` | Splash ke Beranda dan perubahan Reduce Motion |

### Hasil uji perangkat, 28 Desember 2026

| Pemeriksaan | Android 17, emulator | iOS 27.2, simulator |
|---|---|---|
| Showcase | 8 halaman dibuka | Halaman awal dan Input dibuka |
| Mengetik dan pesan kesalahan | Belum | Berhasil |
| Kurangi gerakan saat aplikasi terbuka | Loading berhenti lalu berputar lagi | Hanya tes otomatis |
| Huruf 2x dari sistem | Halaman awal dan Status | Hanya tes otomatis |
| Aplikasi normal, Splash ke Beranda | Berhasil, diuji di Phase 02 | Berhasil |
| Pembaca layar | TalkBack: urutan lima item pertama di halaman awal benar | VoiceOver tidak ada di simulator. Hanya pohon aksesibilitas yang dibaca |

**Belum diuji:** perangkat fisik, VoiceOver, TalkBack di dalam input dan sheet, keyboard fisik, performa, dan perbandingan ulang seluruh komponen dengan Figma.

## Batasan yang diketahui

- Tulisan `AppTabBar` dipotong dengan titik-titik jika tidak muat, terutama pada huruf 2x. Pembaca layar tetap membaca nama lengkapnya.
- Judul `AppTopBar` turun baris tanpa batas. Batasi panjang nama yang diketik pengguna di fitur.
- Atribusi Solar ikut di dalam aplikasi, tetapi belum terlihat oleh pengguna.
- Tema gelap belum ada.

Temuan yang ditunda ada di [Aturan arsitektur komponen](architecture-rules.md#17-temuan-yang-ditunda).

## Menambah komponen baru

1. Periksa [Komponen global](components.md). Pakai atau gabungkan yang sudah ada jika cukup.
2. Pastikan dipakai lebih dari satu fitur. Jika hanya satu, simpan di `features/<fitur>/presentation/widgets/`.
3. Catat node Figma. Jika tidak ada, tandai sebagai usulan.
4. Tulis di folder yang sesuai di `lib/shared/widgets/`, dengan token dan tanpa istilah bisnis.
5. Tambahkan tes di folder yang sama susunannya di `test/shared/widgets/`.
6. Tampilkan semua variant dan keadaannya di `showcase/pages/`.
7. Perbarui [Komponen global](components.md), lalu periksa [checklist review](architecture-rules.md#checklist-review).
8. Jalankan `fvm flutter analyze` dan `fvm flutter test`.
