# Struktur proyek Flutter

Susunan tujuan, mengikuti [README.md](README.md). Yang sudah ada tercatat di bagian [Keadaan kode sekarang](README.md#keadaan-kode-sekarang).

```text
lib/
├── main.dart
├── app/                 widget paling atas, pekerjaan saat splash
├── core/
│   ├── map/             peta dasar, GeoMap, skala peta
│   ├── geospatial/      Dart murni: koordinat, zona, ukuran, validasi, offset
│   ├── database/        buka DB, skema, migrasi
│   ├── platform/        lokasi, orientasi, kamera, berkas, galeri
│   ├── providers/       provider untuk seluruh aplikasi
│   ├── router/          rute dan shell tab
│   ├── constants/       AppIcons
│   ├── theme/           AppTheme, AppColors, AppTypography, app_dimens.dart, app_effects.dart
│   └── error/           Failure
├── shared/
│   └── widgets/         buttons, inputs, navigation, cards, sheets, feedback, map, icons
└── features/
    ├── splash/          presentation
    ├── home/            presentation
    ├── map/             halaman Peta dan panel
    ├── geotag/          data, domain, presentation
    ├── parcel/          data, domain, presentation
    ├── history/         presentation
    └── report/          data (PDF, KMZ, QR), domain, presentation
showcase/                daftar komponen, tidak ikut ke aplikasi
test/
integration_test/
```

## Bagian A. Materi belajar

**Stage 12 Flutter Project Structure.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**Struktur proyek** adalah cara menata folder dan modul agar letak sebuah kode dapat ditebak dari tanggung jawabnya.

### 2. Tujuan

Membuat Anda menemukan kode dalam hitungan detik dan mencegah impor yang saling melingkar.

### 3. Permasalahan yang diselesaikan

Folder menurut jenis (`screens/`, `models/`, `services/`) terlihat rapi di awal. Setelah tiga fitur, satu perubahan kecil menyentuh lima folder yang jauh.

### 4. Cara kerja

1. Folder utama mengikuti **fitur**.
2. Di dalam fitur, lapisan dibuat hanya bila isinya ada.
3. Yang dipakai banyak fitur dan tidak tahu aturan bisnis pindah ke `shared` atau `core`.
4. Setiap modul punya API publik, sisanya dianggap milik dalam.

### 5. Hubungan dengan GeoMetric

`geotag` = FR-01, `parcel` = FR-02, `history` dan `report` = FR-03. `core/geospatial` dipakai ketiganya.

### 6. Contoh kasus sederhana

Dapur yang baik menata alat menurut pekerjaan: semua untuk membuat kopi ada di satu rak. Menata menurut bahan, yaitu semua yang logam di satu laci, terlihat rapi tetapi membuat Anda mondar-mandir.

### 7. Contoh teknis

Menebak lokasi kode:

| Pertanyaan | Lokasi |
|---|---|
| Rumus luas | `core/geospatial` |
| Tombol rana | `features/geotag/presentation` |
| SQL bidang | `features/parcel/data` |
| Warna garis bidang | `core/theme` |

### 8. Diagram

```mermaid
flowchart TD
  R["report"] --> P["parcel"]
  R --> G["geotag"]
  H["history"] --> P
  H --> G
  P --> G
  P --> M["map"]
  P --> C["core/geospatial"]
  G --> C
  M --> C
```

Tidak ada panah yang kembali ke atas. Bila muncul, itulah *circular dependency*.

### 9. Alternatif pendekatan

| Penataan | Cocok untuk |
|---|---|
| Menurut fitur (usulan) | Beberapa fitur dengan data berbeda |
| Menurut lapisan | Aplikasi satu fitur |
| Banyak package | Beberapa tim atau kode dipakai ulang di luar aplikasi |

### 10. Kelebihan dan kekurangan

**Kelebihan:** fitur dapat dibaca sendiri. **Kekurangan:** batas "milik bersama" kadang diperdebatkan. Aturan praktisnya: pindahkan ke `shared` setelah ada pemakai kedua, bukan sebelumnya.

### 11. Risiko dan keterbatasan

Struktur ini belum diuji dengan kode nyata dan boleh berubah. Dart tidak mencegah impor antar folder, sehingga aturannya bergantung pada disiplin atau pemeriksa tambahan.

### 12. Kesimpulan pembelajaran

Struktur yang baik menjawab "di mana?" tanpa perlu dicari. Anda tidak perlu menghafal pohon folder, cukup hafal aturannya.

## Bagian B. Rincian

## Perubahan dari struktur kandidat

| Folder kandidat | Keputusan usulan | Alasan |
|---|---|---|
| `core/config` | Tunda | Hanya URL tile, cukup di `features/map` |
| `core/utils` | Buang | Menjadi tempat barang tak bertuan |
| `shared/components` | Gabung ke `widgets` | Dua nama untuk satu hal |
| `history/domain` | Tidak dibuat | Riwayat hanya membaca PhotoPoint dan Parcel |

Tidak semua feature butuh tiga lapisan. `home`, `map`, dan `history` cukup presentation.

## Modul

| Modul | Tanggung jawab | Boleh memakai | API publik |
|---|---|---|---|
| core/geospatial | ALG-01 sampai ALG-08. ALG-09 menyusul | `dart:math` saja | `Tm3Zone`, `Tm3Transformer`, `SimplePolygon`, `polygonArea`, `polygonPerimeter`, `locatePoint`, `polygonCentroid` |
| core/theme | Token dan tema aplikasi | Flutter saja | `AppTheme`, `AppColors`, `AppTypography`, isi `app_dimens.dart` (`AppSpacing`, `AppRadius`, `AppSizes`), isi `app_effects.dart` (`AppShadows`, `AppGradients`, `AppMotion`) |
| core/constants | Daftar lokasi ikon | Tidak ada | `AppIcons` |
| core/map | Peta bersama | flutter_map, latlong2, core/theme | `GeoMap`, `UserLocationLayer`, `BasemapType`, `MapScale` |
| core/providers | State bersama lintas fitur | core lain, Riverpod | `currentLocationProvider`, `basemapProvider`, `LocateOnMap` |
| core/database | Tabel, query, dan kode kesalahan SQLite | Drift, sqlite3, path_provider | `AppDatabase`, `ParcelDao`, `DatabaseFailure` |
| core/platform | Pembungkus plugin | Plugin | Kontrak dan implementasinya |
| features/geotag | Titik foto dan sesi kamera | core, shared | `PhotoPoint`, `PhotoPointRepository` |
| features/parcel | Sketsa dan bidang | core, shared, `PhotoPoint` | `Parcel`, `ParcelRepository`, `ParcelDigitizePage`, `PhotoPolygonPage`, `ParcelDetailPage` |
| features/map | Halaman Peta dan panel | core, shared | `MapPage` |
| features/history | Daftar hasil survei. Hapus ada di Detail milik `parcel` | geotag, parcel | `HistoryPage` |
| features/report | PDF, KMZ, QR | geotag, parcel | `ExportParcel` |

`parcel` mengenal `geotag`, tetapi tidak sebaliknya. Menghapus tautan saat foto dihapus ditangani foreign key, sehingga `geotag` tidak perlu mengenal `parcel`.

## Mengapa algoritma di `core/geospatial`

Dipakai geotag (TM-3, offset), parcel (ukuran), dan report (tabel, pusat). Bila diletakkan di `parcel`, geotag harus mengimpor parcel, padahal parcel mengimpor geotag. Itulah circular dependency.

## Mengapa tema di `core/theme`

Tema adalah fondasi: `shared/widgets` dan semua fitur memakainya, sedangkan tema tidak memakai siapa pun. Arah impornya menjadi `features` → `shared` → `core`. `shared` lalu hanya berisi widget jadi.

`core/theme` memang mengimpor Flutter. Syarat Dart murni hanya berlaku untuk `core/geospatial` dan lapisan domain, sehingga keduanya tidak boleh mengimpor `core/theme`.

## Yang dihindari

| Masalah | Contoh di kode saat ini | Pencegahan |
|---|---|---|
| Logika di widget | `map/editor.dart` 663 baris: gestur, GPS, validasi, dan simpan | Controller terpisah |
| Satu model untuk semua | `Survey` untuk titik, garis, bidang, foto | PhotoPoint dan Parcel |
| Impor serba ada | `shared/ui.dart` mengekspor hampir semuanya | Impor per berkas |
| Konfigurasi tertanam | URL tile di widget | Satu daftar basemap |

## Evaluasi kode lama

Tabel ini menilai kode lama sebagai bahan belajar. Tidak ada berkas yang dipindahkan atau dihapus.

| Lama | Pelajaran |
|---|---|
| `core/theme/geo_theme.dart`, `design/tokens.json` | Nilainya cocok dengan token Figma |
| `core/gis/coordinates.dart` | Parameter TM-3 benar. Zona dipilih per titik, sehingga rusak di batas zona |
| `core/gis/geometry.dart` | Rumus bola tidak sesuai judul TM-3. Gagasan undo/redo pada `Draft` baik |
| `features/map/base.dart` | Pembungkus peta baik, daftar basemap berbeda dari New Flow |
| `features/geotag/capture.dart` | Posisi diminta sebelum foto, alur satu foto per sesi |
| `features/map/editor.dart`, `chooser.dart` | Terlalu banyak tanggung jawab dalam satu berkas |
| `features/converter`, `layers` | Di luar New Flow |

## Referensi

[P-50] untuk pemisahan lapisan Flutter. Susunan folder adalah usulan proyek ini.
