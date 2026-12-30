# Gambar Manual dan pengukuran langsung

Dokumen ini menjelaskan cara pengguna menggambar bidang di peta, dan bagaimana ketukan jari berubah menjadi luas dan keliling. Rumusnya ada di [Mesin hitung spasial](spatial-engine.md).

**Phase 05, 29 Desember 2026**

| Bagian | Status |
|---|---|
| Menggambar, mengubah, mengurungkan, menghapus, mengukur, meninjau | **Completed**, diuji di emulator Android dan simulator iOS |
| Menyimpan bidang | **Completed di Phase 06**, lihat [Penyimpanan bidang dan Riwayat](parcel-persistence.md). Draf yang belum disimpan tetap hilang saat ditutup |
| Dari Titik Foto | **Completed di Phase 08**, lihat [Bidang dari titik foto](photo-polygon-digitization.md) |
| Tempel ke foto dan foto dokumentasi | **Completed di Phase 09**, lihat [Tempel ke foto dan foto dokumentasi](photo-management-and-association.md) |
| HP fisik, VoiceOver, TalkBack, keyboard layar iOS | **Pending Verification** |
| ADR-005, 006, 007 | Belum Accepted. Kode memakai pilihan sementara |

## Bagian A. Kebutuhan dan alur

### Kebutuhan

Pengguna menandai sudut lahan secara berurutan, melihat ukurannya langsung, memperbaiki sudut yang salah, dan tahu alasannya jika bentuknya tidak bisa diukur. Angka yang tampil harus selalu milik bentuk yang sedang terlihat.

### Alur pengguna

```mermaid
flowchart TD
  B["Beranda atau Peta<br/>Buat Bidang"] --> M["Pilih metode"]
  M -->|Batal| B
  M -->|Gambar Manual| D["Menggambar"]
  D -->|ketuk peta atau Tambah titik| D
  D -->|seret titik| G["Geser titik, pratinjau"]
  G -->|jari diangkat| D
  D -->|tekan titik| E["Edit posisi"]
  E -->|Terapkan, Hapus, atau kembali| D
  D -->|Selesai, hanya jika sah| R["Tinjau bidang"]
  R -->|Lanjut menggambar| D
  D -->|kembali, ada titik| K{"Buang gambar?"}
  R -->|Buang gambar| K
  K -->|Ya| B
  K -->|Lanjut menggambar| D
```

Tombol kembali selalu mundur satu tahap. Draf kosong ditutup tanpa pertanyaan.

### Pemetaan Figma

File Figma tidak diubah.

| Node | Layar | Di kode | Perbedaan dan alasan |
|---|---|---|---|
| `29:57838` | 01.03 Pilih metode | `ParcelMethodSheet` | - |
| `28:48941` sampai `28:49127` | 13.01–13.05 Menggambar | `ParcelDigitizePage`, `DrawingPanel` | Tombol Tambah titik memakai tengah peta, jadi ada tanda bidik. Figma tidak menjelaskan titiknya jatuh di mana |
| `28:49251` | 13.06 Edit posisi | `EditPositionPanel` | "Sesuaikan ke titik foto terdekat" menjadi "Tempel ke foto", sejak Phase 09 |
| `28:49734` sampai `28:49917` | 14.01–14.04 Geser titik | `VertexPin`, `DrawingPanel` | Seretan tidak menempel ke foto. Melepas jari langsung menerapkan, dan bisa diurungkan |
| `28:49526` | 13.10 Batalkan | `ConfirmSheet` | "Sudut" ditulis "Titik", sama dengan tombolnya |
| `28:49481`, `28:49978` | 13.09, 14.05 Simpan | `ParcelNameSheet` | Dibuat di Phase 06 |
| `28:52044`, `28:50024` | 17.04, 14.06 Detail | `ReviewPanel` sebelum disimpan, `ParcelDetailPage` sesudahnya | Tinjauan berjudul "Tinjau bidang" dan memperingatkan bahwa draf belum tersimpan |
| `28:56010` | 09.10 Batas bersilangan | `problemText`, `StatusBanner` | Figma tidak punya keadaan salah di Gambar Manual. Pesannya tampil di panel, bukan menutup layar |
| `28:45295` | 02.08 Peta dasar | Sheet yang sudah ada | Tidak berubah |

