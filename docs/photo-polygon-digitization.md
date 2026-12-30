# Bidang dari titik foto

Dokumen ini menjelaskan cara titik foto dipilih menjadi batas bidang, dan mengapa bidang itu tetap utuh saat fotonya dihapus. Tabelnya ada di [Database lokal](local-database.md), rumusnya di [Mesin hitung spasial](spatial-engine.md).

**Phase 08, 29 Desember 2026**

| Bagian | Status |
|---|---|
| Memilih, melepas, mengurungkan, mengukur, meninjau, menyimpan | **Completed**, diuji di emulator Android dan simulator iOS dengan titik foto buatan |
| Asal setiap sudut, skema versi 3 | **Completed** |
| Foto dari kamera sungguhan di HP fisik, VoiceOver, TalkBack | **Pending** |
| Menautkan foto dokumentasi ke bidang | **Completed di Phase 09**, lihat [Tempel ke foto dan foto dokumentasi](photo-management-and-association.md) |
| ADR-008, 009, 016 | Belum Accepted. Kode memakai keputusan implementasi sementara |

> Sejak Phase 11, titik foto bisa berupa [Estimasi Objek](offset-geotagging.md). Sudutnya memakai letak objek, dan caranya disalin supaya tetap dikenali setelah fotonya dihapus.

## Bagian A. Fitur

### Alur

```mermaid
stateDiagram-v2
  [*] --> Memuat
  Memuat --> Gagal: foto tidak terbaca
  Gagal --> Memuat: Coba lagi
  Memuat --> Kurang: 0, 1, atau 2 foto
  Memuat --> Memilih: minimal 3 foto
  Memilih --> Memilih: pilih, lepas, urungkan
  Memilih --> Meninjau: Selesai, hanya jika sah
  Meninjau --> Memilih: Lanjut memilih
  Meninjau --> Menamai: Simpan bidang
  Menamai --> Meninjau: Batal
  Menamai --> Menamai: gagal, pilihan tetap ada
  Menamai --> Tersimpan
  Tersimpan --> [*]
```

| Langkah | Yang terjadi |
|---|---|
| Masuk | Dari Beranda, tab Peta, atau tombol **Buat Bidang dari Titik Ini** di Detail titik foto. Yang terakhir langsung memilih titik itu |
| Calon | Semua titik foto di database, termasuk yang penandanya disembunyikan di Peta |
| Memilih | Ketuk pin. Nomor di pin adalah urutan memilih, bukan nomor foto |
| Pin bertumpuk | Jika jaraknya kurang dari 34 piksel, muncul daftar untuk memilih |
| Melepas | Ketuk lagi. Nomor sesudahnya bergeser, urutannya tetap |
| Urungkan | Mengembalikan daftar sebelum perubahan terakhir |
| Mengukur | Luas dan keliling muncul sejak titik ketiga, hanya untuk bentuk yang sah |
| Menyimpan | Sama dengan Gambar Manual: tinjau, beri nama, simpan |

Halaman ini tidak meminta izin kamera atau lokasi. Mengetuk peta kosong tidak menambah titik.

### Kondisi khusus

Semua aturan di tabel ini adalah keputusan implementasi sementara.

| Kondisi | Perlakuan | Alasan |
|---|---|---|
| Berkas foto hilang | Titik tetap bisa dipilih | Yang dipakai adalah koordinatnya, dan koordinat itu masih ada di database |
| Penanda disembunyikan di Peta | Tetap tampil di sini | Menyembunyikan hanya mengatur tampilan Peta |
| Foto dihapus saat sudah dipilih | Pin menjadi merah dan harus dilepas dulu | Bidang baru tidak boleh menunjuk foto yang tidak ada |
| Dua foto di tempat yang sama | Bisa dipilih, tetapi Selesai tidak aktif | Sisi tanpa panjang tidak bisa diukur |
| Foto di luar Indonesia | Bisa dipilih, ukurannya tidak ada | Zona TM-3 hanya untuk Indonesia |

### Pemetaan Figma

File Figma tidak diubah.

