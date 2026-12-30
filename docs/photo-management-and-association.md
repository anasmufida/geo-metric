# Tempel ke foto dan foto dokumentasi

Dokumen ini menjelaskan dua hubungan antara foto dan bidang: foto sebagai **asal letak sudut**, dan foto sebagai **dokumentasi lahan**. Tabelnya ada di [Database lokal](local-database.md), rumusnya di [Mesin hitung spasial](spatial-engine.md).

**Phase 09, 30 Desember 2026**

| Bagian | Status |
|---|---|
| Tempel ke foto di Gambar Manual | **Completed**, diuji di emulator Android. Di simulator iOS baru sampai pratinjau |
| Memilih, menambah, dan melepas foto dokumentasi | **Completed**, diuji di emulator Android dan simulator iOS |
| Skema versi 4, tabel `parcel_photos` | **Completed**. Versi 5 di Phase 10 menambah [keterangan asal sudut](report-generation-and-export.md#database-versi-5) |
| HP fisik, TalkBack, VoiceOver | **Pending** |
| ADR-009, foto di garis batas | Belum Accepted. Kode memakai keputusan implementasi sementara |

> Sejak Phase 11, tempel ke foto dan foto dokumentasi juga menerima titik [Estimasi Objek](offset-geotagging.md), dengan keterangan bahwa letaknya perkiraan.

## Bagian A. Fitur

### Dua hubungan yang berbeda

| | Asal sudut | Dokumentasi |
|---|---|---|
| Pertanyaan | Dari mana letak sudut ini? | Foto apa yang menggambarkan lahan ini? |
| Disimpan di | `parcel_vertices.source_photo_id` | `parcel_photos` |
| Jumlah | Paling banyak satu foto per sudut | Banyak foto per bidang |
| Dibuat saat | Titik ditempelkan ke foto, atau dipilih di Dari Titik Foto | Pengguna mencentang foto |
| Memengaruhi luas | Ya, koordinatnya disalin | Tidak |
| Foto dihapus | Rujukan dikosongkan, koordinat tetap | Baris hubungan ikut hilang |

Satu foto boleh punya keduanya. Yang satu tidak pernah membuat yang lain secara otomatis.

### Tempel ke foto

```mermaid
stateDiagram-v2
  [*] --> Menggambar
  Menggambar --> EditPosisi: tekan titik
  EditPosisi --> MemilihFoto: Tempel ke foto
  MemilihFoto --> MemilihFoto: ketuk pin, pratinjau berubah
  MemilihFoto --> EditPosisi: kembali, pratinjau dipulihkan
  MemilihFoto --> Menggambar: Gunakan koordinat foto
  Menggambar --> Menggambar: Urungkan
```

| Aturan | Alasan |
|---|---|
| Hanya terjadi setelah pengguna menekan pin dan tombolnya | Aplikasi tidak tahu foto mana yang dimaksud |
| Hanya titik yang sedang dibuka yang berubah | Bentuk lain tidak boleh bergeser diam-diam |
| Tidak menambah titik dan tidak mengubah foto | Yang disalin hanya koordinatnya |
| Jarak pergeseran ditampilkan, tanpa batas jarak | Belum ada dasar untuk menetapkan ambang |
| Foto yang sudah dipakai titik lain ditolak | Dua sudut di tempat yang sama tidak punya sisi |
| Bentuk bersilangan boleh dilihat, tetapi Selesai tidak aktif | Bentuk tidak pernah diperbaiki otomatis |
| Foto asal dihapus sebelum disimpan: Selesai tidak aktif | Bidang baru tidak boleh menunjuk foto yang tidak ada |

### Foto dokumentasi

```mermaid
flowchart TD
  A["Tinjau bidang<br/>atau Detail, Tambah Foto"] --> B["Periksa letak semua foto"]
  B --> C{"Di dalam atau<br/>tepat di batas?"}
  C -->|Tidak| X["Tidak ditawarkan"]
  C -->|Ya| D["Calon, belum tercentang"]
  D --> E["Pengguna mencentang"]
  E --> F["Simpan bidang<br/>atau Tautkan"]
  F --> G[("parcel_photos")]
```

Tidak ada foto yang tercentang sendiri. Rancangan Figma menulis "tertaut otomatis", tetapi permintaan tahap ini mewajibkan persetujuan pengguna, jadi itulah yang diikuti.

| Aksi | Baris hubungan | Titik foto dan berkas | Bidang |
|---|---|---|---|
| Tambah Foto | Bertambah | Tetap | Tetap |
| Lepas dari Bidang | Satu baris hilang | Tetap | Tetap |
| Hapus titik foto | Semua baris foto itu hilang | Hilang | Batas dan ukuran tetap |
| Hapus bidang | Semua baris bidang itu hilang | Tetap | Hilang |
| Ubah nama, sembunyikan pin | Tetap | Tetap | Tetap |

### Keputusan implementasi sementara

- Foto di dalam dan tepat di batas ditawarkan. Foto di luar tidak. Aturannya hanya satu fungsi, `canDocument`, sehingga mudah diganti setelah ADR-009 diputuskan.
- Pilihan dikosongkan setiap batas yang diterapkan berubah, karena foto yang tadinya di dalam bisa menjadi di luar.
- Foto yang berkasnya hilang tidak bisa dicentang sebagai dokumentasi baru, tetapi koordinatnya masih bisa ditempelkan ke titik. Hubungan lama tetap ada dengan keterangan "Berkas foto tidak ada".
- Bidang yang semua titiknya ditempelkan ke foto tetap bermetode Gambar Manual. Metode mencatat cara membuat bidang, bukan asal titiknya.

### Pemetaan Figma

File Figma tidak diubah.

| Node | Layar | Kode | Perbedaan dan alasan |
|---|---|---|---|
| `28:49127` | 13.05 Gambar Manual | `DrawingPanel` | Kalimat "Foto tertaut otomatis" tidak dipakai |
| `28:49251` | 13.06 Edit posisi | `EditPositionPanel` | "Sesuaikan ke titik foto terdekat" menjadi "Tempel ke foto". Pengguna memilih sendiri fotonya |
| `28:49568` | 02.10 Tempel ke foto | `SnapPanel` | Ditambah ukuran sementara dan jarak pergeseran |
| `28:52044` | 17.04 Detail | `ParcelDocumentation` | Daftar di panel dan penanda di peta. Foto yang juga menjadi sudut hanya tampil sebagai nomor sudut |
| - | Memilih, menambah, melepas dokumentasi | `DocumentationPage`, `ConfirmSheet` | New Flow tidak punya layarnya, jadi disusun dari komponen yang ada |

## Bagian B. Rancangan kode

```mermaid
flowchart LR
  subgraph P["parcel/presentation"]
    DR["parcelDraftProvider"]
    SC["draftScanProvider<br/>parcelScanProvider"]
    CH["documentationChoiceProvider"]
  end
  subgraph D["parcel/domain"]
    DS["DocumentationScan"]
    PO["canDocument"]
    NP["NewParcel"]
  end
  DR --> SC --> DS
  DS --> PO
  DS --> G["core/geospatial<br/>locatePoint"]
  CH --> NP
  DR --> NP
  NP --> R["ParcelRepository"] --> DAO["ParcelDao"] --> DB[("SQLite")]
```

| Yang dimiliki | Pemilik |
|---|---|
| Letak dan asal titik draf | `ParcelDraftController` |
| Pratinjau sebelum memilih foto | State `ParcelDigitizePage` |
| Letak foto terhadap bidang | `DocumentationScan` di domain |
| Aturan foto mana yang ditawarkan | `documentation_policy.dart` |
| Centang yang belum disimpan | `DocumentationChoiceController`, lalu state `DocumentationPage` |
| Hubungan yang tersimpan | `ParcelRepository`. `geotag` tidak mengenalnya |

Tidak ada paket baru, database kedua, atau mesin hitung kedua. Perintah tambah dan lepas masuk ke `ParcelRepository`, karena selalu dimulai dari satu bidang dan harus satu transaksi dengan bidangnya.

## Bagian C. Pengujian

Tes otomatis: **925 lulus, 0 gagal** untuk seluruh proyek, naik dari 847. `flutter analyze` bersih.

| Berkas | Yang dibuktikan |
|---|---|
| `snap_vertex_test.dart` | Salinan letak, asal, urungkan, dan penolakan |
| `documentation_scan_test.dart` | Dalam, luar, batas, bidang cekung, foto yang gagal dihitung |
| `documentation_repository_test.dart` | Simpan, tambah, lepas, hapus, pembatalan, buka ulang |
| `snap_page_test.dart`, `documentation_page_test.dart` | Alur di layar, kegagalan, dan ukuran layar |
| `migration_test.dart`, `app_database_test.dart` | Versi 1, 2, dan 3 ke 4, serta aturan tabel |

| Di perangkat tiruan | Android | iOS |
|---|---|---|
| Versi 3 ke 4, semua baris lama sama | Lulus | Bidang dan foto tetap ada |
| Tempel ke foto, 9.600 menjadi 8.800 m² | Lulus | Hanya sampai pratinjau, dengan bentuk lain |
| Pin bertumpuk | Hanya tes otomatis | Lulus |
| Urungkan, bentuk bersilangan, foto yang sudah dipakai | Lulus | Hanya tes otomatis |
| Simpan bidang dan dokumentasi tanpa internet | Lulus | Tidak dicoba, agar jaringan Mac tidak terganggu |
| Tutup paksa lalu buka lagi | Lulus | Lulus |
| Tambah foto | Lulus | Lulus |
| Berkas foto hilang | Hanya tes otomatis | Lulus |
| Lepas foto, hapus foto berperan ganda, hapus bidang | Lulus | Hanya tes otomatis |

Titik fotonya data uji yang dimasukkan dari luar aplikasi, bukan hasil kamera di lapangan.

**Kesalahan yang ditemukan dan diperbaiki:**

| Kesalahan | Perbaikan |
|---|---|
| Panel Tempel ke foto rusak saat memuat atau gagal, karena memakai pesan sehalaman di dalam panel | Diganti pesan ringkas |
| Panel Detail meninggi setelah foto terbaca, sehingga nomor titik tertutup tombol peta | Kamera diatur ulang saat tinggi peta berubah, kecuali peta sudah digeser pengguna |
| Baris titik asal foto tidak bergambar, jadi tidak sejajar | Diberi gambar kamera |

### Performa

Nilai tengah dalam milidetik di Mac M1 Pro, lewat `flutter test`, SQLite di memori. Ini **bukan** kecepatan di HP.

| Pekerjaan | 10 foto | 100 foto | 1.000 foto |
|---|---|---|---|
| Memeriksa letak semua foto terhadap 4 sisi | 0,08 | 0,27 | 0,42 |
| Menautkan semua foto | 1,0 | 2,0 | 5,9 |
| Membaca dokumentasi satu bidang | 0,6 | 1,5 | 6,7 |

Pin di peta tetap bagian termahal, lihat [angka Phase 08](photo-polygon-digitization.md#performa).

## Bagian D. Belajar dari kode

Contoh memakai meter di bidang TM-3 dari sudut A: A(0, 0), B(120, 0), C(120, 80), D(0, 80). Bukan lintang dan bujur.

### Asal sudut dan tempel ke foto

**1. Apa beda asal sudut dan dokumentasi?** Asal menjawab "dari mana letaknya", dokumentasi menjawab "bagaimana rupanya". Lihat tabel di Bagian A.

**2. Mengapa satu foto bisa punya dua peran?** Foto patok di sudut C memberi letak C, sekaligus menunjukkan rupa patoknya. Foto pohon di tengah lahan hanya dokumentasi.

**3. Apa itu tempel ke foto (vertex snapping)?** Memindahkan satu titik tepat ke koordinat sebuah foto, tanpa mengetik angka.

**4. Apa bedanya dengan Edit posisi?** Edit posisi memberi angka tanpa asal. Tempel ke foto memberi angka sekaligus catatan asalnya.

**5. Mengapa harus eksplisit?** Foto terdekat belum tentu foto yang benar. GPS ponsel bisa meleset beberapa meter, jadi dua patok berdekatan bisa tertukar.

**6. Bagaimana titik foto menjadi pilihan?** `photoCandidatesProvider` membaca `photo_points` dan hanya mengambil yang dibutuhkan bidang: identitas, nomor, nama, letak, waktu, dan nama berkas.

**7. Bagaimana koordinat disalin?**

```dart
state = state.preview(
  VertexEdit(
    vertexId: edit.vertexId,
    position: photo.position,
    source: PhotoSource(photo.photoId),
    isDragging: false,
  ),
);
```

`position` adalah nilai, bukan rujukan. Setelah disalin, perubahan pada foto tidak bisa menggeser titik.

**8. Bagaimana satu bidang memakai asal campuran?** Setiap titik membawa asalnya sendiri. Mesin hitung hanya menerima koordinat, jadi tidak peduli asalnya.

**9. Apa beda metode bidang dan asal titik?** Metode milik bidang dan tidak berubah. Asal milik setiap titik. Contoh nyata: bidang Gambar Manual dengan "1 dari 4 titik dari foto".

**10. Bagaimana asal berubah?**

| Dari | Aksi | Menjadi |
|---|---|---|
| Peta | Tempel ke foto 6 | Foto 6 |
| Foto 6 | Tempel ke foto 7 | Foto 7 |
| Foto 6 | Digeser atau diketik ke letak lain | Peta |
| Foto 6 | Diketik kembali ke letak yang sama | Foto 6 |
| Foto 6 | Foto dihapus setelah bidang tersimpan | Foto, sudah dihapus |

**11. Mengapa menggeser melepas asal foto?** Letaknya tidak lagi sama dengan foto. Tetap menulis "dari foto" berarti mencatat asal yang salah.

**12. Bagaimana Urungkan mengembalikan keduanya?** Riwayat menyimpan daftar titik utuh. Letak dan asal ada di objek yang sama, jadi selalu kembali bersama.

**13. Kapan bentuk diperiksa ulang?** Setiap kali. Draf baru berarti objek baru, dan `check` dihitung dari objek itu. Tidak ada tombol hitung ulang yang bisa terlupa.

**14–15. Bagaimana satu titik mengubah luas dan keliling?** C(120, 80) ditempelkan ke foto di C′(100, 80):

| | Sebelum | Sesudah |
|---|---|---|
| Titik C | (120, 80), peta | (100, 80), foto |
| Jumlah Shoelace | 0 + 9.600 + 9.600 + 0 = 19.200 | 0 + (120·80 − 100·0) + (100·80 − 0·80) + 0 = 17.600 |
| Luas = ½ × jumlah | 9.600 m² | 8.800 m² |
| Sisi BC | 80 | √(20² + 80²) = √6.800 = 82,462 |
| Sisi CD | 120 | 100 |
| Keliling | 400 m | 120 + 82,462 + 100 + 80 = 382,462 m |

Hanya dua sisi yang menyentuh C yang berubah, tetapi semua titik tetap dihitung ulang supaya hasilnya tidak bercampur.

**16. Mengapa satu CRS untuk semua titik?** Angka meter dari dua zona TM-3 punya titik nol berbeda. Mencampurnya seperti menjumlahkan kilometer dari dua kota awal yang berbeda.

### Titik di dalam bidang

**17. Apa itu point-in-polygon?** Menentukan apakah sebuah titik berada di dalam, di luar, atau di batas bidang.

| | |
|---|---|
| Tujuan | Memilih foto yang layak ditawarkan sebagai dokumentasi |
| Masukan | Titik P(E, N) dan sudut bidang V₀ … Vₙ₋₁, meter, zona yang sama |
| Keluaran | `inside`, `outside`, atau `boundary` |
| Waktu | O(n) untuk satu titik, n jumlah sudut |

**18. Bagaimana ray casting bekerja?** Tarik sinar dari P ke timur, lalu hitung sisi yang dilewati. Untuk sisi dari a ke b:

```text
dilewati jika  (Na > Np) ≠ (Nb > Np)
        dan    Ep < Ea + (Np − Na) · (Eb − Ea) / (Nb − Na)
```

| Simbol | Arti | Satuan |
|---|---|---|
| Ep, Np | Letak foto ke timur dan utara | m |
| Ea, Na, Eb, Nb | Ujung sisi | m |
| Ruas kanan baris kedua | Letak timur saat sisi memotong sinar | m |

```text
di_dalam ← salah
untuk setiap sisi (a, b):
    jika jarak P ke sisi ≤ 0,01 m: kembalikan BATAS
    jika sisi tidak melintasi ketinggian P: lanjut
    jika sisi berada di timur P: di_dalam ← bukan di_dalam
kembalikan DALAM jika di_dalam, selain itu LUAR
```

Kode menghindari pembagian. `orientation(a, b, P) > 0` berarti P di kiri sisi. P di kiri sisi yang naik, atau di kanan sisi yang turun, berarti sisinya ada di timur:

```dart
final isLeft = orientation(a, b, point) > 0;
final isRising = b.northing > a.northing;
if (isLeft == isRising) isInside = !isInside;
```

**19–20. Mengapa ganjil berarti dalam dan genap berarti luar?** Ujung sinar yang sangat jauh pasti di luar. Setiap melewati sisi, keadaannya berbalik. Satu kali balik dari luar berarti asalnya dari dalam. Dua kali balik berarti kembali ke luar.

Hitungan manual untuk lima foto uji:

| Foto | Sisi BC di E = 120 | Sisi DA di E = 0 | Dilewati | Hasil |
|---|---|---|---|---|
| P1 (60, 40) | Timur, 60 < 120 | Barat | 1 | Dalam |
| P2 (150, 40) | Barat | Barat | 0 | Luar |
| P3 (120, 40) | Jarak 0 m | - | - | Batas |
| P4 (0, 0) | - | Jarak 0 m | - | Batas |
| P5 (30, 70) | Timur, 30 < 120 | Barat | 1 | Dalam |

Contoh `orientation` untuk P1 dan sisi BC: (120 − 120)·(40 − 0) − (80 − 0)·(60 − 120) = 4.800. Positif berarti di kiri, dan BC naik, jadi BC dilewati.

**21. Bagaimana sisi mendatar?** AB dan CD punya Na = Nb, jadi syarat pertama tidak pernah terpenuhi. Sisi itu dilewati tanpa kode khusus, dan tidak ada pembagian dengan nol.

**22. Bagaimana sinar yang tepat mengenai sudut?** Tanda `>` memasukkan ujung bawah dan mengeluarkan ujung atas. Sudut yang dipakai dua sisi hanya dihitung sekali, jadi jumlahnya tidak keliru.

**23. Bagaimana memeriksa titik di sisi?** Titik diproyeksikan ke garis: `t = (P − a)·(b − a) / |b − a|²`, lalu t dibatasi 0 sampai 1. Jarak P ke titik itu dibandingkan dengan 0,01 m. Untuk P3: t = 80·40 / 6.400 = 0,5, titik terdekat (120, 40), jarak 0.

**24. Apa beda ketiga hasilnya?** Dalam dan luar adalah wilayah, batas adalah garis setebal 1 cm di kedua sisi.

**25. Mengapa batas diperiksa lebih dulu?** Di garis, pembulatan komputer bisa memberi hasil dalam atau luar secara acak. Dengan hasil ketiga, mesin tidak perlu menebak, dan aturan bisnis yang memutuskan.

**26. Untuk apa toleransi 0,01 m?** Menampung pembulatan saat derajat diubah ke meter. Foto 5 mm dari garis disebut batas, foto 2 cm dari garis tidak. Akibat nyatanya terlihat di emulator: titik yang diketik dengan enam desimal bergeser beberapa sentimeter, sehingga foto yang semula tepat di sudut menjadi di luar.

**27. Apa bedanya dengan akurasi GPS?** Toleransi mengurus pembulatan angka. Akurasi GPS, misalnya ± 3 m, menggambarkan ketidakpastian posisi di lapangan. Melebarkan toleransi menjadi 3 m akan ikut menawarkan foto lahan tetangga. Karena itu hasil "di dalam" **bukan** bukti bahwa pemotret benar-benar berdiri di dalam lahan.

**28. Apa itu bounding box?** Persegi terkecil yang memuat bidang. Memeriksanya hanya butuh empat perbandingan.

**29. Mengapa tidak cukup untuk bidang cekung?** Bidang L dengan sudut (0,0), (120,0), (120,30), (40,30), (40,80), (0,80) punya kotak 120 × 80. Foto (60, 40) ada di dalam kotak, tetapi di ketinggian 40 bidangnya hanya sampai E = 40. Sinar ke timur tidak melewati sisi mana pun, jadi hasilnya luar.

**30. Bagaimana pemeriksaan kasar lalu tepat (broad phase)?** Kotak dipakai untuk membuang titik yang jelas jauh, lalu sisanya diperiksa tepat. GeoMetric **tidak** memakainya. Untuk 1.000 foto dan 4 sisi, pemeriksaan tepat hanya 0,42 ms di Mac, jadi tambahan itu belum diperlukan.

**31. Bagaimana calon foto ditemukan?** `DocumentationScan.of` mengubah batas ke meter sekali, lalu setiap foto diubah ke zona yang sama dan diperiksa. Foto yang terlalu jauh untuk zona itu dihitung **gagal**, bukan luar, karena letaknya memang tidak diketahui.

**32. Apa beda menemukan otomatis dan menautkan otomatis?** Menemukan hanya menghitung dan bisa diulang kapan saja. Menautkan menulis data. Foto di dalam lahan bisa saja foto sepatu, jadi penulisan menunggu pengguna.

**33. Bagaimana mencegah calon basi?** Tidak ada nomor revisi. Hasil pemeriksaan adalah turunan langsung dari draf, sehingga draf baru selalu menghasilkan pemeriksaan baru. Centang dikosongkan jika batasnya berubah. Yang diterapkan selalu irisan antara centang dan calon terbaru, dan database memeriksa sekali lagi di dalam transaksi.

### Database

**34. Apa itu banyak ke banyak?**

| `parcel_id` | `photo_id` | Arti |
|---|---|---|
| Kebun A | foto 1 | Bidang A punya dua foto |
| Kebun A | foto 4 | |
| Kebun B | foto 4 | Foto 4 dipakai dua bidang |

**35. Mengapa butuh tabel penghubung?** Satu kolom hanya menyimpan satu nilai. Kolom `photo_id` di `parcels` hanya memuat satu foto, dan kolom `parcel_id` di `photo_points` hanya memuat satu bidang.

**36–37. Apa itu kunci utama gabungan, dan bagaimana ia mencegah duplikat?**

```sql
CREATE TABLE parcel_photos (
  parcel_id TEXT NOT NULL REFERENCES parcels (id) ON DELETE CASCADE,
  photo_id TEXT NOT NULL REFERENCES photo_points (id) ON DELETE CASCADE,
  PRIMARY KEY (parcel_id, photo_id)
) WITHOUT ROWID, STRICT;
```

Kedua kolom bersama-sama harus unik. Menekan tombol dua kali tidak bisa membuat dua baris. Kode memakai `INSERT OR IGNORE`, jadi pengulangan dianggap berhasil.

**38. Apa tugas foreign key?** Menolak baris yang menunjuk bidang atau foto yang tidak ada, walaupun kode Dart keliru.

**39. Apa beda CASCADE dan SET NULL?** Foto 6 menjadi asal titik 3 sekaligus dokumentasi. Hasil nyata di emulator setelah foto itu dihapus:

| | Sebelum | Sesudah | Aturan |
|---|---|---|---|
| `parcel_photos` | foto 5, foto 6 | foto 5 | `CASCADE`, barisnya hilang |
| Asal titik 3 | `photo`, foto 6 | `photo`, NULL | `SET NULL`, barisnya tetap |
| Luas | 8799,6707298405781 | 8799,6707298405781 | Tidak dihitung ulang |
| `updated_at` | 1798566433971 | 1798566433971 | Bidang tidak ditulis |

**40. Bagaimana pembaruan versi 3 ke 4?**

```dart
from3To4: (migrator, schema) async {
  await migrator.createTable(schema.parcelPhotos);
  await migrator.create(schema.ixParcelPhotosPhoto);
},
```

Tabel lama tidak disentuh, dan tabel baru dibiarkan kosong. Contoh pembatalan: tes menaruh tabel lain bernama `ix_parcel_photos_photo`, sehingga langkah kedua gagal. Tabel dari langkah pertama ikut hilang, versinya tetap 3, dan ketiga sudut masih ada. Setelah penghalangnya dihapus, pembaruan berhasil.

**41. Bagaimana bidang dan dokumentasi disimpan bersama?**

```mermaid
sequenceDiagram
  actor U as Pengguna
  participant S as Sheet nama
  participant R as ParcelRepository
  participant D as SQLite
  U->>S: Simpan bidang
  S->>R: save, sudut dan foto pilihan
  R->>D: BEGIN
  R->>D: foto asal masih ada?
  R->>D: foto dokumentasi masih ada?
  alt semua ada
    R->>D: INSERT parcels, parcel_vertices, parcel_photos
    D-->>R: COMMIT
    S-->>U: Detail bidang
  else ada yang hilang
    D-->>R: ROLLBACK
    S-->>U: pesan, gambar dan pilihan tetap ada
  end
```

Contoh: dua foto dipilih, lalu yang kedua gagal ditulis. Bidang, empat sudut, dan foto pertama ikut dibatalkan, sehingga ketiga tabel tetap kosong.

**42. Apa beda melepas dan menghapus foto?**

```sql
-- Lepas dari Bidang
DELETE FROM parcel_photos WHERE parcel_id = 'A' AND photo_id = '1';
-- Hapus titik foto
DELETE FROM photo_points WHERE id = '1';
```

Perintah pertama menyentuh satu baris. Foto 1 tetap ada di Peta, di Riwayat, dan di bidang lain.

**43. Mengapa menghapus bidang tidak menghapus foto?** Foto adalah catatan lapangan yang berdiri sendiri dan bisa dipakai bidang lain. Di emulator, menghapus bidang mengosongkan hubungannya, sedangkan lima foto dan lima berkasnya tetap.

**44. Bagaimana Detail ikut berubah?** `watchDocumentation` membaca `parcel_photos` digabung dengan `photo_points`. Drift mengirim hasil baru saat salah satunya berubah, termasuk saat foto diganti nama. Daftar bidang di Peta tidak ikut dibaca ulang.

**45. Bagaimana penghapusan berkas bekerja bersama hubungan ini?** Urutannya tetap seperti di [Penyimpanan foto](photo-storage.md): berkas ke `trash`, `DELETE`, lalu buang. SQLite menghapus hubungan di dalam `DELETE` yang sama. Jika gagal, berkas, hubungan, dan asal sudut kembali bersama.

**46. Bagaimana menghindari foto ganda?** Yang disimpan hanya identitas foto. Satu berkas tetap satu, walaupun dipakai sepuluh bidang.

**47. Bagaimana gambar kecil menghemat memori?** Halaman pilihan memakai `ListView.separated`, yang hanya membuat baris di dekat layar. Detail menampilkan lima baris dulu. Gambar juga dibaca dalam ukuran kecil, bukan ukuran aslinya.

**48. Bagaimana waktunya terhadap banyak foto?** O(n + m·n) untuk m foto dan n sudut: n untuk mengubah batas sekali, lalu m kali pemeriksaan. 1.000 foto dan 100 sudut berarti sekitar 100.000 pemeriksaan sisi.

**49. Bagaimana menguji tanpa menyalin jawaban dari kode?** Harapannya berasal dari hitungan tangan di petak 120 × 80, dan rumus 382,462 m ditulis dari Pythagoras. Transformasi TM-3 sudah dibandingkan dengan PROJ di Phase 04.

**50. Apa dasar untuk Phase 10?** Laporan bisa mengambil bidang, sudut beserta asalnya, dan foto dokumentasi dari data tersimpan. Yang belum ada: akurasi foto saat bidang disimpan. Jika foto asal dihapus, akurasinya ikut hilang, sehingga laporan hanya bisa menulis "tidak tersedia". Apakah nilai itu perlu disalin adalah keputusan produk yang belum dibuat.

### Dua alur lengkap

```mermaid
flowchart LR
  A["Titik di peta"] --> B["Pilih foto"] --> C["Salin koordinat"] --> D["Catat asal"]
  D --> E["Derajat ke TM-3"] --> F["Periksa bentuk"] --> G["Luas dan keliling"]
```

```mermaid
flowchart LR
  A["Batas bidang"] --> C["locatePoint"]
  B["Letak foto"] --> C
  C --> D["Calon"] --> E["Centang pengguna"] --> F["Transaksi"] --> G[("parcel_photos")] --> H["Detail bidang"]
```

## Keterbatasan

- Letak foto adalah posisi HP, bukan objek yang dipotret. Foto pagar dari luar lahan tidak ditawarkan.
- Foto dan bidang sama-sama punya ketidakpastian beberapa meter. Hasil di dekat batas bisa berbeda dari keadaan sebenarnya.
- Batas bidang yang sudah tersimpan belum bisa diubah, jadi tempel ke foto hanya berlaku saat menggambar.
- Urutan foto dokumentasi mengikuti waktu memotret dan belum bisa diatur.

## Daftar periksa di HP fisik

Semuanya **belum dilakukan**.

- [ ] Potret patok, gambar bidang, tempelkan titiknya, lalu bandingkan sisi lahan dengan meteran.
- [ ] Berdiri 1 m di dalam dan 1 m di luar batas, lalu lihat foto mana yang ditawarkan.
- [ ] Bidang dengan 50 foto atau lebih di HP Android lama: gulir, memori, dan suhu.
- [ ] TalkBack dan VoiceOver di Tempel ke foto, pilihan foto, dan Lepas dari Bidang.
- [ ] Perbarui aplikasi versi lama yang berisi data nyata, setelah datanya dicadangkan.
