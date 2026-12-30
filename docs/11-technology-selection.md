# Pemilihan teknologi

Data versi diambil dari pub.dev pada 27 Desember 2026. SDK terpasang: **Flutter 3.44.1, Dart 3.12.1**. Tidak ada paket yang dipasang atau dinaikkan.

> Phase 11 tidak menambah dependency. Arah HP dibaca lewat kode native sendiri, lihat [perbandingannya](offset-feasibility-experiment.md).

## Bagian A. Materi belajar

**Stage 11 Technology Selection.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**Pemilihan teknologi** adalah keputusan memakai alat tertentu dengan alasan yang dapat diperiksa: cocok, terawat, boleh dipakai, dan dapat diganti.

### 2. Tujuan

Mendapat kemampuan yang tidak perlu ditulis sendiri, tanpa menukarnya dengan ketergantungan yang tidak dipahami.

### 3. Permasalahan yang diselesaikan

Paket populer belum tentu dapat dipasang. Empat versi terbaru di daftar ini meminta SDK yang lebih baru daripada yang terpasang.

### 4. Cara kerja

Saring kandidat berurutan, berhenti saat gagal:

1. Menjawab kebutuhan yang ada di FR atau NFR?
2. Cocok dengan versi Flutter dan Dart?
3. Lisensinya mengizinkan?
4. Masih dirawat?
5. Dapat dibungkus kontrak supaya mudah diganti?

### 5. Hubungan dengan GeoMetric

Tiga bagian paling berisiko adalah orientasi sensor, tile peta, dan penghapusan galeri. Ketiganya harus dibungkus kontrak dan diuji lebih dulu.

### 6. Contoh kasus sederhana

Membeli sepatu: cek ukuran dulu, baru warna. Kompatibilitas SDK adalah ukuran, popularitas adalah warna.

### 7. Contoh teknis

Contoh menilai pembaca orientasi:

| Kriteria | flutter_rotation_sensor | sensors_plus | Kanal native |
|---|---|---|---|
| Memberi hasil gabungan sensor | Ya | Tidak, data mentah | Ya |
| Kematangan | 0.4, masih awal | Mapan | Kode sendiri |
| Yang harus Anda jelaskan | Sedikit | Rumus fusi | Kode Kotlin |

Usulannya yang pertama, dengan kanal native sebagai cadangan bila uji perangkat gagal.

### 8. Diagram

```mermaid
flowchart LR
  K["Kebutuhan"] --> S{"SDK cocok?"} -->|Ya| L{"Lisensi?"} -->|Ya| M{"Terawat?"} -->|Ya| B["Bungkus kontrak, uji"]
  S -->|Tidak| X["Coret"]
  L -->|Tidak| X
  M -->|Tidak| Y["Hanya bila tidak ada pilihan"]
```

### 9. Alternatif pendekatan

Untuk setiap kebutuhan selalu ada tiga pilihan: paket, kode sendiri, atau **tidak melakukannya**. Pilihan ketiga dipakai untuk pratinjau PDF: 23.02 adalah layar biasa, sehingga penampil PDF tidak dibutuhkan.

### 10. Kelebihan dan kekurangan

**Kelebihan memakai paket:** cepat dan sudah diuji orang lain. **Kekurangan:** perubahan versi, bug yang bukan milik Anda, dan pertanyaan sidang tentang kode yang tidak Anda tulis.

### 11. Risiko dan keterbatasan

Data versi berasal dari 27 Desember 2026 dan akan basi. Audit kerentanan belum dilakukan. Beberapa kemampuan, seperti menghapus foto di galeri, belum dibuktikan di perangkat.

### 12. Kesimpulan pembelajaran

Pilih teknologi setelah kebutuhannya jelas. Kalimat yang aman saat sidang: *saya memakai X karena syarat Y, dan bila X gagal saya dapat menggantinya di satu tempat.*

## Bagian B. Rincian