| Node | Layar | Kode | Perbedaan |
|---|---|---|---|
| `29:57838` | 01.03 Pilih metode | `ParcelMethodSheet` | - |
| `28:46947` sampai `28:47196` | 09.01–09.05 Memilih | `PhotoPolygonPage`, `PhotoChoiceLayer`, `PhotoSelectionPanel` | Tombol "Tampilkan semua" ditambahkan |
| `28:47258` | 09.06 Batalkan | `ConfirmSheet` | - |
| `28:47300` sampai `28:47422` | 09.07–09.09 Melepas, urungkan | Halaman yang sama | - |
| `28:56010` | 09.10 Bersilangan | `StatusBanner` | Pesan di panel, bukan sheet, supaya peta tetap terlihat |
| `28:51429` | 16.06 Simpan | `ParcelNameSheet` | - |
| `28:51834` | 17.01 Detail | `ParcelDetailPanel`, `ParcelSources` | Foto dokumentasi ditambahkan di Phase 09, ekspor di Phase 10 |
| `28:45630` | 06.01 Detail titik foto | `PhotoDetailPage` | - |
| - | 0–2 foto, memuat, gagal, pin bertumpuk | `PhotoPolygonPage`, `PhotoChoiceSheet` | Figma tidak punya layarnya |

## Bagian B. Rancangan kode

```mermaid
flowchart LR
  DB[("photo_points")] --> PP["photoPointsProvider"]
  PP --> PC["photoCandidatesProvider"]
  PC --> L["photoChoices"]
  D["photoDraftProvider<br/>PolygonDraft"] --> L
  L --> M["Pin di peta"]
  D --> K["DraftCheck<br/>TM-3, sah, ukuran"]
  D --> N["NewParcel"]
  N --> R["ParcelRepository"]
  R --> P[("parcels<br/>parcel_vertices")]
```

| Berkas di `features/parcel` | Tugas |
|---|---|
| `domain/models/vertex_source.dart` | Asal sudut: ditandai di peta atau dari foto |
| `domain/models/parcel_corner.dart` | Letak sudut beserta asalnya |
| `domain/models/photo_candidate.dart` | Bagian titik foto yang dibutuhkan bidang |
| `presentation/providers/photo_draft_provider.dart` | Pilih, lepas, urungkan |
| `presentation/photo_choice.dart` | Menggabungkan calon dengan draf menjadi pin |
| `presentation/pages/photo_polygon_page.dart` | Halaman dan tahapnya |

Gambar Manual dan Dari Titik Foto memakai `PolygonDraft`, `DraftCheck`, `ReviewPanel`, sheet nama, dan `ParcelRepository` yang sama.

### Aturan asal sudut

| `source_type` | `source_photo_id` | Arti |
|---|---|---|
| `manual` | NULL | Ditandai di peta |
| `photo` | Terisi | Disalin dari titik foto itu |
| `photo` | NULL | Disalin dari titik foto yang sudah dihapus |
| `manual` | Terisi | Ditolak oleh `CHECK` |

Bidang Dari Titik Foto hanya boleh berisi sudut dari foto. Sejak Phase 09, bidang Gambar Manual boleh mencampur keduanya. Satu foto paling banyak dipakai sekali per bidang.

## Bagian C. Pengujian

Tes otomatis: **847 lulus, 0 gagal** untuk seluruh proyek saat Phase 08 selesai. Titik uji `A, B, C, D` dibuat dengan PROJ dari petak 120 m × 80 m, jadi nilai harapannya tidak berasal dari kode yang diuji.

| Yang diuji di perangkat tiruan | Android | iOS |
|---|---|---|
| Versi 2 ke 3, bidang dan foto lama tetap ada | Lulus | Lulus |
| Empat titik: 9.600 m² dan 400 m | Lulus | Lulus |
| Lepas, urungkan, urutan bersilangan ditolak | Lulus | Lulus |
| Simpan, tutup aplikasi, buka lagi | Lulus | Lulus |
| Hapus foto asal, bidang tetap | Lulus | Lulus |
| Hapus bidang, foto tetap | Lulus | Lulus |
| Tanpa internet | Lulus | Tidak dicoba |
| Pin bertumpuk, berkas foto hilang | Lulus | Lulus di Phase 09 |