Penanda utara di Figma tidak dibuat, karena peta tidak bisa diputar.

## Bagian B. Rancangan kode

### Susunan

```text
lib/features/parcel/
├── domain/models/
│   ├── draft_check.dart        hasil pemeriksaan dan ukuran
│   └── polygon_draft.dart      sudut, urutan, pratinjau, riwayat
└── presentation/
    ├── draft_text.dart         angka dan pesan untuk pengguna
    ├── pages/parcel_digitize_page.dart
    ├── providers/parcel_draft_provider.dart
    └── widgets/                penanda, lapisan peta, panel, sheet
```

```mermaid
flowchart LR
  S["app/AppShell"] --> P["parcel/presentation"]
  S --> H["home"]
  S --> MP["map"]
  P --> DM["parcel/domain"]
  DM --> G["core/geospatial"]
  P --> CM["core/map"]
  P --> SW["shared/widgets"]
```

- `home` dan `map` tidak mengenal `parcel`. Keduanya hanya memanggil `onParcel` dan mengirim bagian peta yang sedang dilihat. `AppShell` yang membuka sheet dan halaman.
- `parcel/domain` hanya boleh memakai Dart, `core/geospatial`, dan domain lain. Tes arsitektur menjaganya.
- Halaman dibuka di navigator utama, menutupi navigasi bawah. Pengguna tidak bisa pindah tab di tengah menggambar.
- Draf tidak mengenal database. Penyimpanan menerima `NewParcel`, bukan `PolygonDraft`.

### Siapa memegang state apa

| State | Pemilik | Alasan |
|---|---|---|
| Sudut, urutan, pratinjau, riwayat | `ParcelDraftController` | Aturan perubahan ada di satu tempat |
| Ukuran dan alasan tidak sah | `PolygonDraft.check` | Dihitung dari draf, tidak disimpan terpisah |
| Kamera | `MapController` milik halaman | Hanya urusan tampilan |
| Isi kolom, sedang meninjau atau tidak | State halaman | Hanya urusan tampilan |
| Peta dasar, posisi pengguna | Provider di `core` | Dipakai beberapa halaman |

### Model draf dan identitas titik

```dart
class DraftVertex {
  final int id;
  final GeographicCoordinate position;
}
```

`id` diberikan sekali dan tidak dipakai ulang. Nomor di peta dihitung dari urutan. Jika titik 2 dari empat titik dihapus, `id` menjadi 1, 3, 4, sedangkan nomor yang tampil menjadi 1, 2, 3. Penanda di peta memakai `ValueKey(id)`, sehingga Flutter tidak menukar penanda yang sedang diseret.

Urutan tidak pernah diurutkan otomatis. Mengurutkan sendiri bisa menghasilkan lahan yang berbeda dari maksud pengguna.

### Mengambil koordinat

| Cara | Asal koordinat |
|---|---|
| Ketuk peta | `onTap` dari flutter_map memberi lintang dan bujur |
| Tambah titik | Tengah kamera, `_map.camera.center` |
| Seret | Letak jari ditambah selisih saat mulai memegang, lalu `screenOffsetToLatLng` |
| Edit posisi | Angka yang diketik. Koma dan titik diterima |
| Tempel ke foto | Salinan koordinat titik foto yang dipilih |

Selain Tempel ke foto, tidak ada yang berasal dari GPS, jadi bidang tanpa titik foto ditulis "Tanpa akurasi GPS". Halaman ini tidak meminta izin lokasi. Titik biru tampil hanya jika posisinya sudah pernah dicari di halaman lain.

### Gestur

