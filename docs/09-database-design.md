# Rancangan database

Dokumen ini adalah **rancangan awal** dan bahan belajar. Tiga tabelnya sudah berjalan dengan Drift: `parcels` dan `parcel_vertices` sejak Phase 06, `photo_points` sejak Phase 07. Asal sudut (`source` dan `photo_id` di rancangan ini) berjalan sejak Phase 08 sebagai `source_type` dan `source_photo_id`. Tabel `parcel_photos` berjalan sejak Phase 09. Akurasi dan waktu foto asal disalin ke sudut sejak Phase 10. Bentuk yang benar-benar dipakai ada di [Database lokal](local-database.md). Jika berbeda, dokumen itu yang benar.

> Skema yang berjalan sekarang versi 6, termasuk catatan [Estimasi Objek](offset-geotagging.md#database-versi-6).

## Bagian A. Materi belajar

**Stage 09 Database Design.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**Database relasional** menyimpan data dalam tabel yang saling menunjuk. **ERD** (Entity Relationship Diagram) menggambar tabel dan hubungannya.

### 2. Tujuan

Menyimpan foto, bidang, dan sudut dengan aman, sehingga hubungan mereka tetap benar walaupun aplikasi ditutup di tengah pekerjaan.

### 3. Permasalahan yang diselesaikan

Satu kolom JSON mudah dibuat, tetapi database tidak dapat menjawab "bidang mana yang memakai foto ini?" tanpa membaca semuanya, dan tidak dapat mencegah hubungan yang rusak.

### 4. Cara kerja

1. **Konseptual:** benda dan hubungannya.
2. **Logis:** tabel, kunci, dan aturan hapus.
3. **Fisik:** tipe data, indeks, dan perintah SQL.

Hubungan banyak-ke-banyak antara bidang dan foto membutuhkan tabel penghubung `parcel_photos`.

### 5. Hubungan dengan GeoMetric

| Aturan bisnis | Penjaga di database |
|---|---|
| BR-12, BR-15 | `photo_id ... ON DELETE SET NULL` |
| BR-16 | Menghapus bidang hanya menghapus sudut dan tautan |
| BR-10 | `CHECK (source <> 'manual' OR accuracy_m IS NULL)` |
| BR-11 | `CHECK (length(trim(name)) > 0)` |
| BR-22 | Satu kolom `epsg` di `parcels`, bukan di sudut |

### 6. Contoh kasus sederhana

Buku telepon menulis nomor Anda sekali. Bila nomor itu disalin ke sepuluh buku, sembilan akan basi. Itulah normalisasi. GeoMetric **sengaja** menyalin koordinat ke sudut, karena bidang adalah catatan keadaan saat disimpan, bukan cermin foto.

### 7. Contoh teknis

Contoh isi setelah foto "Saluran timur" dihapus:

| seq | lat | lon | source | photo_id | accuracy_m |
|---:|---:|---:|---|---|---:|
| 0 | -7.700000 | 110.350000 | gps | foto-1 | 3 |
| 1 | -7.700000 | 110.351088 | gps | *NULL* | 4 |
| 2 | -7.700723 | 110.351088 | gps | foto-3 | 3 |
| 3 | -7.700723 | 110.350000 | gps | foto-4 | 2 |

Foto yang dipakai bidang mana saja:

```sql
SELECT DISTINCT p.name
FROM parcels p JOIN parcel_vertices v ON v.parcel_id = p.id
WHERE v.photo_id = ?;
```

Query ini mengisi teks "Digunakan di Kebun Sleman" pada 19.02.

### 8. Diagram

ERD ada di Bagian B. Diagram transaksi penyimpanan bidang:

```mermaid
flowchart LR
  B["BEGIN"] --> P["parcels"] --> V["semua sudut"] --> F["tautan foto"] --> C["COMMIT"]
  P -.->|galat| R["ROLLBACK"]
  V -.->|galat| R
  F -.->|galat| R
```

### 9. Alternatif pendekatan

Perbandingan sqflite dan Drift ada di bawah. Pilihan lain: database objek atau dokumen (cepat dimulai, relasi dijaga sendiri) dan SpatiaLite (fungsi spasial lengkap, tetapi menambah library native dan menyembunyikan algoritma yang justru harus Anda jelaskan).

### 10. Kelebihan dan kekurangan

**Kelebihan:** hubungan dijaga mesin database dan SQL mudah diperlihatkan. **Kekurangan:** nama kolom salah baru terlihat saat dijalankan, dan perubahan skema butuh migrasi.

### 11. Risiko dan keterbatasan

- Foreign key SQLite **mati secara bawaan** dan harus dinyalakan pada setiap koneksi [P-52].
- Perintah itu tidak berpengaruh di dalam transaksi [P-52], jadi letaknya di `onConfigure`.
- Berkas foto berada di luar transaksi database.
- "Minimal tiga sudut" tidak dapat dijaga `CHECK` per baris.

### 12. Kesimpulan pembelajaran

Transaksi berarti semua perubahan terjadi atau tidak satu pun [P-53]. Bila Anda dapat menjelaskan mengapa `SET NULL` dipakai di satu kolom dan `CASCADE` di kolom lain, Anda sudah memahami rancangan ini.

## Bagian B. Rincian

## sqflite atau Drift

| | sqflite | Drift |
|---|---|---|
| Bentuk | SQL langsung | Tabel Dart + kode hasil generate |
| Kelebihan | Sudah dipasang, SQL mudah ditunjukkan saat sidang | Query diperiksa saat kompilasi, stream, bantuan migrasi |
| Kekurangan | Salah nama kolom baru terlihat saat berjalan | Perlu build_runner, lapisan tambahan untuk dijelaskan |
| Uji | `sqflite_common_ffi`, sudah ada | Database di memori |
| Lisensi | BSD-2 | MIT |

**Rekomendasi awal:** sqflite, karena SQL-nya terlihat.

**Yang dipakai sejak Phase 06:** Drift, dengan tabel dan query ditulis sebagai SQL di berkas `.drift`. Alasannya di [Database lokal](local-database.md#bagian-a-teknologi).

## Model konseptual

Satu titik foto dapat menjadi sumber banyak sudut dan dokumentasi banyak bidang. Satu bidang punya minimal tiga sudut.

## ERD

```mermaid
erDiagram
  photo_points ||--o{ parcel_vertices : "sumber (opsional)"
  parcels ||--|{ parcel_vertices : "memiliki"
  parcels ||--o{ parcel_photos : "didokumentasikan"
  photo_points ||--o{ parcel_photos : "menjadi bukti"
  photo_points {
    TEXT id PK
    TEXT name
    INTEGER captured_at
    TEXT mode
    REAL device_lat
    REAL device_lon
    REAL accuracy_m
    REAL target_lat
    REAL target_lon
    TEXT file_name
    TEXT gallery_uri
  }
  parcels {
    TEXT id PK
    TEXT name
    TEXT method
    INTEGER epsg
    REAL area_m2
    REAL perimeter_m
    INTEGER calc_version
    INTEGER created_at
    INTEGER updated_at
  }
  parcel_vertices {
    TEXT parcel_id PK, FK
    INTEGER seq PK
    REAL lat
    REAL lon
    TEXT source
    TEXT photo_id FK
    REAL accuracy_m
  }
  parcel_photos {
    TEXT parcel_id PK, FK
    TEXT photo_id PK, FK
  }
```

## Model fisik (rancangan awal)

```sql
CREATE TABLE photo_points (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  captured_at INTEGER NOT NULL,
  mode TEXT NOT NULL CHECK (mode IN ('gps','offset')),
  device_lat REAL NOT NULL CHECK (device_lat BETWEEN -90 AND 90),
  device_lon REAL NOT NULL CHECK (device_lon BETWEEN -180 AND 180),
  accuracy_m REAL CHECK (accuracy_m >= 0),
  fix_time INTEGER NOT NULL,
  is_mocked INTEGER NOT NULL DEFAULT 0,
  target_lat REAL, target_lon REAL,
  camera_height_m REAL, depression_deg REAL,
  azimuth_magnetic_deg REAL, declination_deg REAL, distance_m REAL,
  file_name TEXT NOT NULL UNIQUE,
  gallery_uri TEXT,
  CHECK (mode = 'gps' OR (target_lat IS NOT NULL AND target_lon IS NOT NULL
    AND camera_height_m > 0 AND depression_deg > 0
    AND azimuth_magnetic_deg IS NOT NULL AND distance_m > 0))
);
CREATE TABLE parcels (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL CHECK (length(trim(name)) > 0),
  method TEXT NOT NULL CHECK (method IN ('photo','manual')),
  epsg INTEGER NOT NULL CHECK (epsg BETWEEN 23830 AND 23845),
  area_m2 REAL NOT NULL CHECK (area_m2 > 0),
  perimeter_m REAL NOT NULL CHECK (perimeter_m > 0),
  calc_version INTEGER NOT NULL,
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
);
CREATE TABLE parcel_vertices (
  parcel_id TEXT NOT NULL REFERENCES parcels(id) ON DELETE CASCADE,
  seq INTEGER NOT NULL CHECK (seq >= 0),
  lat REAL NOT NULL CHECK (lat BETWEEN -90 AND 90),
  lon REAL NOT NULL CHECK (lon BETWEEN -180 AND 180),
  source TEXT NOT NULL CHECK (source IN ('gps','offset','manual')),
  photo_id TEXT REFERENCES photo_points(id) ON DELETE SET NULL,
  accuracy_m REAL,
  PRIMARY KEY (parcel_id, seq),
  CHECK (source <> 'manual' OR accuracy_m IS NULL)
);
CREATE TABLE parcel_photos (
  parcel_id TEXT NOT NULL REFERENCES parcels(id) ON DELETE CASCADE,
  photo_id TEXT NOT NULL REFERENCES photo_points(id) ON DELETE CASCADE,
  PRIMARY KEY (parcel_id, photo_id)
);
CREATE INDEX ix_photo_captured ON photo_points(captured_at DESC);
CREATE INDEX ix_parcel_created ON parcels(created_at DESC);
CREATE INDEX ix_vertex_photo ON parcel_vertices(photo_id);
CREATE INDEX ix_parcel_photo ON parcel_photos(photo_id);
```

`PRAGMA foreign_keys = ON` wajib dijalankan di `onConfigure`. Tanpa itu SQLite mengabaikan `REFERENCES`.

## Kamus data yang perlu penjelasan

| Kolom | Arti |
|---|---|
| `captured_at`, `fix_time` | Milidetik UTC. Selisihnya menunjukkan umur posisi |
| `device_*`, `target_*` | Posisi HP dan posisi sasaran, tidak pernah saling menimpa |
| `file_name` | Nama relatif, bukan path penuh. Path dapat berubah |
| `gallery_uri` | Alamat salinan di galeri, boleh kosong |
| `seq` | Urutan sudut mulai 0 |
| `epsg` | Zona yang dipakai menghitung |
| `calc_version` | Versi algoritma yang menghasilkan luas dan keliling |

Minimal tiga sudut tidak dapat dijamin `CHECK` SQL. Aturan itu dijaga domain sebelum transaksi. Preferensi (basemap, visibilitas pin) disimpan di `shared_preferences`.

## Simpan atau hitung ulang ukuran?

| Cara | Untung | Rugi |
|---|---|---|
| Selalu hitung | Tidak pernah tidak cocok | Daftar perlu membaca semua sudut |
| Hanya simpan | Cepat | Bisa basi saat rumus diperbaiki |
| **Gabungan (rekomendasi)** | Daftar cepat, dapat dihitung ulang | Perlu `calc_version` |

Koordinat adalah sumber kebenaran. Luas dan keliling adalah salinan cepat. Panjang sisi, hektare, dan pusat selalu dihitung.

## Transaksi

| Operasi | Isi |
|---|---|
| Simpan foto | Tulis berkas dulu, lalu satu INSERT. Bila INSERT gagal, hapus berkas |
| Simpan bidang | `parcels` + semua sudut + tautan foto dalam satu transaksi |
| Hapus foto | DELETE dalam transaksi, berkas dihapus setelah commit |
| Hapus semua | Satu transaksi |

Database dan sistem berkas tidak dapat berada dalam satu transaksi. Urutan di atas membuat sisa kegagalan selalu berupa **berkas tanpa data**, bukan data tanpa berkas. Yang pertama dapat dibersihkan diam-diam, yang kedua membuat bukti hilang.

## Penanganan kegagalan

| Masalah | Penanganan |
|---|---|
| Berkas hilang | Placeholder di UI, laporan menulis "Foto tidak tersedia" |
| Penyimpanan penuh | Tangkap galat tulis, hapus berkas sementara, pesan + Coba lagi |
| DB gagal menulis | Rollback, berkas foto dihapus |
| Berkas yatim | Saat aplikasi dibuka, hapus berkas di folder foto yang tidak ada di DB dan berumur > 1 hari |
| Data ganda | UUID, tombol nonaktif saat menyimpan |
| Aplikasi mati di tengah | Transaksi batal otomatis, berkas yatim dibersihkan |
| Migrasi gagal | Salin berkas DB sebelum migrasi, pulihkan bila gagal |

## Migrasi dari database lama

Database saat ini punya satu tabel `surveys` berisi JSON. Bila tidak ada data nyata, mulai dari berkas database baru. Bila ada, foto dan poligon dapat dipindahkan, sedangkan garis dan titik GPS tanpa foto tidak punya tempat di New Flow. **Perlu jawaban Anda.**

## Referensi

[P-52] foreign key SQLite, [P-53] atomic commit. Skema di Bagian B pernah dijalankan di database SQLite sementara, bukan di aplikasi.