Android memakai emulator, iOS memakai simulator iPhone 18 Pro. Titik fotonya dimasukkan dari luar aplikasi sebagai data uji, bukan hasil kamera.

### Performa

Nilai tengah dalam milidetik, di Apple M1 Pro, lewat `flutter test` (mode debug, berkas SQLite asli). Ini **bukan** kecepatan di HP.

| Pekerjaan | 10 | 100 | 1.000 |
|---|---|---|---|
| Membaca calon foto | 0,4 | 1,4 | 3,9 |
| Menyusun daftar pin | 0,04 | 0,08 | 0,3 |
| Memperbarui pin di peta | 6,5 | 26 | 135 |
| Memilih 10 titik dan mengukur ulang | 1,3 | 1,3 | 0,7 |
| Mengubah semua sudut ke TM-3 | 0,05 | 0,3 | 0,3 |
| `SimplePolygon.check` semua sudut | 0,15 | 0,7 | 27 |
| Luas dan keliling | 0,01 | 0,03 | 0,03 |
| Menyimpan semua sudut | 2,1 | 3,6 | 38 |

Kolom berarti jumlah foto, dan untuk empat baris terakhir jumlah sudut dalam satu bidang. Pin adalah bagian termahal. 1.000 pin yang tampil bersamaan akan terasa berat, tetapi belum dioptimalkan karena belum ada data dari HP.

## Bagian D. Belajar dari kode

Contoh memakai petak meter: A(0, 0), B(120, 0), C(120, 80), D(0, 80). Angka ini meter di bidang TM-3, bukan lintang dan bujur.

### Dari foto menjadi calon

**1. Bagaimana `PhotoPoint` menjadi calon sudut?** `photoCandidatesProvider` mengambil yang dibutuhkan bidang saja: id, nomor, nama, posisi, serta akurasi dan waktu memotret. Dua yang terakhir disalin ke sudut sejak Phase 10. Nama berkas tidak diteruskan, karena bidang tidak memakainya.

**2. Apa beda foto dan sudut?** Foto adalah bukti lapangan dan hidup sendiri. Sudut adalah bagian dari bidang, dan hilang bersama bidangnya.

**3. Apa beda identitas dan koordinat?** Identitas menjawab "foto yang mana", koordinat menjawab "di mana". Pilihan dicocokkan lewat identitas: `vertex.photoId == photoId`.

**4. Mengapa dua foto bisa berkoordinat sama?** Orang bisa memotret dua kali di tempat yang sama. Keduanya tetap foto berbeda, sehingga tidak boleh digabung. Yang ditolak adalah bentuk bidangnya, bukan fotonya.

### Urutan dan state

**5. Mengapa urutan penting?** Titik yang sama bisa membentuk bidang berbeda:

| Urutan | Bentuk | Hasil |
|---|---|---|
| A, B, C, D | Persegi panjang | 9.600 m² |
| A, C, B, D | Pita bersilangan | Ditolak |

**6. Apa itu poligon berurut?** Daftar sudut yang tiap anggotanya disambung ke anggota berikutnya, dan yang terakhir disambung ke yang pertama. Aplikasi tidak pernah mengurutkan ulang titik, karena itu berarti menebak batas lahan.

**7. Bagaimana state yang tidak berubah bekerja?** Setiap aksi membuat `PolygonDraft` baru. Yang lama tidak disentuh, sehingga aman disimpan sebagai riwayat.

**8. Bagaimana Riverpod memperbarui pin?** Halaman memantau `photoDraftProvider`. Saat `state` diganti, halaman disusun ulang dan `photoChoices` menghasilkan daftar pin baru.

**9. Dari mana nomor pin?** Dari letaknya di daftar: `order: index + 1`. Nomor tidak disimpan, jadi tidak bisa salah setelah ada yang dilepas.

**10. Bagaimana melepas bekerja?**

```dart
state = state.commit([
  for (final vertex in state.committed)
    if (vertex.photoId != photoId) vertex,
]);
```

**11. Bagaimana urungkan mengembalikan urutan?** `commit` menyimpan daftar lama ke `history`, dan `undone` memakainya lagi.

| Aksi | Pilihan | Riwayat |
|---|---|---|
| Pilih A, B, C, D | A B C D | 4 daftar |
| Lepas B | A C D | 5 daftar |
| Urungkan | A B C D | 4 daftar |

