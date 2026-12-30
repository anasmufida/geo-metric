# Arsitektur GeoMetric

Dokumen ini menjelaskan cara kode GeoMetric disusun, siapa boleh memanggil siapa, dan di mana sebuah kode harus diletakkan.

**Status:** pola ini sudah dipilih, tetapi baru sebagian ada di kode. Lihat [Keadaan kode sekarang](#keadaan-kode-sekarang).

## Pola yang dipakai

GeoMetric memakai **Pragmatic Clean Architecture**, mengikuti proyek SiberHD Outlet dan disesuaikan untuk aplikasi GIS yang menyimpan data di HP.

- Kode dibagi per **fitur**.
- Tiap fitur punya paling banyak tiga lapisan: `data`, `domain`, `presentation`.
- Provider Riverpod mengatur state dan merangkai kebutuhan antar kelas.
- Use case hanya dibuat untuk pekerjaan yang punya beberapa langkah atau aturan.
- Rumus GIS berdiri sendiri di `core/geospatial`, tanpa Flutter.

Disebut *pragmatic* karena lapisan yang isinya hanya meneruskan panggilan tidak dibuat.

## Alur umum

```text
Widget
  -> Provider / Notifier (Riverpod)
  -> Use case, hanya bila perlu
  -> Kontrak repository (domain)
  -> Isi repository (data)
  -> Datasource: SQLite, berkas foto
```

Contoh paling sederhana, membuka Riwayat:

```text
HistoryPage -> parcelSummariesProvider -> ParcelRepository -> DriftParcelRepository -> ParcelDao -> SQLite
```

## Tiga lapisan

| Lapisan | Isi | Tidak boleh |
|---|---|---|
| `domain` | Entity, kontrak repository, use case | Mengimpor Flutter, plugin, SQL, atau lapisan lain |
| `data` | Model, datasource, isi repository | Menentukan aturan bisnis atau mengenal widget |
| `presentation` | Halaman, widget, provider | Menulis SQL atau menghitung luas |

Arah ketergantungan:

```mermaid
flowchart TD
  P["presentation"] --> D["domain<br/>Dart murni"]
  DA["data"] --> D
  D --> G["core/geospatial<br/>Dart murni"]
  P -.->|"hanya berkas provider,<br/>untuk merangkai"| DA
```

`domain` tidak mengenal `data` maupun `presentation`. Berkas provider adalah satu-satunya bagian `presentation` yang boleh mengimpor `data`, karena di sanalah isi repository dipasang ke kontraknya.

Bila use case butuh berkas foto atau GPS, ia memakai **kontrak** di `core/platform`, bukan plugin langsung. Kontrak itu Dart murni, sedangkan isinya yang memakai plugin berada di berkas terpisah.

## Struktur folder

Ini susunan tujuan. Folder dibuat saat isinya mulai ditulis, bukan sekarang.

```text
lib/
├── main.dart                 titik masuk dan ProviderScope
├── app/                      widget paling atas dan pekerjaan saat splash
├── core/
│   ├── constants/            app_icons.dart, lokasi berkas ikon
│   ├── map/                  peta dasar, GeoMap, titik biru, skala
│   ├── geospatial/           zona TM-3, luas, keliling, validasi, offset
│   ├── database/             buka SQLite, skema, migrasi
│   ├── platform/             kontrak dan isi: GPS, arah HP, kamera, berkas
│   ├── providers/            infrastructure_providers.dart
│   ├── router/               app_router.dart
│   ├── theme/                warna, spasi, radius
│   └── error/                failures.dart
├── features/
│   ├── splash/               presentation
│   ├── home/                 presentation
│   ├── map/                  presentation
│   ├── geotag/               data, domain, presentation
│   ├── parcel/               data, domain, presentation
│   ├── history/              presentation
│   └── report/               data, domain, presentation
└── shared/
    └── widgets/              widget yang dipakai lebih dari satu fitur
        ├── buttons/          tombol, chip, efek tekan
        ├── inputs/           kolom isian, baris centang
        ├── navigation/       header, tab, bar bawah
        ├── cards/            kartu, baris daftar
        ├── sheets/           sheet, konfirmasi, pilihan
        ├── map/              label dan bagian bawah peta
        ├── feedback/         banner, kosong, gagal, memuat
        └── icons/            penampil ikon
```

Isi satu fitur lengkap, contohnya `parcel`:

```text
features/parcel/
├── data/
│   ├── datasources/parcel_local_datasource.dart
│   ├── models/parcel_model.dart
│   └── repositories/parcel_repository_impl.dart
├── domain/
│   ├── entities/parcel.dart
│   ├── repositories/parcel_repository.dart
│   └── usecases/save_parcel.dart
└── presentation/
    ├── pages/
    ├── providers/parcel_draft_provider.dart
    └── widgets/
```

`home`, `map`, dan `history` tidak punya `data` dan `domain`, karena hanya menampilkan titik foto dan bidang milik fitur lain.

## Hubungan antar fitur

| Fitur | Boleh memakai |
|---|---|
| `geotag` | - |
| `map` | - |
| `parcel` | `geotag` |
| `history`, `report` | `geotag`, `parcel` |
| `home` | `geotag`, `parcel` |

Semua fitur boleh memakai `core` dan `shared`. Sebaliknya tidak boleh: `core` dan `shared` tidak mengenal fitur. `geotag` juga tidak boleh mengimpor `parcel`, supaya impor tidak melingkar. Tes arsitektur menolak hubungan di luar tabel ini.

Peta dipakai lebih dari satu fitur, jadi `GeoMap` ada di `core/map`. Kerangka di `app/` yang merangkai semua tab.

## Kapan memakai use case

Buat use case bila pekerjaan punya aturan bisnis, beberapa langkah, atau melibatkan lebih dari satu repository.

| Use case | Alasan |
|---|---|
| `SavePhotoPoint` | Simpan berkas dulu, lalu data. Bila data gagal, berkas dibersihkan |
| `SaveParcel` | Validasi bentuk, hitung ukuran, cari foto di dalam bidang, lalu simpan |
| `DeletePhotoPoint` | Hapus data dan berkas tanpa mengubah bidang |
| `ExportParcel` | Baca bidang dan foto, tulis berkas sementara, lalu selesaikan. Di kode berupa `LocalReportRepository` |

Membaca daftar dan mengganti nama tidak butuh use case. Notifier langsung memanggil kontrak repository.

## Contoh: menyimpan bidang

```text
1. Pengguna menekan Simpan
2. Notifier memanggil SaveParcel
3. SaveParcel memvalidasi dan menghitung lewat core/geospatial
4. SaveParcel memanggil ParcelRepository.save()
5. ParcelRepositoryImpl menyimpan bidang, sudut, dan tautan foto dalam satu transaksi SQLite
6. Notifier memperbarui state, lalu halaman menampilkan detail bidang
```

## Provider

- Provider untuk seluruh aplikasi, seperti database, GPS, dan penyimpanan berkas, ada di `core/providers/infrastructure_providers.dart`.
- Provider milik fitur ada di `features/<fitur>/presentation/providers/`.
- Widget tidak membuat repository atau datasource sendiri. Semuanya diambil lewat provider, sehingga mudah diganti tiruan saat diuji.
- Provider GPS dan sensor harus berhenti saat layarnya ditutup, supaya baterai tidak terkuras.

## Penanganan galat

1. Datasource melempar galat teknis, misalnya galat SQLite.
2. Repository mengubahnya menjadi `Failure` yang dikenal aplikasi, lalu melemparnya.
3. Notifier menangkapnya ke dalam `AsyncValue`.
4. Halaman menampilkan pesan dan tombol ulang.

`Failure` berupa `sealed class` di `core/error/failures.dart`, sehingga kompilator mengingatkan bila ada jenis yang belum ditangani.

## Penamaan

| Jenis | Contoh |
|---|---|
| Entity | `Parcel` |
| Model | `ParcelModel` |
| Kontrak repository | `ParcelRepository` |
| Isi repository | `ParcelRepositoryImpl` |
| Datasource | `ParcelLocalDatasource` |
| Provider | `parcelsProvider` |
| Halaman | `HistoryPage` |

Nama berkas memakai `snake_case` dari nama kelasnya.

## Yang ditiru dan yang disesuaikan

| Hal | SiberHD Outlet | GeoMetric | Alasan |
|---|---|---|---|
| Lapisan fitur | `data`, `domain`, `presentation` | Sama | Pembagiannya jelas |
| State dan DI | Riverpod | Sama | Satu alat untuk dua kebutuhan |
| Navigasi | GoRouter | Sama | Cocok untuk tiga tab |
| Sumber data | API lewat Dio | SQLite dan berkas di HP | Tidak ada server GeoMetric |
| Saat offline | Pindah ke halaman "tidak ada internet" | Tetap berjalan, hanya gambar peta yang kosong | Survei sering tanpa sinyal |
| Use case | Tidak dipakai | Empat, untuk pekerjaan multi langkah | Validasi dan penyimpanan GIS lebih rumit |
| Hasil dan galat | `Either` dari `fpdart` | `Failure` dan `AsyncValue` | Satu paket lebih sedikit untuk dipelajari |
| Rumus | Tidak ada | `core/geospatial` | Bisa diuji tanpa HP |
| Login dan token | Ada | Tidak ada | Satu pengguna, tanpa akun |
| `core/utils` | Ada | Tidak dibuat | Mudah menjadi tempat kode tanpa pemilik |
| Tes | Belum ada | Wajib untuk rumus dan penyimpanan | Hasil ukur harus bisa dibuktikan |

## Keadaan kode sekarang

| Bagian | Status |
|---|---|
| `app/`, `core/theme/` | Ada |
| `app/app_shell.dart` | Ada: tab Beranda, Peta, dan Riwayat |
| `core/map/` | Ada: peta dasar, `GeoMap`, skala, pengambil tile |
| `core/platform/` | Ada untuk lokasi, kamera, arah HP, pengolahan foto, berkas foto, berkas ekspor, dan berbagi |
| `core/providers/` | Ada: penyedia lokasi, posisi bersama, pilihan peta dasar |
| `features/home/` | Ada di `presentation/`: Beranda dengan peta OpenStreetMap dan posisi pengguna |
| `features/map/` | Ada di `presentation/`: halaman Peta dan panel |
| `features/splash/` | Ada, berkasnya belum dipindah ke `presentation/` |
| `flutter_map`, `latlong2`, `flutter_riverpod`, `geolocator` | Dipasang |
| GoRouter | Belum dipasang. Tab memakai `IndexedStack` |
| `core/geospatial/` | Ada: zona TM-3, transformasi, luas, keliling, validasi, letak titik, titik berat, arah bidik, letak objek |
| `core/database/` | Ada: SQLite lewat Drift, tabel bidang, sudut, titik foto, dan foto dokumentasi, versi skema 6 |
| `features/parcel/` | Ada: Gambar Manual, tempel ke foto, Dari Titik Foto, foto dokumentasi, simpan, Detail, ubah nama, hapus |
| `features/geotag/` | Ada: Foto Geotag dari posisi HP, Detail, ubah nama, hapus. Estimasi Objek ada sebagai fitur eksperimental, belum divalidasi di lapangan |
| `features/history/` | Ada: daftar titik foto dan bidang |
| `features/report/` | Ada: laporan, PDF, KMZ, kode QR lokasi, simpan, dan bagikan |

## Dokumen terkait

- [Estimasi Objek](offset-geotagging.md)
- [Kelayakan Estimasi Objek](offset-feasibility-experiment.md)
- [Laporan, PDF, KMZ, dan kode QR](report-generation-and-export.md)
- [Bidang dari titik foto](photo-polygon-digitization.md)
- [Tempel ke foto dan foto dokumentasi](photo-management-and-association.md)
- [Foto Geotag dari posisi HP](direct-geotagging.md)
- [Kamera dan lokasi](camera-and-location.md)
- [Penyimpanan foto](photo-storage.md)
- [Database lokal](local-database.md)
- [Penyimpanan bidang dan Riwayat](parcel-persistence.md)
- [Gambar Manual dan pengukuran langsung](manual-polygon-digitization.md)
- [Mesin hitung spasial](spatial-engine.md)
- [Beranda dan peta dasar](home-and-basemap.md)
- [Kerangka, halaman Peta, dan lokasi](map-and-location.md)
- [Design system](design-system/README.md)
- [Ikon](design-system/icons.md)
- [Komponen global](design-system/components.md)
- [Aturan arsitektur komponen](design-system/architecture-rules.md)
- [Penjelasan arsitektur](10-system-architecture.md)
- [Struktur proyek](12-flutter-project-structure.md)
- [Rancangan database](09-database-design.md)
- [Aturan bisnis](06-business-rules-and-flow.md)
- [Diagram arsitektur](diagrams/architecture.md)
- [Alasan keputusan, ADR-002](decisions/ADR-002-arsitektur.md)
- [Panduan belajar](learning-guide.md)