| Gestur | Hasil |
|---|---|
| Ketuk peta | Tambah titik, sekitar 0,25 detik setelah diketuk |
| Ketuk dua kali cepat | Perbesar peta, tanpa titik |
| Geser atau cubit | Peta bergerak, tanpa titik |
| Ketuk titik | Edit posisi |
| Seret titik | Titik bergeser, peta diam |

Jeda 0,25 detik ada karena peta harus memastikan ketukan itu bukan ketukan ganda.

**Masalah yang ditemukan tes.** Pada seretan miring, peta mengenali gerakan lebih dulu daripada penanda, sehingga peta yang bergeser. `VertexPin` sekarang memakai separuh jarak pengenalan biasa, jadi seretan pada penanda selalu dimenangkan penanda.

Seretan berhenti di tepi peta. flutter_map membuang penanda yang keluar layar, dan jika itu terjadi seretannya ikut terputus.

### Yang digambar

| Titik | Bentuk |
|---|---|
| 0 | Tanda bidik |
| 1 | Penanda |
| 2 | Satu garis |
| 3 atau lebih, sah | Garis dan isi bidang |
| 3 atau lebih, tidak sah | Garis tanpa isi. Dua sisi yang bertabrakan berwarna merah |

Urutan lapisan dari bawah: tile, titik biru, bidang, penanda, lalu tombol dan kredit. Perubahan draf hanya memperbarui lapisan. Peta dan pengendalinya tetap sama.

Tinggi peta tetap selama menggambar. Jika peta ikut memendek saat pesan muncul, titik akan melompat di bawah jari.

### Mengubah posisi, menghapus, mengurungkan

`committed` berisi titik yang sudah diterapkan. `edit` berisi pratinjau satu titik. `vertices` adalah gabungannya, dan inilah yang digambar serta diukur.

- Satu seretan sama dengan satu langkah Urungkan, walaupun terdiri dari puluhan gerakan.
- Edit posisi menunggu tombol Terapkan. Kembali berarti batal.
- Menghapus titik langsung berlaku dan bisa diurungkan. Kurang dari tiga titik, draf tetap bisa dilanjutkan.
- Tidak ada fitur ulangi (redo).

## Bagian C. Ukuran dan validasi

### Pilihan CRS sementara

1. Titik disimpan sebagai derajat WGS84.
2. Satu bidang memakai satu zona TM-3, dipilih dari tengah rentang bujurnya.
3. Setiap perubahan menghitung ulang **semua** titik di zona itu.
4. WGS84 dianggap sama dengan DGN95. Selisihnya belum diukur.
5. Luas dan keliling adalah ukuran di bidang grid.

Ini bukan persetujuan ADR, bukan SRGI2013, dan bukan pengukuran kadaster resmi.

### Hubungan dengan mesin hitung

```mermaid
flowchart LR
  V["vertices, derajat"] --> T["Tm3Transformer<br/>projectVertices"]
  T -->|gagal| F["DraftFailed"]
  T --> C["SimplePolygon.check"]
  C -->|kurang dari 3| I["DraftIncomplete"]
  C -->|tidak sah| X["DraftRejected"]
  C -->|sah| A["polygonArea<br/>polygonPerimeter"]
  A --> M["DraftMeasured"]
```

Fitur ini tidak punya rumus sendiri. Toleransi dan algoritma Phase 04 tidak diubah.

### Angka tidak bisa basi

`check` adalah milik objek draf dan dihitung sekali. Draf berubah berarti objeknya baru, jadi hasilnya juga baru. Panel, warna garis, pesan, dan tombol Selesai membaca objek yang sama. Ukuran hanya ada di `DraftMeasured`, sehingga bentuk yang salah tidak punya angka untuk ditampilkan. Layar menulis garis (—), bukan nol.

Perhitungan berjalan langsung, tanpa jeda dan tanpa isolate. Waktu di Mac: 16 µs untuk 4 titik, 281 µs untuk 100 titik, dan 1,1 ms untuk 200 titik. Waktu di HP belum diukur.

### Pesan kesalahan

Mesin hitung hanya memberi jenis kesalahan. `draft_text.dart` yang menulis kalimatnya.