B kembali ke nomor 2, bukan ke belakang, karena seluruh daftar yang dikembalikan.

### Dari titik menjadi ukuran

**12. Bagaimana poligon terbentuk?**

```mermaid
flowchart LR
  A["Derajat WGS84"] --> B["Meter TM-3"] --> C["SimplePolygon.check"] --> D["Luas dan keliling"]
  C -->|tidak sah| E["Alasan, tanpa angka"]
```

**13. Mengapa diperiksa sebelum dihitung?** Rumus luas selalu memberi angka, juga untuk bentuk yang salah. `polygonArea` hanya menerima `SimplePolygon`, dan objek itu hanya bisa dibuat oleh `check`. Bentuk yang salah tidak punya jalan menuju rumus.

**14. Bagaimana `SimplePolygon.check` bekerja?**

```text
buang sudut penutup jika sama persis dengan sudut pertama
jika sudut < 3                                  -> InsufficientVertices
jika ada zona yang berbeda                      -> MixedZones
jika ada dua sudut berjarak <= 0,01 m           -> ZeroLengthEdge / DuplicateVertex
jika semua sudut <= 0,01 m dari satu garis      -> CollinearVertices
untuk setiap pasang sisi:
    bertetangga dan berbalik arah               -> OverlappingEdges
    berpotongan                                 -> SelfIntersection
    berimpit                                    -> OverlappingEdges
    bersentuhan                                 -> SelfTouching
selain itu                                      -> ValidPolygon
```

Yang murah diperiksa lebih dulu. Pemeriksaan pasangan sisi sebanding dengan n², dan itu terlihat di tabel performa: 0,7 ms untuk 100 sudut, 27 ms untuk 1.000 sudut.

**15. Bagaimana persilangan ditemukan?** Dengan perkalian silang, `orientation(a, b, c)`:

`s = (Eb − Ea)(Nc − Na) − (Nb − Na)(Ec − Ea)`

| Simbol | Arti | Satuan |
|---|---|---|
| E, N | Easting dan northing | m |
| s | Positif: c di kiri garis a→b. Negatif: di kanan | m² |

Untuk urutan A, C, B, D, sisi A→C dibandingkan dengan sisi B→D:

| Hitungan | Hasil |
|---|---|
| orientation(A, C, B) = 120·0 − 80·120 | −9.600 |
| orientation(A, C, D) = 120·80 − 80·0 | +9.600 |
| orientation(B, D, A) = (−120)·0 − 80·(−120) | +9.600 |
| orientation(B, D, C) = (−120)·80 − 80·0 | −9.600 |

B dan D berada di sisi berlawanan dari A→C, begitu juga A dan C terhadap B→D. Artinya kedua sisi berpotongan, yaitu di (60, 40).

**16. Mengapa semua sudut memakai satu zona?** Setiap zona punya titik nol sendiri. Mengurangkan angka dari dua zona menghasilkan jarak yang salah. `projectVertices` selalu menghitung ulang semua sudut, jadi zonanya ikut berganti saat pilihan berubah.

**17. Bagaimana panjang sisi dihitung?** `d = √((Eb − Ea)² + (Nb − Na)²)`. Sisi B→D: √(120² + 80²) = 144,222 m.

**18. Bagaimana sisi penutup ikut terhitung?** `(i + 1) % vertices.length` kembali ke 0 di sudut terakhir. Kelilingnya 120 + 80 + 120 + 80 = 400 m. Tanpa sisi D→A hasilnya hanya 320 m.

**19. Bagaimana Shoelace menghitung luas?**

`A = ½ |Σ (xᵢ·yᵢ₊₁ − xᵢ₊₁·yᵢ)|`

| Simbol | Arti | Satuan |
|---|---|---|
| i | Nomor sudut, mulai 0 | - |
| xᵢ, yᵢ | Easting dan northing dikurangi milik sudut pertama | m |
| i + 1 | Sudut berikutnya. Setelah yang terakhir kembali ke 0 | - |
| A | Luas | m² |

```text
total = 0
untuk setiap sudut i:
    j = (i + 1) mod n
    total += x[i]*y[j] - x[j]*y[i]
luas = |total / 2|
```