## Temuan kompatibilitas

Beberapa versi terbaru **tidak dapat dipakai** pada SDK terpasang:

| Paket | Versi terbaru | Syarat | Akibat |
|---|---|---|---|
| printing | 6.0.0 | Flutter ≥ 3.47, Dart ≥ 3.13 | Pakai versi lama atau tanpa printing |
| qr | 4.0.1 | Dart ^3.13 | Tidak perlu, lihat QR di bawah |
| path_provider | 2.1.7 | Flutter ≥ 3.47 | Tetap di versi yang terkunci |
| flutter_bloc | 9.1.4 | Dart ^3.14 | Bukan pilihan utama |

Rekomendasi: jangan menaikkan Flutter di tengah proyek. Tentukan satu versi, lalu kunci.

## Pilihan

| Kebutuhan | Usulan | Versi terbaru | Lisensi | Di proyek? | Alternatif | Alasan |
|---|---|---|---|---|---|---|
| Framework | Flutter + Dart | 3.44.1 terpasang | BSD-3 | Ya | Kotlin | Disepakati |
| State dan DI | flutter_riverpod | 3.5.0 | MIT | Ya, 3.4.3 | Bloc, GetIt 9.3.0 | Satu alat untuk state dan DI, mudah diganti saat uji |
| Navigasi | go_router | 18.2.1 | BSD-3 | Ya, 17.5.0 | Navigator | Tiga tab dengan riwayat masing-masing |
| Database | Drift, dipakai sejak Phase 06 | 2.36.0 | MIT | Ya | sqflite 2.4.8 (BSD-2) | Query diperiksa saat kode dibuat, daftar reaktif, SQL tetap terlihat. ADR-004 masih Proposed |
| Peta | flutter_map | 8.4.0 | BSD-3 | Ya | Google Maps | Bebas memilih tile, gambar poligon di Dart |
| GPS | geolocator | 14.2.0 | MIT | Ya | Native | Memberi akurasi, waktu, `isMocked` |
| Kamera | camera, dipakai sejak Phase 07 | 0.12.2 | BSD-3 | Ya | Native CameraX | Pratinjau di dalam aplikasi |
| Penulis JPEG | image, dipakai sejak Phase 07 | 4.15.1 | MIT | Ya | - | Flutter sendiri hanya bisa menulis PNG |
| Orientasi | flutter_rotation_sensor | 0.4.1 | MIT | Tidak | sensors_plus 7.1.1, kanal native, flutter_compass | Rotation vector, bukan sensor mentah. Perlu uji perangkat |
| Deklinasi | geomag | 0.3.0 | MIT | Tidak | `GeomagneticField` Android | Magnetik ke utara sebenarnya |
| Proyeksi | Rumus sendiri, Dart murni | - | - | - | proj4dart 3.0.1 (MIT) | Dipilih di Phase 04: hanya satu proyeksi, tanpa dependensi baru, cocok dengan PROJ. Lihat [Mesin hitung spasial](spatial-engine.md) |
| PDF | pdf, dipakai sejak Phase 10 | 3.14.0 | Apache-2.0 | Ya | - | Tabel dan halaman berlanjut |
| Pratinjau PDF | Widget sendiri | - | - | - | printing | 23.xx adalah layar bergaya, bukan penampil PDF |
| QR di PDF dan layar | qr, dipakai sejak Phase 10 | 3.0.3 | BSD-3 | Ya | `BarcodeWidget` dari pdf, qr_flutter 4.1.0 (rilis 2023) | Satu susunan kotak digambar di dua tempat |
| KMZ | archive, dipakai sejak Phase 10 | 4.8.3 | MIT | Ya | - | KMZ adalah ZIP berisi KML |
| KML | xml, dipakai sejak Phase 10 | 7.1.0 | MIT | Ya | Merangkai teks sendiri | Tanda khusus pada nama selalu aman |
| Folder | path_provider | 2.1.7 | BSD-3 | Ya | - | Folder aplikasi |
| Berbagi | share_plus, dipakai sejak Phase 10 | 13.3.1 | BSD-3 | Ya | - | Share sheet sistem |
| Simpan berkas | file_picker | 13.6.3 | MIT | Tidak | Kanal Android SAF | "Simpan ke perangkat" pada 24.02 |
| Galeri | gal | 3.0.2 | BSD-3 | Tidak | Kanal MediaStore | Cocok untuk menyimpan. Kemampuan menghapus perlu diperiksa |
| Izin | Bawaan geolocator dan camera | - | - | Ya | permission_handler 13.1.1 | Cukup untuk dua izin |
| Uji | flutter_test, sqflite_common_ffi | - | - | Ya | - | Tanpa perangkat |