| Hasil mesin | Pesan |
|---|---|
| `ZeroLengthEdge`, `DuplicateVertex` | Ada dua titik di tempat yang sama. |
| `CollinearVertices` | Semua titik segaris, jadi bidang belum punya luas. |
| `SelfIntersection` | Garis batas bersilangan. Geser salah satu titiknya. |
| `SelfTouching` | Ada titik yang menempel di garis batas lain. |
| `OverlappingEdges` | Ada dua garis batas yang berimpit. |
| `outsideIndonesia` | Ada titik di luar wilayah Indonesia yang didukung. |
| `outsideZoneReach` | Bidang terlalu lebar untuk diukur dalam satu zona. |

Bentuk tidak pernah diperbaiki otomatis. Pengguna tetap bisa menambah, menggeser, menghapus, dan mengurungkan titik.

### Pembulatan

Pembulatan hanya terjadi saat angka ditulis. Luas mulai 100 m² tanpa desimal, di bawahnya satu desimal. Keliling satu desimal. Hektare dua desimal, atau empat di bawah 0,1 ha. Jumlah angka ini **bukan** tingkat ketelitian lapangan.

### Umur draf

| Kejadian | Draf |
|---|---|
| Aplikasi ditinggalkan lalu dibuka lagi | Tetap ada, selama proses aplikasi masih hidup |
| Halaman ditutup setelah konfirmasi | Hilang |
| Aplikasi dihentikan pengguna atau sistem | Hilang tanpa peringatan |

## Bagian D. Pengujian

| Berkas | Isi |
|---|---|
| `test/features/parcel/polygon_draft_test.dart` | Perubahan draf, urungkan, ukuran, zona, validasi |
| `test/features/parcel/draft_text_test.dart` | Format angka, baca derajat, pesan |
| `test/features/parcel/parcel_digitize_page_test.dart` | Alur lengkap, gestur, ukuran layar, area aman, keyboard |
| `test/architecture/dependency_test.dart` | Aturan domain, beserta contoh pelanggarannya |

Sebelum phase ini ada 498 tes. Sekarang 564, semuanya lulus. Satu tes lama yang mengharapkan "Buat Bidang belum tersedia" dihapus, karena fiturnya sekarang ada. Alurnya diuji di berkas halaman.

**Tiga jenis bukti yang berbeda:**

| Jenis | Yang dibuktikan | Status |
|---|---|---|
| Sintetis: 120 × 80 m di grid, diubah ke derajat lalu diukur | Luas 9.600 m² dan keliling 400 m kembali utuh | Lulus |
| WGS84 ke TM-3: bidang contoh Sleman | 9.597,775 m² dan 399,984 m, sama dengan PROJ | Lulus |
| Ukur lahan sungguhan | Ketepatan posisi di lapangan | **Belum dilakukan** |

**Di perangkat tiruan:**

| Pemeriksaan | Android | iOS |
|---|---|---|
| Masuk dari Beranda | Ya | Ya |
| Masuk dari Peta | Ya | Hanya tes otomatis |
| Ketuk, geser peta, seret titik, hapus, urungkan | Ya | Ya |
| Cubit untuk memperbesar | Hanya tes otomatis | Ya |
| Bentuk bersilangan dan perbaikannya | Ya | Ya |
| Titik di tempat yang sama | Ya | Hanya tes otomatis |
| Mengetik koordinat | Ya, dengan keyboard layar | Ya, dengan keyboard Mac |
| Tinjau, kembali, buang | Ya | Ya |
| Tinggalkan aplikasi lalu buka lagi | Ya | Ya |

**Kesalahan yang ditemukan dan diperbaiki:**

1. Seretan miring pada titik menggeser peta. Jarak pengenalan penanda diperkecil.
2. Di Tinjau bidang, nomor titik tertutup tombol dan skala. Ruang tepi peta ditambah.
3. Pesan kesalahan menggeser kolom yang sedang diketik. Pesannya dipindah ke bawah kolom.
4. Titik yang diterapkan di luar layar tidak terlihat. Peta sekarang pindah ke titik itu.