| Sisi | Hitungan | Suku |
|---|---|---|
| A→B | 0·0 − 120·0 | 0 |
| B→C | 120·80 − 120·0 | 9.600 |
| C→D | 120·80 − 0·80 | 9.600 |
| D→A | 0·0 − 0·80 | 0 |
| | Total 19.200, dibagi 2 | **9.600 m²** |

Koordinat dikurangi sudut pertama supaya komputer tidak mengalikan angka ratusan ribu, yang membuang digit kecil.

**20. Mengapa Shoelace saja tidak cukup?** Urutan A, C, B, D memberi:

| Sisi | Hitungan | Suku |
|---|---|---|
| A→C | 0·80 − 120·0 | 0 |
| C→B | 120·0 − 120·80 | −9.600 |
| B→D | 120·80 − 0·0 | +9.600 |
| D→A | 0·0 − 0·80 | 0 |
| | Total 0 | **0 m²** |

Suku Shoelace bertanda: positif saat berputar berlawanan jarum jam, negatif saat searah. Garis yang menyilang membuat dua segitiga yang berputar ke arah berbeda, sehingga saling mengurangi. Jika kedua bagian tidak sama besar, hasilnya angka yang tampak wajar tetapi salah. Karena itu bentuknya harus diperiksa lebih dulu.

**21. Apa beda akurasi GPS dan ketidakpastian luas?** Akurasi ± 3 m berlaku untuk satu titik. Luas memakai banyak titik, dan salahnya bergantung pada panjang sisi. Contoh kasar: jika setiap sisi petak 120 × 80 m bergeser keluar 3 m, luasnya menjadi 126 × 86 = 10.836 m², atau 13% lebih besar. Aplikasi tidak menghitung ketidakpastian luas, hanya menampilkan bahwa angkanya estimasi. Ada juga selisih datum yang tidak dikoreksi, lihat [ADR-007](decisions/ADR-007-datum.md).

### Salinan dan asal

**22. Apa itu salinan koordinat?** Angka lintang dan bujur ditulis lagi di baris sudut, tidak dibaca dari foto. Penyalinan terjadi saat pin diketuk: `position: photo.position`.

**23. Apa itu asal data (*provenance*)?** Catatan dari mana sebuah nilai datang. Koordinat menjawab "di mana", `source_type` menjawab "bagaimana kita tahu".

**24. Mengapa tidak menyimpan id foto saja?** Saat foto dihapus, letak sudut ikut hilang dan bidangnya rusak. Dengan salinan, id foto hanya keterangan tambahan.

**25. Apa itu foreign key yang boleh kosong?** Kolom yang harus menunjuk baris yang ada, atau tidak menunjuk apa pun. `source_photo_id` boleh NULL karena sudut manual tidak punya foto, dan foto bisa dihapus.

**26. Bagaimana `ON DELETE SET NULL` bekerja?** Saat baris foto dihapus, SQLite mencari semua sudut yang menunjuknya dan mengosongkan kolom itu, dalam transaksi yang sama. Indeks `ix_parcel_vertices_photo` mempercepat pencariannya.

**27. Apa beda `SET NULL` dan `CASCADE`?**

| Aturan | Dipakai di | Alasan |
|---|---|---|
| `CASCADE` | Bidang ke sudut | Sudut tidak punya arti tanpa bidangnya |
| `SET NULL` | Foto ke sudut | Sudut tetap berarti tanpa fotonya |

`CASCADE` pada foto akan mencabut satu sudut, dan mengubah persegi menjadi segitiga tanpa diketahui pengguna.

### Database

**28. Bagaimana pembaruan versi 2 ke 3 bekerja?** Tabel sudut disusun ulang, bukan ditambah kolom:

```sql
CREATE TABLE tmp_for_copy_parcel_vertices (... bentuk baru ...);
INSERT INTO tmp_for_copy_parcel_vertices
  SELECT parcel_id, sequence, latitude, longitude, 'manual', NULL
  FROM parcel_vertices;
DROP TABLE parcel_vertices;
ALTER TABLE tmp_for_copy_parcel_vertices RENAME TO parcel_vertices;
```