Paket yang masuk transitif dan dipakai langsung (`archive`, `barcode`) harus ditulis di `pubspec.yaml`. Itu perubahan dependensi dan butuh persetujuan.

Kode saat ini juga memakai `latlong2`, `image`, `intl`, `uuid`, `shared_preferences`, dan `url_launcher`. Semuanya masih relevan.

## Penilaian singkat

| Aspek | Catatan |
|---|---|
| Pemeliharaan | Hampir semua rilis dalam 12 bulan terakhir. Pengecualian: qr_flutter (Mei 2023), barcode (Januari 2025), flutter_compass (November 2024) |
| Platform | Semua kandidat menandai dukungan Android di pub.dev |
| Performa | Titik kritis: foto resolusi penuh di PDF dan pin foto di peta. Pakai thumbnail |
| Keamanan | Semua lisensi permisif. Audit kerentanan belum dilakukan |
| Kematangan | flutter_rotation_sensor (0.4) dan geomag (0.3) masih versi awal. Bungkus di balik kontrak |

## Tile peta

Ketentuan OSM **sudah dibaca** [P-30]. Perjanjian ArcGIS Location Platform juga **sudah dibaca** [P-63]. Pemakaian Esri **Deferred**, menunggu akun dan kunci. Dari sumber lokal: flutter_map 8.4.0 menampilkan peringatan khusus saat server publik OpenStreetMap dipakai, serta mengaktifkan cache tile bawaan sampai 1 GB.

| Pertanyaan | OSM | Esri |
|---|---|---|
| Boleh untuk aplikasi yang didistribusikan? | Ya dengan syarat, tanpa jaminan layanan | Ya lewat akun ArcGIS Location Platform, dengan ketentuan untuk pengguna aplikasi [P-63] |
| Perlu akun atau API key? | Tidak disebut. User-Agent unik wajib | Ya, menurut dokumentasi Esri [P-60], [P-61] |
| Atribusi | © OpenStreetMap contributors, terlihat di peta | Esri, Vantor, Earthstar Geographics, and the GIS User Community. "Powered by Esri" [P-34] |
| Cache dan unduh massal | Ikuti header cache. Unduh massal dan luring dilarang | Layer ini bukan untuk ekspor tile luring |
| Citra di dalam PDF | Boleh dengan kredit di samping peta dan alamat openstreetmap.org/copyright [P-31] | Pending Validation |

Uraian lengkap ada di [technical-research.md](technical-research.md).

**Terpasang sejak Phase 02:** `flutter_map` 8.4.0 untuk peta dan `latlong2` 0.10.1 (Apache-2.0) untuk tipe koordinat. `latlong2` sudah dibawa `flutter_map`, tetapi ditulis sendiri karena kode mengimpornya langsung.

Akibat untuk rancangan: atur User-Agent sendiri, jangan sediakan unduhan peta, jangan menjanjikan peta luring, dan tampilkan atribusi. Kode saat ini memuat tile CARTO yang tidak ada di New Flow.

## Referensi

[P-56] pub.dev, [P-30] sampai [P-34] ketentuan peta, [P-54] penyimpanan media Android.
