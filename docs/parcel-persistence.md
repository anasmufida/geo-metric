# Penyimpanan bidang dan Riwayat

Dokumen ini menjelaskan apa yang terjadi dari tombol **Simpan bidang** sampai bidang muncul di Riwayat dan Peta. Tabelnya ada di [Database lokal](local-database.md).

**Phase 06, 29 Desember 2026**

| Bagian | Status |
|---|---|
| Simpan, Riwayat, Detail, Peta, ubah nama, hapus | **Completed**, diuji di emulator Android dan simulator iOS |
| Bidang dari titik foto | **Completed di Phase 08**, lihat [Bidang dari titik foto](photo-polygon-digitization.md) |
| Foto dokumentasi di Detail | **Completed di Phase 09**, lihat [Tempel ke foto dan foto dokumentasi](photo-management-and-association.md) |
| HP fisik, VoiceOver, TalkBack, keyboard layar iOS | **Pending Verification** |

## Bagian A. Alur

### Menyimpan

```mermaid
sequenceDiagram
  actor P as Pengguna
  participant S as Sheet nama
  participant R as Repository
  participant D as SQLite
  P->>S: isi nama, Simpan bidang
  S->>S: periksa nama, kunci tombol
  S->>R: save(NewParcel)
  R->>D: BEGIN, bidang, semua sudut, foto pilihan
  alt berhasil
    D-->>R: COMMIT
    R-->>S: selesai
    S-->>P: Detail, "Bidang tersimpan di HP ini."
  else gagal
    D-->>R: ROLLBACK
    R-->>S: ParcelFailure
    S-->>P: pesan, nama dan draf tetap ada
  end
```

1. `NewParcel` memeriksa dan mengukur ulang batasnya. Angka dari layar tidak dipercaya begitu saja.
2. Identitas bidang dibuat sekali untuk satu draf. Mencoba lagi setelah berhasil tidak membuat bidang kedua.
3. Draf dibuang hanya setelah database melapor berhasil.

### Membaca, mengubah nama, menghapus

| Aksi | Yang berubah | Yang tidak berubah |
|---|---|---|
| Ubah nama | `name`, `updated_at` | Sudut, luas, keliling, waktu dibuat |
| Tambah atau lepas foto | Baris `parcel_photos` | Bidang, `updated_at`, titik foto, dan berkasnya |
| Hapus | Bidang, sudut, dan tautan fotonya hilang | Bidang lain dan semua titik foto |

Riwayat, Detail, dan Peta membaca aliran data yang sama. Tidak ada tombol muat ulang.

### Alur navigasi

```mermaid
flowchart LR
  G["Gambar Manual"] --> D["Detail"]
  R["Riwayat"] --> D
  M["Peta, label bidang"] --> D
  D -->|"Peta"| M
  D -->|"Riwayat"| R
  D -->|"Hapus"| R2["Kembali ke asal"]
```

## Bagian B. Rancangan kode

```text
lib/features/parcel/
├── domain/models/          NewParcel, Parcel, ParcelMeasurement, ParcelFailure
├── domain/repositories/    kontrak ParcelRepository
├── data/mappers/           baris tabel ke model, dan sebaliknya
├── data/repositories/      DriftParcelRepository
└── presentation/           provider, sheet nama, Detail, lapisan peta

lib/features/history/presentation/pages/history_page.dart
```

```mermaid
flowchart TD
  W["Widget"] --> PR["Provider Riverpod"]
  PR --> K["ParcelRepository, kontrak"]
  K -.-> I["DriftParcelRepository"]
  I --> DAO["ParcelDao"]
  DAO --> DB["SQLite"]
  DB -->|"watch()"| PR
```

- Tidak ada use case. Menyimpan hanya memanggil satu repository, dan aturannya sudah ada di `NewParcel`.
- `map` tidak mengenal `parcel`. `AppShell` yang mengirim lapisan bidang dan jumlahnya.
- Nama tidak dibatasi panjangnya. Koreksi otomatis keyboard dimatikan, karena mengubah nama tempat.

### Pemetaan Figma

File Figma tidak diubah.