SQL di atas disederhanakan. `ALTER TABLE ADD COLUMN` tidak dipakai karena kolom `NOT NULL` baru wajib punya nilai bawaan. Nilai bawaan `manual` akan menetap, dan kode yang lupa mengisi asal akan tercatat sebagai manual tanpa ada yang tahu.

**29. Bagaimana data lama dipertahankan?** Koordinat disalin apa adanya, tabel bidang tidak disentuh, dan semuanya dalam satu transaksi. Setelah menyalin, `PRAGMA foreign_key_check` mencari sudut tanpa bidang. Jika ada, semuanya dibatalkan.

| | `sequence` | `latitude` | `longitude` | `source_type` | `source_photo_id` |
|---|---|---|---|---|---|
| Versi 2 | 0 | −7,701 | 110,35 | - | - |
| Versi 3 | 0 | −7,701 | 110,35 | `manual` | NULL |

**30. Bagaimana bidang dan sudutnya disimpan?**

```mermaid
sequenceDiagram
  participant H as PhotoPolygonPage
  participant N as NewParcel
  participant R as ParcelRepository
  participant D as SQLite
  H->>N: nama dan sudut beserta asalnya
  N->>N: periksa asal, bentuk, dan ukur
  N->>R: save
  R->>D: BEGIN
  R->>D: apakah id bidang sudah ada?
  R->>D: apakah semua foto masih ada?
  R->>D: INSERT parcels, INSERT parcel_vertices
  R->>D: COMMIT
  R-->>H: berhasil
```

Pemeriksaan foto ada di dalam transaksi, sehingga foto tidak bisa dihapus di antara pemeriksaan dan penyimpanan.

**31. Bagaimana bidang bertahan saat foto dihapus?** Hasil nyata dari emulator Android, setelah foto B dihapus:

| `sequence` | `source_type` | `source_photo_id` sebelum | sesudah | `latitude`, `longitude` |
|---|---|---|---|---|
| 0 | photo | …01 | …01 | −7,699264637855227, 110,35028877750227 |
| 1 | photo | …02 | **NULL** | −7,699262479032974, 110,35137648501687 |
| 2 | photo | …03 | …03 | −7,698539121875508, 110,35137504140623 |
| 3 | photo | …04 | …04 | −7,698541280492574, 110,35028733573542 |

Luas 9600,0000000186265 m² dan keliling 400,00000000064028 m sama persis sebelum dan sesudah.

**32. Bagaimana satu foto dipakai beberapa bidang?** Kunci uniknya `(source_photo_id, parcel_id)`. Foto yang sama boleh muncul lagi asalkan bidangnya berbeda, misalnya di sudut yang dipakai bersama dua petak bersebelahan.

**33. Bagaimana Riwayat ikut berubah?** Query dipantau lewat `watch()`. Drift tahu bahwa menghapus foto juga mengubah tabel sudut, jadi Detail bidang ikut diperbarui.

### Gambaran besar

**34. Bagaimana dua cara memakai mesin yang sama?** Keduanya menghasilkan `PolygonDraft`. Mesin hitung hanya menerima koordinat dan tidak mengenal foto, sehingga titik yang sama selalu memberi ukuran yang sama.

**35. Apa dasar untuk Phase 09?** Foto dan bidang sudah punya identitas tetap, aturan hapus, dan `locatePoint` untuk memeriksa letak titik terhadap bidang. Phase 09 menambah tabel `parcel_photos` untuk foto dokumentasi. Hubungan itu berbeda dari asal sudut: satu menjawab "foto apa yang menerangkan bidang ini", yang lain "dari mana sudut ini".

## Daftar periksa di HP fisik

Semuanya **belum dilakukan**.

- [ ] Ambil 4 foto di sudut lahan yang ukurannya diketahui, buat bidang, lalu bandingkan dengan meteran.
- [ ] Kamera Android dan iPhone, waktu jepret, dan pratinjau mendatar.
- [ ] Umur dan akurasi posisi di tempat terbuka dan di dekat bangunan.
- [ ] Memilih pin di luar ruangan, di bawah matahari, dan dengan satu tangan.
- [ ] TalkBack dan VoiceOver sampai bidang tersimpan.
