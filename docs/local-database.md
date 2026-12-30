# Database lokal

Dokumen ini menjelaskan database yang benar-benar ada di kode: tabel, aturan, dan alasan di baliknya. Alur layarnya ada di [Penyimpanan bidang dan Riwayat](parcel-persistence.md). Rancangan awal empat tabel tetap ada di [Rancangan database](09-database-design.md).

**Phase 06 sampai 11, 30 Desember 2026. Versi skema: 6**

| Bagian | Status |
|---|---|
| `parcels`, `parcel_vertices` | **Completed** |
| `photo_points` | **Completed di Phase 07** |
| Asal sudut: `source_type`, `source_photo_id` | **Completed di Phase 08** |
| `parcel_photos` | **Completed di Phase 09** |
| Keterangan asal: `source_accuracy_m`, `source_captured_at` | **Completed di Phase 10** |
| Catatan estimasi dan `source_method` | **Completed di Phase 11**, lihat [Estimasi Objek](offset-geotagging.md#database-versi-6) |
| Pembaruan versi 1 sampai 5 ke 6 | **Lulus** di tes, di simulator iOS, dan pada salinan database HP |
| Pembaruan versi 1 sampai 4 ke 5 | **Lulus** di tes. Versi 4 ke 5 juga lulus di emulator Android dan simulator iOS |
| ADR-004, 008, 016 | Belum Accepted. Kode memakai pilihan sementara |

## Bagian A. Teknologi

| Paket | Versi | Tugas |
|---|---|---|
| `drift` | 2.36.0 | Menghubungkan SQL dengan Dart, transaksi, query reaktif |
| `sqlite3` | 3.9.4 | Mesin SQLite 3.55.0 untuk Android dan iOS, dan jenis kesalahannya |
| `path_provider` | 2.1.7 | Lokasi folder pribadi aplikasi |
| `drift_dev`, `build_runner` | 2.36.0, 2.17.2 | Membuat kode dari berkas `.drift`. Tidak ikut ke aplikasi |

Rancangan awal mengusulkan sqflite. Drift dipilih karena dua hal yang diminta tahap ini:

| Kebutuhan | sqflite | Drift |
|---|---|---|
| Daftar berubah sendiri saat data berubah | Dibuat sendiri | Tersedia lewat `watch()` |
| Salah nama kolom ketahuan sebelum aplikasi jalan | Tidak | Ya, saat kode dibuat |
| Catatan bentuk tabel per versi | Dibuat sendiri | `drift_schemas/` |
| SQL tetap bisa ditunjukkan | Ya | Ya, karena tabel dan query ditulis di `.drift` |

Harganya: sekitar 35 paket tambahan di `pubspec.lock`, sebagian besar hanya untuk membuat kode, dan satu perintah setelah SQL berubah. Mesin SQLite siap pakai diunduh saat build pertama.

`drift_flutter` tidak dipakai. Paket itu membawa dua paket SQLite lama yang sudah ditandai berhenti, dan fitur web serta banyak isolate yang tidak dibutuhkan.

## Bagian B. Rancangan

### ERD yang berjalan

```mermaid
erDiagram
  parcels ||--|{ parcel_vertices : "memiliki"
  photo_points |o--o{ parcel_vertices : "asal, boleh kosong"
  parcels ||--o{ parcel_photos : "didokumentasikan"
  photo_points ||--o{ parcel_photos : "menjadi bukti"
  parcel_photos {
    TEXT parcel_id PK, FK
    TEXT photo_id PK, FK
  }
  parcels {
    TEXT id PK
    TEXT name
    TEXT method
    INTEGER epsg
    REAL area_m2
    REAL perimeter_m
    TEXT calc_version
    INTEGER created_at
    INTEGER updated_at
  }
  parcel_vertices {
    TEXT parcel_id PK, FK
    INTEGER sequence PK
    REAL latitude
    REAL longitude
    TEXT source_type
    TEXT source_photo_id FK
    REAL source_accuracy_m
    INTEGER source_captured_at
  }
  photo_points {
    TEXT id PK
    INTEGER number UK
    TEXT name
    TEXT method
    REAL latitude
    REAL longitude
    REAL accuracy_m
    TEXT fix_source
    INTEGER fixed_at
    INTEGER captured_at
    TEXT file_name UK
    INTEGER width_px
    INTEGER height_px
    INTEGER created_at
    INTEGER updated_at
  }
```

Foto dan bidang terhubung lewat dua jalan yang berbeda: `parcel_vertices.source_photo_id` untuk asal sudut, dan `parcel_photos` untuk dokumentasi. Menghapus bidang tidak menghapus foto, dan menghapus foto tidak menghapus sudut. Penjelasannya ada di [Tempel ke foto dan foto dokumentasi](photo-management-and-association.md).

### Perubahan setiap versi

| Versi | Phase | Perubahan | Data lama |
|---|---|---|---|
| 1 | 06 | `parcels`, `parcel_vertices` | - |
| 2 | 07 | Tambah `photo_points` | Tidak disentuh |
| 3 | 08 | `parcel_vertices` disusun ulang dengan kolom asal | Koordinat disalin apa adanya, asalnya `manual` |
| 4 | 09 | Tambah `parcel_photos` dan indeksnya | Tidak disentuh, tanpa tautan otomatis |
| 5 | 10 | Tambah akurasi dan waktu foto asal di `parcel_vertices` | Diisi hanya bila foto asalnya ada dan koordinatnya persis sama. Selain itu NULL |

### Kamus data

| Tabel | Kolom | Jenis | Kunci | Boleh kosong | Aturan | Satuan | Arti |
|---|---|---|---|---|---|---|---|
| `parcels` | `id` | TEXT | PK | Tidak | Tidak kosong | - | 128 bit acak, 32 huruf heksadesimal |
| `parcels` | `name` | TEXT | - | Tidak | Bukan spasi saja | - | Nama dari pengguna, boleh sama |
| `parcels` | `method` | TEXT | - | Tidak | `manual` atau `photo` | - | Cara bidang dibuat |
| `parcels` | `epsg` | INTEGER | - | Tidak | 23830–23845 | - | Zona TM-3 saat mengukur |
| `parcels` | `area_m2` | REAL | - | Tidak | > 0 | m² | Luas saat disimpan |
| `parcels` | `perimeter_m` | REAL | - | Tidak | > 0 | m | Keliling saat disimpan |
| `parcels` | `calc_version` | TEXT | - | Tidak | Tidak kosong | - | Rumus dan anggapan datum |
| `parcels` | `created_at` | INTEGER | Indeks | Tidak | > 0 | ms UTC | Waktu disimpan |
| `parcels` | `updated_at` | INTEGER | - | Tidak | ≥ `created_at` | ms UTC | Waktu nama terakhir diubah |
| `parcel_vertices` | `parcel_id` | TEXT | PK, FK | Tidak | Harus ada di `parcels` | - | Pemilik sudut |
| `parcel_vertices` | `sequence` | INTEGER | PK | Tidak | ≥ 0 | - | Urutan sudut, mulai 0 |
| `parcel_vertices` | `latitude` | REAL | - | Tidak | −90 sampai 90 | derajat | Lintang WGS84 |
| `parcel_vertices` | `longitude` | REAL | - | Tidak | −180 sampai 180 | derajat | Bujur WGS84 |
| `parcel_vertices` | `source_type` | TEXT | - | Tidak | `manual` atau `photo`, tanpa nilai bawaan | - | Asal sudut |
| `parcel_vertices` | `source_photo_id` | TEXT | FK, unik bersama `parcel_id` | Ya | Harus ada di `photo_points`, dan NULL jika `manual` | - | Titik foto asal. NULL pada `photo` berarti fotonya sudah dihapus |
| `parcel_vertices` | `source_accuracy_m` | REAL | - | Ya | ≥ 0, dan NULL jika `manual` | m | Akurasi foto asal saat disalin. NULL pada `photo` berarti tidak diketahui |
| `parcel_vertices` | `source_captured_at` | INTEGER | - | Ya | > 0, dan NULL jika `manual` | ms UTC | Waktu foto asal diambil |
| `parcel_photos` | `parcel_id` | TEXT | PK, FK | Tidak | Harus ada di `parcels` | - | Bidang yang didokumentasikan |
| `parcel_photos` | `photo_id` | TEXT | PK, FK, indeks | Tidak | Harus ada di `photo_points` | - | Foto dokumentasinya |
| `photo_points` | `id` | TEXT | PK | Tidak | Tidak kosong | - | 128 bit acak, juga menjadi nama berkas |
| `photo_points` | `number` | INTEGER | Unik | Tidak | > 0 | - | Nomor di peta, tidak berubah saat titik lain dihapus |
| `photo_points` | `name` | TEXT | - | Tidak | Bukan spasi saja | - | Nama dari pengguna |
| `photo_points` | `method` | TEXT | - | Tidak | `direct` atau `offset` | - | Asal koordinat |
| `photo_points` | `latitude`, `longitude` | REAL | - | Tidak | Batas derajat | derajat | Posisi HP, atau letak objek untuk `offset` |
| `photo_points` | `accuracy_m` | REAL | - | Tidak | ≥ 0 | m | Akurasi mendatar posisi HP. Bukan akurasi objek |
| `photo_points` | `fix_source` | TEXT | - | Tidak | `stream` atau `single` | - | Cara posisi diminta |
| `photo_points` | `fixed_at` | INTEGER | - | Tidak | > 0 | ms UTC | Waktu posisi diukur |
| `photo_points` | `captured_at` | INTEGER | Indeks | Tidak | > 0 | ms UTC | Waktu tombol ditekan |
| `photo_points` | `file_name` | TEXT | Unik | Tidak | Tanpa `/` | - | Nama berkas, bukan alamat penuh |
| `photo_points` | `width_px`, `height_px` | INTEGER | - | Tidak | > 0 | piksel | Ukuran gambar |
| `photo_points` | `created_at`, `updated_at` | INTEGER | - | Tidak | Seperti `parcels` | ms UTC | Waktu disimpan dan diubah |

Versi 6 menambah 16 kolom ke `photo_points` untuk Estimasi Objek, dan `source_method` ke `parcel_vertices`. Foto `direct` wajib mengosongkan ke-16 kolom itu. Rinciannya ada di [Estimasi Objek](offset-geotagging.md#database-versi-6).

`photo` di kolom `method` milik `parcels` sudah diizinkan sejak versi 1, sehingga tabel itu tidak perlu dibangun ulang di versi 3. Sejak Phase 09, bidang `manual` boleh punya sudut dari foto. Bidang `photo` yang punya sudut `manual` tetap dianggap rusak saat dibaca.

### Hubungan dan aturan hapus

| Hubungan | Jumlah | Saat dihapus | Status |
|---|---|---|---|
| Bidang ke sudut | 1 ke minimal 3 | Sudut ikut terhapus (`CASCADE`) | Berjalan |
| Foto ke sudut | 0..1 ke banyak | Asal dikosongkan (`SET NULL`), koordinat sudut tetap | Berjalan |
| Bidang ke foto | Banyak ke banyak, lewat `parcel_photos` | Hanya tautannya yang terhapus (`CASCADE` dari kedua sisi) | Berjalan |

"Minimal 3 sudut" tidak bisa ditulis sebagai `CHECK`, karena menyangkut banyak baris. `NewParcel` menjaganya sebelum menyimpan, dan `parcelsFrom` memeriksanya lagi saat membaca.

### Yang disimpan dan yang dihitung

| Data | Cara | Alasan |
|---|---|---|
| Koordinat sudut | Disimpan tanpa pembulatan | Sumber kebenaran |
| Luas, keliling, zona | Disimpan bersama `calc_version` | Catatan hasil saat itu, dan daftar tidak perlu membaca sudut |
| Hektare, jumlah titik | Dihitung | Turunan sederhana |

`calc_version` sekarang bernilai `tm3-grid-null-1`: luas dan keliling di bidang TM-3, tanpa pergeseran datum, versi 1. Jika rumus berubah, angka lama **tidak** diganti diam-diam. Detail menampilkan keterangan bahwa ukurannya memakai rumus lama.

### Normalisasi

Skema memenuhi bentuk normal ketiga, dengan satu pengecualian yang disengaja: luas dan keliling bisa dihitung dari sudut. Keduanya tetap disimpan karena berperan sebagai catatan, bukan sekadar cache.

Kolom `source` dan `photo_id` dari rancangan awal dibuat di versi 3 dengan nama `source_type` dan `source_photo_id`. Akurasi dan nama foto tidak disalin ke sudut. Keduanya tetap di titik fotonya, dan ikut hilang jika foto dihapus.

## Bagian C. Susunan kode

```text
lib/core/database/
├── tables/parcels.drift         tabel, aturan, indeks
├── tables/photo_points.drift    tabel titik foto
├── daos/parcel_queries.drift    query baca dan ubah nama
├── daos/parcel_dao.dart         transaksi simpan dan hapus
├── daos/photo_queries.drift     query titik foto
├── daos/photo_dao.dart          penomoran, simpan, dan hapus titik foto
├── app_database.steps.dart      bentuk tabel per versi, dibuat otomatis
├── app_database.dart            versi skema, pembuatan, foreign key
├── database_connection.dart     lokasi berkas dan isolate
├── database_failure.dart        kode SQLite menjadi alasan yang dikenal
└── *.g.dart                     dibuat otomatis, jangan diubah
```

| Aturan | Dijaga oleh |
|---|---|
| Hanya `core/database` yang mengimpor `drift`, `sqlite3`, dan `path_provider` | Tes arsitektur |
| `core/database` hanya dipakai `core/providers` dan `features/*/data` | Tes arsitektur |
| Bentuk tabel di kode sama dengan `drift_schemas/` | `app_database_test.dart` |

### Setelah mengubah SQL

1. Ubah berkas `.drift`.
2. Naikkan `schemaVersion` jika bentuk tabel berubah.
3. Jalankan pembuatan kode:

```bash
fvm dart run build_runner build
```

4. Jika versinya naik, catat skema barunya lalu tulis langkah pembaruan dan tesnya:

```bash
fvm dart run drift_dev make-migrations
```

### Saat database gagal

| Keadaan | Yang terjadi |
|---|---|
| Berkas rusak | Dilaporkan. Berkas tidak dihapus |
| Berkas dari aplikasi yang lebih baru | Ditolak. Isinya tidak diubah |
| Versi lama tanpa langkah pembaruan | Ditolak. Isinya tidak diubah |
| Ruang habis di tengah transaksi | Semua dibatalkan. Bisa dicoba lagi |
| Dikunci proses lain | Dilaporkan sebagai sedang dipakai |

Pengulangan otomatis dimatikan. Tombol **Coba lagi** membuka ulang database.

### Privasi

- Berkas `geometric.sqlite` ada di folder pribadi aplikasi. Isinya **tidak dienkripsi** oleh aplikasi.
- Nama dan koordinat tidak ditulis ke log. Log aplikasi Android diperiksa selama uji alur.
- Android dan iOS bisa ikut mencadangkan berkas ini. `allowBackup` masih bawaan Android, jadi keputusannya **masih terbuka**, lihat [Keamanan](16-security-and-reliability.md#yang-belum-terjawab).

## Bagian D. Penjelasan untuk presentasi

Contoh memakai bidang buatan: persegi panjang 120 m × 80 m, luas 9.600 m², keliling 400 m.

### 1. Apa itu database?

Kumpulan data yang punya bentuk dan aturan tetap, sehingga bisa dicari dan tidak bisa diisi sembarangan.

### 2. Apa beda mesin dan pustaka?

Mesin mengerjakan data. Pustaka adalah jembatan dari Dart. Di sini mesinnya SQLite dan pustakanya Drift.

### 3. Apa itu SQLite?

Mesin database yang berjalan di dalam aplikasi dan menyimpan semuanya di satu berkas. Tidak ada server, jadi bekerja tanpa internet.

### 4. Mengapa Drift, bukan sqflite?

Keduanya memakai SQLite. Drift memeriksa SQL sebelum aplikasi jalan dan memberi tahu layar saat data berubah. SQL-nya tetap terlihat di berkas `.drift`.

### 5. Apa itu relasional?

Data dibagi ke tabel, lalu dihubungkan lewat kunci. Bidang ada di `parcels`, sudutnya di `parcel_vertices`.

| `parcels.id` | `name` | `area_m2` |
|---|---|---|
| `a` | Kebun Contoh | 9600 |

| `parcel_id` | `sequence` | `latitude` | `longitude` |
|---|---|---|---|
| `a` | 0 | −7,70 | 110,35 |
| `a` | 1 | −7,70 | 110,36 |

### 6. Apa itu primary key?

Penanda unik satu baris. Bidang memakai `id` acak, bukan nama, sehingga nama boleh sama dan boleh diganti. Sudut memakai gabungan `parcel_id` dan `sequence`.

### 7. Apa itu foreign key?

Kolom yang wajib menunjuk baris di tabel lain. SQLite mematikannya di setiap sambungan baru [P-52], jadi kode menyalakannya:

```dart
beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
```

### 8. Apa itu one-to-many?

Satu bidang punya banyak sudut. Satu sudut hanya milik satu bidang.

### 9. Apa itu many-to-many?

Satu bidang bisa punya banyak foto, dan satu foto bisa dipakai banyak bidang. Hubungan ini memakai tabel penghubung `parcel_photos`. Kunci utamanya gabungan `(parcel_id, photo_id)`, sehingga pasangan yang sama tidak bisa tersimpan dua kali.

### 10. Apa itu normalisasi?

Menyimpan satu fakta di satu tempat. Nama bidang tidak diulang di setiap sudut, sehingga mengganti nama hanya mengubah satu baris.

### 11. Apa itu indeks?

Daftar bantu agar pencarian tidak membaca seluruh tabel. `ix_parcels_created` membuat Riwayat langsung terbaca dari yang terbaru. Tes memastikan SQLite memakainya.

### 12. Apa itu constraint?

Aturan yang dijaga database, walaupun kode Dart salah:

```sql
area_m2 REAL NOT NULL CHECK (area_m2 > 0)
```

### 13. Apa itu DAO?

*Data Access Object*, satu tempat untuk semua perintah SQL. Di sini `ParcelDao`.

### 14. Apa itu repository?

Kontrak yang dibaca halaman: simpan, pantau, ubah nama, hapus. Halaman tidak tahu bahwa isinya SQLite, sehingga bisa diganti tiruan saat tes.

### 15. Apa beda entity dan model database?

`Parcel` berisi bidang yang sudah lengkap dan diperiksa. `ParcelRow` hanya satu baris tabel, dengan zona berupa angka dan waktu berupa milidetik.

### 16. Apa itu mapper?

Penerjemah antara keduanya. `parcel_mapper.dart` juga menolak data yang tidak lengkap, misalnya nomor sudut yang melompat.

### 17. Apa itu transaksi?

Beberapa perintah yang dianggap satu. Menyimpan bidang menulis satu baris `parcels`, semua sudutnya, dan tautan fotonya:

```dart
Future<void> insertParcel(
  ParcelRow parcel,
  List<ParcelVertexRow> vertices, {
  List<ParcelPhotoRow> documentation = const [],
}) => transaction(() async {
  // pemeriksaan identitas dan foto dihilangkan dari contoh
  await into(parcels).insert(parcel);
  await batch((batch) {
    batch
      ..insertAll(parcelVertices, vertices)
      ..insertAll(parcelPhotos, documentation);
  });
});
```

### 18. Apa itu ACID?

| Huruf | Arti | Di GeoMetric |
|---|---|---|
| Atomicity | Semua atau tidak sama sekali | Bidang tidak pernah tersimpan tanpa sudut |
| Consistency | Aturan selalu dipenuhi | `CHECK` dan foreign key |
| Isolation | Pekerjaan lain tidak melihat setengah hasil | Riwayat hanya melihat bidang utuh |
| Durability | Yang sudah berhasil tidak hilang | Bidang tetap ada setelah aplikasi ditutup paksa |

### 19. Apa itu rollback?

Membatalkan semua isi transaksi. Jika sudut ketiga gagal ditulis, baris bidang dan dua sudut pertama ikut hilang.

### 20. Bagaimana mencegah data setengah jadi?

Dengan transaksi, dan dengan menampilkan "tersimpan" hanya setelah transaksi selesai. Tes menggagalkan penulisan sudut dengan sengaja, lalu memeriksa kedua tabel tetap kosong.

### 21. Apa itu query reaktif?

Query yang mengirim hasil baru setiap tabelnya berubah:

```dart
_dao.parcelSummaries().watch()
```

Penyimpanan yang dibatalkan tidak mengirim apa pun.

### 22. Bagaimana Riverpod menerima perubahan?

`StreamProvider` mendengarkan query itu dan menyusun ulang halaman yang memakainya:

```mermaid
flowchart LR
  A["Ubah nama"] --> B["SQLite"]
  B --> C["watch()"]
  C --> D["StreamProvider"]
  D --> E["Riwayat, Detail, Peta"]
```

### 23. Apa itu migrasi?

Mengubah bentuk tabel tanpa menghapus data. Contoh paling sederhana adalah versi 2, yang hanya menambah satu tabel dan satu indeks di dalam transaksi. Versi 3 menyusun ulang tabel sudut, lihat [Bidang dari titik foto](photo-polygon-digitization.md#database). Versi 4 menambah tabel penghubung. Versi 5 menyalin keterangan foto ke sudutnya, lihat [Database versi 5](report-generation-and-export.md#database-versi-5).

```dart
from1To2: (migrator, schema) async {
  await migrator.createTable(schema.photoPoints);
  await migrator.create(schema.ixPhotoPointsCaptured);
}
```

| Tes | Yang dibuktikan |
|---|---|
| Versi 1 sampai 4 ke 5 dengan data buatan | Semua kolom lama, urutan sudut, titik foto, dan foreign key tetap sama |
| Pemasangan baru | Bentuknya sama dengan hasil pembaruan |
| Pembaruan sengaja digagalkan | Kembali ke versi asal, isinya utuh |
| Sudut tanpa bidang | Pembaruan dibatalkan |
| Berkas versi 6 | Ditolak, berkasnya tidak berubah satu byte pun |

### 24. Mengapa data tetap ada setelah aplikasi ditutup?

State hidup di memori dan hilang bersama aplikasi. Database ada di berkas.

### 25. Mengapa urutan sudut disimpan?

Titik yang sama dengan urutan berbeda menghasilkan bentuk berbeda, bahkan garis yang bersilangan. Tabel tidak menjamin urutan baris, jadi `sequence` ditulis dan dipakai di `ORDER BY`.

### 26. Mengapa zona dan cara ukur harus terlacak?

Angka 9.600 m² tidak bisa diperiksa tanpa tahu zona dan rumusnya. Karena itu `epsg`, `method`, dan `calc_version` disimpan di samping angkanya.

### 27. Mengapa menghapus foto tidak boleh mengubah bidang?

Bidang adalah catatan batas saat disimpan. Sudutnya menyalin koordinat, sehingga foto hanya menjadi asal dan bukti. Contoh angka sebelum dan sesudah ada di [Bidang dari titik foto](photo-polygon-digitization.md#database).

### 28. Bagaimana database ini menampung Foto Geotag?

Versi 2 menambah tabel `photo_points`. Gambarnya disimpan sebagai berkas, lihat [Penyimpanan foto](photo-storage.md). Versi 3 menghubungkan sudut dengan foto asalnya. Versi 4 menambah `parcel_photos` untuk foto dokumentasi.

## Rujukan

[P-52] foreign key, [P-53] atomic commit, [P-68] Drift. Rincian di [references.md](references.md).