| Node | Layar | Di kode | Perbedaan dan alasan |
|---|---|---|---|
| `28:49481`, `28:49978` | 13.09, 14.05 Simpan | `ParcelNameSheet` | - |
| `28:52044`, `28:50024` | 17.04, 14.06 Detail | `ParcelDetailPage`, `ParcelDetailPanel` | Menampilkan asal setiap titik dan foto dokumentasi. Tombol laporan dan ekspor ada sejak Phase 10, lihat [Laporan](report-generation-and-export.md) |
| `28:52327` | 17.08 Ubah nama | `ParcelNameSheet` | - |
| `28:53067` | 18.10 Hapus satu bidang | `ConfirmSheet` | - |
| `28:52685` | 18.02 Riwayat, Bidang | `HistoryPage` | Tanpa peta di atas daftar, supaya daftar punya ruang dan tidak ada peta kedua |
| `28:52890` | 18.06 Kosong | `HistoryPage` | - |
| `28:52630` | 18.01 Titik foto | `HistoryPage` | Daftar titik foto, sejak Phase 07 |
| `28:53023` | 18.09 Hapus semua bidang | Tidak dibuat | Tidak diminta di tahap ini, dan tidak bisa dibatalkan |
| `28:44862` | 01.02 Peta | `MapPage` | Jumlah foto tampil sejak Phase 07 |

## Bagian C. Pengujian

### Tes otomatis

| Berkas | Yang dibuktikan |
|---|---|
| `test/core/database/app_database_test.dart` | Tabel, aturan, foreign key, berkas rusak, terkunci, penuh, dan versi asing |
| `test/features/parcel/new_parcel_test.dart` | Pengukuran dan nama sebelum disimpan |
| `test/features/parcel/parcel_repository_test.dart` | Angka persis, urutan, pembatalan, dan data tidak lengkap |
| `test/features/parcel/parcel_saving_test.dart` | Simpan, Detail, ubah nama, hapus, tekanan ganda, dan kegagalan |
| `test/features/history/history_page_test.dart` | Daftar, kosong, gagal, dan perubahan langsung |

Tes memakai SQLite sungguhan di memori atau berkas sementara. Kegagalan dibuat dengan trigger SQL dan pembatasan ukuran berkas, bukan tiruan. Semuanya berjalan di Mac.

Bidang contoh kembali dengan luas 9.600 m², keliling 400 m, dan 0,96 ha. Angkanya sama persis setelah ganti nama dan buka ulang.

### Alur di perangkat tiruan

| Langkah | Android | iOS |
|---|---|---|
| Gambar, beri nama, simpan | Lulus | Lulus |
| Riwayat dan Detail menampilkan data yang sama | Lulus | Lulus |
| Ubah nama, ukuran tetap | Lulus | Lulus |
| Tutup paksa, buka lagi, data tetap ada | Lulus | Lulus |
| Simpan, ubah nama, dan hapus tanpa internet | Lulus | Tidak dijalankan, agar jaringan Mac tidak terganggu |
| Hapus, buka lagi, tetap terhapus | Lulus | Lulus |

### Masalah yang ditemukan dan diperbaiki

| Masalah | Penyebab | Perbaikan |
|---|---|---|
| Penyimpanan penuh dilaporkan sebagai sebab umum | SQLite sudah membatalkan transaksi, lalu Drift membungkus kesalahannya | `DatabaseFailure` membuka bungkusnya. Ada tesnya |
| "Kebun" menjadi "Kevin" di iOS | Koreksi otomatis keyboard | Dimatikan di kolom nama. Ada tesnya |
| Pesan jaringan menutupi titik 3 dan 4 di Detail | Ruang bawah peta hanya untuk kredit | Ruangnya diperbesar. Diperiksa lagi di emulator |

### Kecepatan

Diukur di Mac dengan data buatan di berkas sementara, 15 kali per baris. **Bukan kecepatan HP.**

| Operasi | Median |
|---|---|
| Simpan 4 sudut | 0,9 ms |
| Simpan 1.000 sudut | 5,7 ms |
| Daftar Riwayat, 1.045 bidang | 10,8 ms |
| Semua batas untuk Peta, 1.045 bidang dan sekitar 25 ribu sudut | 307 ms |
| Ubah nama | 0,1 ms |

Peta membaca semua bidang sekaligus. Untuk ratusan bidang ini cukup. Jika jumlahnya ribuan, batasi pembacaan pada bagian peta yang terlihat.

### Batasan

- Batas bidang yang sudah tersimpan belum bisa diubah.
- Penghapusan tidak bisa dibatalkan.
- Data hanya ada di HP ini. Ekspor dan cadangan belum dibuat.