### Batasan

- Ketelitian jari terbatas. Pada zoom 17,5 satu piksel sekitar 0,8 m. Perbesar peta sebelum menandai.
- Peta OpenStreetMap bisa bergeser dari keadaan sebenarnya. Bidang yang rapi di peta belum tentu tepat di lapangan.
- Titik yang diubah bisa berada di luar peta saat keyboard terbuka, karena petanya memendek.
- Tidak ada batas jumlah titik.
- Titik tidak bisa disisipkan di tengah urutan. Titik baru selalu di akhir.

### Dari draf ke database

Sejak Phase 06, **Simpan bidang** di tinjauan membuka sheet nama, lalu `NewParcel` memeriksa dan mengukur ulang batasnya:

| Dari draf | Ke tabel | Catatan |
|---|---|---|
| `position` | Lintang dan bujur sudut | Derajat WGS84, tidak dibulatkan |
| Urutan di daftar | Nomor urut sudut | Jangan memakai `id` draf |
| `DraftMeasured.zone`, luas, keliling | Hasil ukur | Disimpan bersama cara ukurnya |
| Metode | Gambar Manual | Tetap sama walaupun ada titik dari foto |
| Asal setiap titik | `source_type`, `source_photo_id` | Peta atau foto |
| Foto yang dicentang | `parcel_photos` | Boleh kosong |

Semua ditulis dalam satu transaksi. Draf dibuang hanya setelah penyimpanan berhasil.

## Bagian E. Penjelasan untuk presentasi

Contoh angka memakai bidang Sleman:

| Titik | Lintang | Bujur | Easting (m) | Northing (m) |
|---|---|---|---|---|
| 1 | −7,700000 | 110,350000 | 293767,979 | 648518,736 |
| 2 | −7,700000 | 110,351088 | 293888,011 | 648518,497 |
| 3 | −7,700723 | 110,351088 | 293887,852 | 648438,537 |
| 4 | −7,700723 | 110,350000 | 293767,820 | 648438,776 |

### 1. Bagaimana ketukan menjadi lintang dan bujur?

Peta tahu koordinat tengahnya, zoom, dan ukurannya. Selisih jari dari tengah peta dalam piksel diubah menjadi derajat dengan kebalikan proyeksi Web Mercator. flutter_map melakukannya dan memberi `LatLng`. Kode hanya mengubah tipenya:

```dart
void _addAt(LatLng point) {
  final position = _coordinate(point.latitude, point.longitude);
  if (position != null) _drafts.add(position);
}
```

### 2. Apa arti state immutable?

Draf lama tidak pernah diubah. Setiap aksi membuat draf baru. Untungnya tiga: Riverpod tahu ada perubahan, Urungkan cukup kembali ke daftar lama, dan ukuran selalu cocok dengan bentuknya.

### 3. Mengapa urutan titik penting?

Garis batas menghubungkan titik sesuai urutan. Urutan 1-2-3-4 menghasilkan persegi panjang 9.597,78 m². Titik yang sama dengan urutan 1-3-2-4 menghasilkan bentuk silang yang tidak punya luas bermakna.

### 4. Bagaimana Riverpod mengubah draf?

```mermaid
sequenceDiagram
  Pengguna->>Halaman: ketuk peta
  Halaman->>Controller: add(position)
  Controller->>Controller: state = state.commit(...)
  Controller-->>Halaman: draf baru
  Halaman->>Peta: gambar ulang lapisan
  Halaman->>Panel: angka baru
```

Halaman memakai `ref.watch` untuk membaca dan `ref.read` untuk memberi perintah. Provider-nya `autoDispose`, jadi draf hilang bersama halamannya.

### 5. Bagaimana penanda dan bidang ikut berubah?

`ParcelDraftLayer` menerima draf dan menyusun lapisan dari isinya. Draf baru berarti susunan baru. `MapController` tidak ikut dibuat ulang, jadi kamera diam.

### 6. Bagaimana lapisan Flutter Map bekerja?

Lapisan ditumpuk seperti kertas bening: tile di bawah, bidang di tengah, penanda di atas. Semua lapisan memakai kamera yang sama, sehingga bergerak bersama. Tombol dan kredit berada di luar tumpukan itu, jadi tetap diam.

### 7. Mengapa WGS84 diubah ke TM-3?

Derajat bukan satuan panjang. Satu derajat bujur sekitar 111 km di khatulistiwa dan mengecil ke arah kutub. TM-3 mengubahnya menjadi meter. Titik 1 menjadi E 293767,979 dan N 648518,736 di zona 49.1.

### 8. Bagaimana luas dihitung?

Dengan rumus shoelace. Kurangi semua titik dengan titik 1 supaya angkanya kecil:

| Titik | x | y |
|---|---|---|
| 1 | 0 | 0 |
| 2 | 120,032 | −0,239 |
| 3 | 119,873 | −80,199 |
| 4 | −0,159 | −79,960 |

- Titik 2 dan 3: 120,032 × (−80,199) − 119,873 × (−0,239) ≈ −9.597,80
- Titik 3 dan 4: 119,873 × (−79,960) − (−0,159) × (−80,199) ≈ −9.597,80
- Pasangan yang memuat titik 1 bernilai 0.

Luas = |−19.195,6| ÷ 2 ≈ **9.597,8 m²**. Kode memakai angka lengkap dan mendapat 9.597,775 m². Tanda minus hanya berarti titiknya searah jarum jam.

### 9. Bagaimana keliling dihitung?

Setiap sisi memakai Pythagoras, termasuk sisi penutup dari titik terakhir ke titik pertama. Sisi 1–2: √(120,032² + 0,239²) ≈ 120,03 m. Sisi 2–3: √(0,159² + 79,960²) ≈ 79,96 m. Totalnya 2 × (120,03 + 79,96) ≈ **399,98 m**.

### 10. Bagaimana bentuk salah ditemukan?

Setiap pasang sisi diperiksa. Dua sisi bersilangan jika ujung sisi pertama berada di sisi yang berlawanan dari sisi kedua, dan sebaliknya. Pada urutan 1-3-2-4, sisi pertama dan ketiga bersilangan, dan kedua sisi itulah yang diwarnai merah.

### 11. Bagaimana mengedit titik mengubah ukuran?

Pratinjau menghasilkan draf baru, lalu `check` menghitung ulang semuanya. Contoh: titik 3 digeser ke lintang −7,700900. Luas berubah dari 9.597,78 menjadi 10.772,61 m², dan keliling dari 399,98 menjadi 421,15 m.

### 12. Bagaimana Urungkan bekerja?

Sebelum setiap perubahan, daftar titik yang lama dimasukkan ke `history`. Urungkan mengambil daftar terakhir. Seretan hanya dicatat saat jari diangkat.

### 13. Bagaimana mencegah angka basi?

Ukuran tidak disimpan di tempat lain. Ukuran adalah bagian dari draf yang digambar:

```dart
late final DraftCheck check = DraftCheck.of([
  for (final vertex in vertices) vertex.position,
]);
```

Tidak ada proses di belakang layar, jadi tidak ada hasil lama yang datang terlambat.

### 14. Mengapa logika dan tampilan dipisah?

`domain` tidak mengenal Flutter, jadi aturannya diuji tanpa layar dan tanpa peta. Mesin hitung hanya menyebut "sisi 0 dan 2 bersilangan". Kalimat, warna, dan pembulatan diputuskan di `presentation`. Kalimat bisa diubah tanpa menyentuh rumus.

### 15. Bagaimana draf disimpan?

Lihat [Dari draf ke database](#dari-draf-ke-database). Yang disimpan adalah koordinat derajat asli, urutan, zona, dan hasil ukurnya. Koordinat asli tidak boleh hilang, supaya ukuran bisa dihitung ulang jika cara ukurnya berubah.
