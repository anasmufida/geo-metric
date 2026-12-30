# Mesin hitung spasial

Dokumen ini menjelaskan kode di `lib/core/geospatial/`: dari koordinat GPS sampai luas, keliling, dan titik berat bidang. Konsep dasarnya ada di [Sistem koordinat](03-coordinate-system.md) dan [Algoritma spasial](07-spatial-algorithms.md).

**Phase 04, 29 Desember 2026**

| Bagian | Status |
|---|---|
| Koordinat, zona, transformasi, ukuran, validasi, letak titik, titik berat | **Completed**, sudah dibandingkan dengan PROJ dan GEOS |
| Dipakai oleh layar | [Gambar Manual](manual-polygon-digitization.md) sejak Phase 05, [Bidang dari titik foto](photo-polygon-digitization.md) sejak Phase 08. Rumusnya tidak berubah |
| Akurasi di lapangan | **Pending Verification** |
| ADR-005, 006, 007, 009, 010 | Belum Accepted, menunggu keputusan Anda |

> Letak objek dan konvergensi memakai mesin ini tanpa mengubah rumus lama, lihat [Estimasi Objek](offset-geotagging.md).

## Bagian A. Gambaran

### Tujuan dan batas

Mesin ini menerima angka dan mengembalikan angka. Tidak ada layar, database, GPS, atau internet di dalamnya, sehingga setiap rumus bisa diuji tanpa HP. Offset objek (ALG-09), titik pengganti untuk QR, dan penautan foto **tidak** termasuk.

```mermaid
flowchart LR
  G["GeographicCoordinate<br/>derajat WGS84"] --> Z["Tm3Zone.forVertices<br/>satu zona"]
  Z --> T["Tm3Transformer<br/>derajat ke meter"]
  T --> C{"SimplePolygon.check"}
  C -->|InvalidPolygon| X["Alasan dan nomor sisi"]
  C -->|ValidPolygon| S["SimplePolygon"]
  S --> K["polygonPerimeter"]
  S --> L["polygonArea"]
  S --> P["polygonCentroid"]
  S --> F["locatePoint<br/>letak foto"]
```

### Susunan kode

| Berkas | Tanggung jawab |
|---|---|
| `models/geographic_coordinate.dart` | Lintang dan bujur dalam derajat |
| `models/projected_coordinate.dart` | Easting dan northing dalam meter, beserta zonanya |
| `models/geospatial_failure.dart` | Alasan masukan ditolak |
| `projection/tm3_zone.dart` | 16 zona, parameternya, dan cara memilih zona |
| `projection/transverse_mercator.dart` | Rumus proyeksi murni |
| `projection/tm3_transformer.dart` | Derajat ke TM-3 dan sebaliknya, untuk satu titik atau satu bidang |
| `measurement/grid_distance.dart` | Jarak |
| `measurement/polygon_perimeter.dart` | Panjang sisi dan keliling |
| `measurement/polygon_area.dart` | Luas dan hektare |
| `geometry/segment.dart` | Arah belok, jarak ke sisi, hubungan dua sisi |
| `geometry/simple_polygon.dart` | Validasi dan bidang yang sudah sah |
| `geometry/point_in_polygon.dart` | Letak titik |
| `geometry/polygon_centroid.dart` | Titik berat |
| `geometry/interior_point.dart` | Titik pengganti yang pasti di dalam, sejak Phase 10. Penjelasannya di [Laporan](report-generation-and-export.md#titik-pengganti-untuk-bidang-cekung) |

`LocationFix.coordinate` mengubah posisi HP menjadi `GeographicCoordinate`. Arahnya dari lokasi ke rumus, sehingga rumus tidak mengenal `geolocator`.

**Aturan dependensi.** Folder ini hanya boleh memakai `dart:math` dan isinya sendiri. Tes arsitektur menolak Flutter, Riverpod, `latlong2`, `dart:io`, dan bagian `core` lain.

### Dua keputusan bentuk kode

**1. Satuan dijaga oleh tipe.** Derajat dan meter punya kelas berbeda, jadi kompilator menolak bila tertukar. `ProjectedCoordinate` selalu membawa zona, karena angka meter tanpa zona tidak punya arti. Nilai yang salah (NaN, tak terhingga, lintang 95) ditolak saat dibuat dan tidak digeser diam-diam.

**2. Hanya bidang sah yang bisa diukur.** `SimplePolygon` tidak punya constructor umum. Satu-satunya jalan adalah `SimplePolygon.check`. Karena luas, keliling, titik berat, dan letak titik meminta `SimplePolygon`, bidang silang tidak mungkin terukur karena lupa diperiksa.

Akibatnya dua alasan penolakan tidak perlu dibuat di validasi:

- *Koordinat tidak sah* sudah ditolak saat koordinat dibuat.
- *Luas nol* tidak mungkin tersisa. Bentuk segaris dan sisi berimpit sudah ditolak, dan bentuk silang yang luasnya nol ditolak sebagai silang.

### Cara memakai

```dart
final projected = Tm3Transformer.projectVertices(corners);
switch (SimplePolygon.check(projected.vertices)) {
  case ValidPolygon(:final polygon):
    final area = polygonArea(polygon);
    final perimeter = polygonPerimeter(polygon);
    final center = Tm3Transformer.unproject(polygonCentroid(polygon));
  case SelfIntersection(:final firstEdge, :final secondEdge):
    // Layar menandai kedua sisi.
  case InvalidPolygon():
    // Layar menulis alasan lain.
}
```

Di Buat Bidang nanti, kode ini dijalankan setiap kali sudut berubah. Mesin hanya memberi alasan dan nomor sisi. Kalimat untuk pengguna ditulis oleh layar.

## Bagian B. Sistem koordinat

### Istilah

| Istilah | Arti |
|---|---|
| Ellipsoid | Bentuk bumi yang sedikit pepat. WGS84: a = 6.378.137 m, 1/f = 298,257223563 |
| Datum | Cara ellipsoid ditempelkan pada bumi |
| CRS | Aturan lengkap membaca angka: datum, satuan, urutan sumbu, dan proyeksi bila ada |
| Koordinat geografis | Lintang dan bujur, dalam derajat |
| Koordinat proyeksi | Easting (ke timur) dan northing (ke utara), dalam meter |
| Urutan sumbu | EPSG:4326 menulis lintang dulu, sedangkan TM-3 menulis X (easting) dulu. Kode memakai parameter bernama supaya tidak tertukar |

### WGS84, DGN95, dan SRGI2013 tidak sama

| Datum | EPSG | Peran |
|---|---|---|
| WGS84 | 4326 | Acuan yang dipakai GPS ponsel |
| DGN95 | 4755 | Datum Indonesia 1995, dasar semua kode TM-3 di EPSG |
| SRGI2013 | 9470 | Acuan nasional sekarang [P-06]. EPSG belum punya TM-3 untuk datum ini |

Ketiganya memakai ukuran ellipsoid WGS84, tetapi letaknya berbeda. Ada dua operasi yang sering dianggap sama:

- **Proyeksi** mengubah cara menulis posisi: derajat menjadi meter. Galatnya hanya pembulatan.
- **Transformasi datum** mengubah acuan. Parameternya hasil pengukuran, sehingga punya ketidakpastian.

| Operasi | EPSG menulis |
|---|---|
| WGS84 ke DGN95 (EPSG:15912) | Pergeseran nol, ketelitian **1 m** [P-04] |
| DGN95 ke SRGI2013 | Tujuh parameter, **bukan** nol, ketelitian 0,2 m [P-68] |

GeoMetric memakai operasi pertama. Pergeseran nol di sini adalah **pilihan EPSG yang ketelitiannya disebutkan**, bukan anggapan bahwa kedua datum identik. Anggapan 1 m itu menggeser seluruh bidang bersama-sama, sehingga pengaruhnya pada luas sangat kecil. Posisi bidang tetap bisa meleset. Hasil GeoMetric tidak boleh ditulis sebagai koordinat SRGI2013. Keputusannya ada di [ADR-007](decisions/ADR-007-datum.md).

### Kenapa bukan UTM atau Web Mercator

| Proyeksi | Lebar zona | Kegunaan | Luas bidang contoh |
|---|---:|---|---:|
| TM-3 | 3° | Pendaftaran tanah [P-01] | 9.597,78 m² |
| UTM | 6° | Peta umum, distorsi di tepi lebih besar | 9.591,15 m² |
| Web Mercator | Seluruh dunia | Gambar peta di layar | 9.836,57 m² |

Web Mercator memperbesar ukuran sesuai lintang. Di 7,7° luasnya sudah lebih besar sekitar 2,5%. Proyeksi itu menjaga bentuk di layar, bukan ukuran tanah.

### Parameter TM-3

Lintang asal 0°, skala 0,9999, false easting 200.000 m, false northing 1.500.000 m. Meridian tengah 94,5° + 3° untuk setiap zona, EPSG 23830 sampai 23845. **Ke-16 zona** dicocokkan dengan data EPSG v12.029 [P-68] dan Pasal 3 PMNA 3/1997 [P-01].

| Zona di Kalimantan Barat | Rentang | Meridian tengah | EPSG |
|---|---|---:|---:|
| 48.2 | 105°–108° | 106,5° | 23834 |
| 49.1 | 108°–111° | 109,5° | 23835 |
| 49.2 | 111°–114° | 112,5° | 23836 |

Perubahan ketiga peraturan itu (Permen ATR/BPN 16/2021 [P-69]) sudah dibaca. Isinya tidak mengubah Pasal 3 dan tidak menyebut TM-3 atau datum. Perubahan pertama dan kedua belum diperiksa.

### Satu zona untuk satu bidang

1. Cari bujur paling barat dan paling timur dari semua sudut.
2. Ambil nilai tengahnya, lalu pilih zona yang memuatnya.
3. Proyeksikan **semua** sudut ke zona itu.

Cara ini tidak memakai titik berat, sehingga tidak berputar: titik berat baru bisa dihitung setelah zona dipilih. Hasilnya juga tidak bergantung urutan sudut.

| Keadaan | Perlakuan |
|---|---|
| Tepat di garis batas | Masuk zona sebelah timur |
| Bidang melintasi batas | Tetap dihitung di satu zona. `crossesBoundary` bernilai true supaya layar bisa memberi tahu |
| Sudut lebih dari 3° dari meridian tengah | Ditolak, `outsideZoneReach` |
| Di luar 93°–141,01° BT atau 13,95° LS–7,79° LU | Ditolak, `outsideIndonesia` |
| Koordinat dari dua zona dihitung bersama | Ditolak, `mixedZones` |

Batas timur 141,01° mengikuti EPSG karena wilayah Papua sedikit melewati 141°. Batas lintang memakai wilayah datum DGN95, bukan batas per zona. Batas per zona di EPSG hanya kira-kira dan tidak memuat beberapa pulau kecil, misalnya Miangas.

Bidang yang melintasi batas **tidak** sama telitinya. Makin jauh dari meridian tengah, makin besar perubahan ukurannya:

| Jarak dari tengah, di khatulistiwa | Skala jarak | Pengaruh pada luas |
|---:|---:|---:|
| 0° | 0,99990 | −0,02% |
| sekitar 0,8° | 1,00000 | 0% |
| 1,5° (tepi zona) | 1,00024 | +0,05% |
| 3° (batas terjauh) | 1,00127 | +0,25% |

## Bagian C. Algoritma

Contoh sintetis di semua bagian memakai A(0,0), B(120,0), C(120,80), D(0,80) dalam meter.

### 1. Transformasi koordinat

| | |
|---|---|
| Masukan | Lintang φ dan bujur dalam derajat, zona |
| Keluaran | Easting E dan northing N dalam meter |
| Salah | Di luar Indonesia, terlalu jauh dari zona |
| Kompleksitas | O(1) per titik |

Bumi pepat tidak bisa langsung digulung ke silinder. Deret Krüger memecahnya menjadi langkah kecil:

1. Ubah derajat menjadi radian, karena `sin` dan `cos` memakai radian.
2. Ganti lintang ellipsoid dengan lintang bola yang setara.
3. Proyeksikan bola ke silinder yang direbahkan pada meridian tengah.
4. Tambahkan empat koreksi kecil karena bumi tidak bulat sempurna.
5. Kalikan skala 0,9999 dan jari-jari rata-rata, lalu geser asalnya.

```text
f  = 1/298,257223563        kepepatan
e  = √(f(2−f))              eksentrisitas
n  = f/(2−f)                kepepatan ketiga
t  = sinh(atanh(sin φ) − e·atanh(e·sin φ))
ξ' = atan2(t, cos Δλ)       η' = atanh(sin Δλ / √(1+t²))
E  = 200000  + 0,9999·A·(η' + Σ αⱼ·cos(2jξ')·sinh(2jη'))
N  = 1500000 + 0,9999·A·(ξ' + Σ αⱼ·sin(2jξ')·cosh(2jη'))
```

Δλ adalah selisih bujur dari meridian tengah, A jari-jari rata-rata, dan αⱼ koefisien deret. Kode langkah 2 dan 3:

```dart
final sine = sin(latitude);
final t = _sinh(_atanh(sine) - _e * _atanh(_e * sine));
final xi = atan2(t, cos(deltaLongitude));
final eta = _atanh(sin(deltaLongitude) / sqrt(1 + t * t));
```

**Arah balik** membuang koreksi, kembali ke bola, lalu mencari lintang ellipsoid dengan perbaikan berulang. Setiap ulangan memperkecil galat sekitar 150 kali, jadi delapan ulangan lebih dari cukup.

**Contoh:** Pontianak (−0,0263, 109,3425) menjadi E 182468,913 dan N 1497092,176. Titik itu 0,16° di barat meridian tengah, jadi easting-nya sedikit di bawah 200.000. Letaknya di selatan khatulistiwa, jadi northing-nya sedikit di bawah 1.500.000.

**Kenapa tidak dikali 111.000?** Panjang satu derajat bujur berubah menurut lintang, dan bumi tidak bulat. Pengali tetap memberi galat yang tidak diketahui besarnya.

**Kenapa tidak memakai proj4dart?**

| | Kode sendiri | proj4dart 3.0.1 |
|---|---|---|
| Selisih terbesar dari PROJ di dalam zona | 0,000000003 m | 0,0000004 m |
| Sampai 3° dari tengah | 0,000000004 m | 0,000016 m |
| Dukungan | TM-3 saja | Banyak proyeksi dan datum |
| Dependensi langsung | Tidak ada | Tambah satu, lisensi MIT |
| Bisa Anda jelaskan | Ya, sekitar 100 baris | Tersembunyi di paket |

Keduanya jauh lebih teliti daripada GPS. Yang dibutuhkan hanya satu proyeksi, jadi kode sendiri dipilih. Risiko salah rumus ditutup dengan pembanding PROJ. Bila nanti perlu proyeksi atau transformasi datum lain, pilihan ini perlu ditinjau lagi.

### 2. Jarak Euclidean

`d = √((E₂−E₁)² + (N₂−N₁)²)`, dalam meter. O(1).

```dart
if (a.zone != b.zone) throw GeospatialFailure.mixedZones;
final east = b.easting - a.easting;
final north = b.northing - a.northing;
return sqrt(east * east + north * north);
```

(0,0) ke (3,4) = √(9+16) = 5 m.

| Jenis jarak | Diukur di |
|---|---|
| Euclidean atau grid | Bidang datar TM-3. **Ini yang dipakai** |
| Haversine | Bola bumi |
| Geodesik | Ellipsoid |
| Permukaan tanah (ground) | Jarak grid dibagi skala, disesuaikan ketinggian |
| Medan (terrain) | Mengikuti naik turunnya lereng, selalu lebih panjang |

Jarak grid 100 m bisa berbeda sampai sekitar 2,4 cm dari jarak di ellipsoid pada tepi zona. Pita ukur di lereng akan menunjukkan angka yang lebih besar.

### 3. Keliling

`P = d₁ + d₂ + … + dₙ`, dengan sisi terakhir kembali ke sudut pertama. O(n).

```dart
for (var i = 0; i < vertices.length; i++)
  gridDistance(vertices[i], vertices[(i + 1) % vertices.length])
```

`%` membuat sudut setelah yang terakhir kembali ke nomor 0. Contoh: 120 + 80 + 120 + 80 = 400 m.

**Bentuk baku** bidang adalah sudut tanpa pengulangan sudut pertama. Bila masukan sudah tertutup (sudut terakhir sama persis dengan yang pertama), sudut itu dibuang satu kali, sehingga sisi penutup tidak dihitung dua kali. Urutan sudut tidak pernah diubah, karena urutan itulah batas bidang.

### 4. Luas Shoelace

`A = ½ · |Σ (Eᵢ·Nᵢ₊₁ − Eᵢ₊₁·Nᵢ)|`, dalam meter persegi. O(n).

Setiap suku adalah dua kali luas segitiga antara titik asal dan satu sisi. Segitiga yang berada di luar bidang bernilai negatif, sehingga saling menghapus.

| Sisi | Hitungan | Suku |
|---|---|---:|
| A→B | 0·0 − 120·0 | 0 |
| B→C | 120·80 − 120·0 | 9.600 |
| C→D | 120·80 − 0·80 | 9.600 |
| D→A | 0·0 − 0·80 | 0 |

Jumlah 19.200, dibagi dua = **9.600 m²** = 0,96 ha. Segitiga (0,0), (120,0), (0,80) = 4.800 m².

```dart
twice +=
    (a.easting - origin.easting) * (b.northing - origin.northing) -
    (b.easting - origin.easting) * (a.northing - origin.northing);
```

**Kenapa dikurangi sudut pertama?** `double` menyimpan sekitar 16 digit. Perkalian 293.768 × 1.498.518 sudah memakai 12 digit di depan koma, sehingga hanya sedikit sisa untuk pecahan. Dua angka sebesar itu lalu dikurangkan dan digit telitinya hilang. Menggeser semua sudut dengan jumlah yang sama tidak mengubah bentuk maupun luasnya, tetapi membuat angkanya kecil.

Tidak ada pembulatan di dalam rumus. Pembulatan hanya dilakukan layar.

**Batasan:** hasilnya **luas grid** di zona yang dipakai. Ini bukan luas legal dan bukan luas permukaan lereng.

### 5. Perpotongan dua sisi

| | |
|---|---|
| Masukan | Sisi a-b dan c-d, toleransi dalam meter |
| Keluaran | `separate`, `crossing`, `touching`, atau `overlapping` |
| Kompleksitas | O(1) |

Dasarnya satu pertanyaan: titik c di kiri atau di kanan garis a-b? Perkalian silang menjawabnya lewat tanda.

```text
orientation(a,b,c) = (b.E−a.E)(c.N−a.N) − (b.N−a.N)(c.E−a.E)
positif = kiri, negatif = kanan, nol = segaris
```

1. Bila ada ujung yang berjarak ≤ 1 mm dari sisi lawan, kedua sisi bertemu. Satu tempat temu berarti `touching`. Dua tempat yang berjauhan berarti `overlapping`.
2. Bila tidak, periksa apakah c dan d berada di sisi berbeda dari a-b, **dan** a dan b di sisi berbeda dari c-d. Keduanya benar berarti `crossing`.

Contoh: B(120,0)–D(0,80) dan A(0,0)–C(120,80) memberi tanda berlawanan di kedua arah, jadi bersilangan di (60,40).

### 6. Validasi bidang

| Urutan | Pemeriksaan | Hasil bila gagal |
|---:|---|---|
| 1 | Minimal tiga sudut setelah sudut penutup dibuang | `InsufficientVertices` |
| 2 | Semua sudut satu zona | `MixedZones` |
| 3 | Sudut berurutan tidak berimpit | `ZeroLengthEdge` |
| 4 | Sudut lain tidak berimpit | `DuplicateVertex` |
| 5 | Tidak semuanya segaris | `CollinearVertices` |
| 6 | Tidak ada sisi yang memotong, berimpit, atau menempel | `SelfIntersection`, `OverlappingEdges`, `SelfTouching` |

```text
untuk setiap sisi i:
  bila sisi i+1 berbalik menelusuri sisi i: OverlappingEdges
  untuk setiap sisi j yang tidak bertetangga dengan i:
    crossing atau overlapping: tolak
    touching: catat, tolak di akhir
```

- **Sisi bertetangga** memang berbagi satu sudut, jadi itu bukan pelanggaran. Yang dilarang adalah berbalik arah di garis yang sama, misalnya (0,0) → (120,0) → (60,0).
- **Titik di tengah sisi lurus** tetap sah dan tidak mengubah luas.
- **Kompleksitas O(n²).** Bidang 100 sudut memerlukan kurang dari 5.000 pasang sisi, sehingga indeks spasial tidak diperlukan.
- **Batasan:** urutan yang salah tetapi tidak bersilangan tidak terdeteksi. Pengguna tetap harus melihat bentuknya.

### 7. Letak titik terhadap bidang

| | |
|---|---|
| Masukan | Titik dan `SimplePolygon` di zona yang sama |
| Keluaran | `inside`, `outside`, atau `boundary` |
| Kompleksitas | O(n) |

Tarik sinar dari titik ke timur, lalu hitung sisi yang dilewati. Ganjil berarti di dalam, genap berarti di luar.

```dart
final isAcross =
    (a.northing > point.northing) != (b.northing > point.northing);
if (!isAcross) continue;
if (isLeft == isRising) isInside = !isInside;
```

- **Sudut dihitung sekali.** Perbandingan `>` membuat ujung bawah sisi ikut dihitung dan ujung atasnya tidak. Sisi mendatar otomatis dilewati.
- **Batas diperiksa lebih dulu**, karena hasil sinar di garis batas bergantung pada pembulatan [P-22].

Contoh: (60,40) `inside`, (130,40) `outside`, (120,40) `boundary`. Titik (60,50) di cekungan bentuk C memberi `outside`.

Foto di batas bidang sengaja **tidak** digabung ke dalam atau luar. Itu aturan bisnis di [ADR-009](decisions/ADR-009-aturan-batas.md). Untuk memilih foto, titik foto diproyeksikan ke `polygon.zone` dengan `Tm3Transformer.project`, lalu diperiksa dengan `locatePoint`.

Sejak Phase 09, `DocumentationScan` memakainya untuk mencari foto dokumentasi. Hitungan manual, contoh bidang cekung, dan alasan tidak memakai bounding box ada di [Tempel ke foto dan foto dokumentasi](photo-management-and-association.md#titik-di-dalam-bidang). Rumus dan toleransinya tidak diubah.

### 8. Titik berat

`Cₑ = Σ (Eᵢ + Eᵢ₊₁)·cᵢ / 6A`, sama untuk northing. cᵢ adalah suku Shoelace dan A luas **bertanda**. O(n).

Setiap segitiga Shoelace punya titik berat sendiri. Rumus ini merata-ratakannya dengan luas sebagai bobot. Tandanya harus tetap ada supaya bagian cekung ikut dikurangi. Karena pembagi dan bobot sama-sama bertanda, arah putaran tidak mengubah hasil.

Persegi panjang contoh: (60, 40). Segitiga (0,0), (120,0), (0,80): (40, 26,67).

| "Pusat" | Kelemahan |
|---|---|
| Rata-rata sudut | Tertarik ke sisi yang sudutnya rapat |
| Tengah kotak pembatas | Tidak melihat bentuk |
| **Titik berat luas** | Bisa di luar bidang cekung |
| Titik di dalam bidang (point on surface) | Selalu di dalam, tetapi letaknya kurang alami |

Bentuk C 5.200 m² punya titik berat (40,77, 50) yang jatuh di cekungannya, seperti donat yang titik beratnya ada di lubang. Karena itu titik berat belum tentu cocok untuk QR atau label. Pilihannya masih terbuka di [ADR-010](decisions/ADR-010-titik-pusat.md).

## Bagian D. Ketelitian

### Toleransi

Tidak ada satu epsilon untuk semua. Setiap toleransi memakai meter dan punya alasan sendiri.

| Toleransi | Nilai | Alasan |
|---|---:|---|
| Dua sudut dianggap satu | 0,01 m | Koordinat enam desimal hanya membedakan sekitar 0,11 m |
| Bidang dianggap segaris | 0,01 m | Sama dengan toleransi sudut |
| Ujung menempel di sisi | 0,001 m | Jutaan kali lebih besar dari pembulatan `double` (sekitar 0,0000000002 m), tetapi tidak terlihat di lapangan |
| Titik di batas | 0,01 m | Usulan ADR-009 |
| Tes proyeksi | 0,000001 m | Digit terakhir angka acuan |

Tidak satu pun berasal dari akurasi GPS. Toleransi geometri menampung pembulatan komputer, sedangkan akurasi GPS menggambarkan ketidakpastian posisi.

### Benar hitungannya, belum tentu benar posisinya

| Istilah | Arti | Besarnya di GeoMetric |
|---|---|---|
| Ketelitian angka (numerical precision) | Pembulatan komputer | Nanometer |
| Resolusi | Perbedaan terkecil yang tercatat | 0,11 m untuk enam desimal |
| Distorsi proyeksi | Perubahan ukuran karena bumi diratakan | Sampai 0,05% luas di dalam zona |
| Ketidakpastian datum | Anggapan WGS84 = DGN95 | 1 m pada posisi |
| Presisi | Kedekatan hasil yang diulang | Belum diuji |
| Akurasi | Kedekatan dengan nilai sebenarnya | Belum diuji. Ponsel di langit terbuka sekitar 4,9 m [P-12] |
| Posisi citra | Pergeseran gambar satelit | Belum diketahui, citra belum aktif |
| Digitasi | Ketelitian jari saat menaruh sudut | Belum diuji |

- Rumus yang benar **tidak** memperbaiki data GPS. TM-3 hanya mengubah cara menuliskannya.
- Angka 9.597,775 m² tidak berarti tanahnya diketahui sampai milimeter persegi.
- Hasil ponsel bukan pengukuran kadastral yang sah. Akurasinya baru bisa disebut setelah uji di HP fisik dengan titik pembanding.

## Bagian E. Pengujian

Baseline 370 tes. Setelah Phase 04 ada **498 tes, semuanya lulus**: 123 tes mesin hitung dan 5 tes arsitektur baru. `flutter analyze` tanpa temuan.

### Pembanding transformasi

PROJ 9.8.1 lewat pyproj 3.8.0, data EPSG v12.029, di lingkungan terpisah. Operasinya EPSG:4326 ke zona melalui EPSG:15912. Toleransi 0,000001 m. Kolom selisih dihitung dari angka enam desimal.

| Masukan (lintang, bujur) | EPSG | PROJ (E, N) | GeoMetric (E, N) | Selisih | Status |
|---|---|---|---|---:|---|
| Pontianak −0,0263, 109,3425 | 23835 | 182468,913089, 1497092,176294 | Sama | 0 | Lulus |
| Singkawang 0,9083, 108,9871 | 23835 | 142916,301141, 1600428,706061 | Sama | 0 | Lulus |
| Ketapang −1,8467, 109,9719 | 23835 | 252499,912513, 1295815,227516 | Sama | 0 | Lulus |
| Meridian tengah −1,25, 109,5 | 23835 | 200000,000000, 1361795,756849 | Sama | 0 | Lulus |
| Dekat batas −0,5, 110,9999 | 23835 | 366964,289749, 1444699,302319 | Sama | 0 | Lulus |
| Batas zona 1,2, 108,0 | 23834 | 366945,348900, 1632721,830491 | Sama | 0 | Lulus |
| Merauke −8,49, 140,8 | 23845 | 343137,451160, 561009,813540 | Sama | 0 | Lulus |

Tes di proyek memuat 30 titik acuan, termasuk satu titik di setiap zona. Arah balik dimulai dari angka PROJ. Bolak-balik dengan kode sendiri tidak dijadikan bukti, karena dua rumus yang sama-sama salah bisa saling menutupi.

### Pembanding acak di luar proyek

| Pembanding | Jumlah | Selisih terbesar |
|---|---:|---|
| Proyeksi, sampai 3° dari tengah, 16 zona | 24.000 titik | 0,000000004 m |
| Arah balik | 24.000 titik | 0,0000000000002° |
| Sah atau tidak, dibanding GEOS 3.14.1 | 6.000 bidang | 5.998 sama |
| Luas, keliling, titik berat | 3.842 bidang sah | 0,000000002 m pada titik berat |
| Letak titik | 3.842 titik | Semua sama |

Dua bidang yang berbeda adalah segitiga setipis jarum, dengan luas di bawah 0,01 m². GEOS menganggapnya sah, sedangkan GeoMetric menolaknya sebagai segaris karena tebalnya kurang dari 1 cm. Itu memang tujuan toleransinya. Skrip pembanding ini tidak disimpan di proyek. Angka acuan yang dipakai tes ada di `test/core/geospatial/reference_values.dart`.

### Sifat yang diuji dengan bentuk acak

Setiap sifat diuji dengan 200 bentuk. Angka awal pengacaknya tetap, sehingga hasilnya bisa diulang.

- Jarak A ke B sama dengan B ke A dan tidak pernah negatif.
- Luas, keliling, dan titik berat tidak bergantung arah putaran, sudut awal, atau letak bidang.
- Ukuran diperbesar k kali membuat keliling k kali dan luas k² kali.
- Letak titik tidak berubah bila titik dan bidang digeser bersama.
- Sah atau tidaknya bidang tidak bergantung sudut awal dan arah.

Contoh angka membuktikan satu kasus. Sifat seperti ini membuktikan bahwa rumusnya tidak bergantung pada hal yang memang tidak boleh berpengaruh.

### Yang ditemukan

1. Satu sudut yang menempel bisa menutupi dua sisi yang berimpit. Validasi sekarang mencari alasan yang lebih berat dulu.
2. Angka harapan untuk bidang di bujur 111° salah di tes. Nilai 9.604,58 m² berasal dari bidang 120 × 80 m, bukan dari empat koordinat contoh yang digeser. PROJ memberi 9.602,189 m² dan itulah yang dipakai. Kodenya tidak diubah, toleransinya dipersempit.

## Bagian F. Belajar dari awal

**1. Kenapa lintang dan bujur tidak langsung masuk Shoelace?** Hasilnya "derajat persegi". Satu derajat lintang sekitar 111 km di mana pun, tetapi satu derajat bujur menyusut menuju kutub. Kedua sumbu punya satuan panjang yang berbeda.

**2. Kenapa zona TM-3 sempit?** Bayangkan meratakan kulit jeruk. Potongan tipis hampir rata, potongan lebar harus sobek. Zona 3° menjaga perubahan skala di bawah 0,03%.

**3. Bagaimana memilih zona?** (109,34 − 93) / 3 = 5,45, dibulatkan ke bawah menjadi 5. Zona nomor 5 dihitung dari nol adalah 49.1.

**4. Dari zona ke luas.** Zona memberi meridian tengah, proyeksi memberi meter, Pythagoras memberi sisi, jumlah sisi memberi keliling, dan Shoelace memberi luas.

**5. Kenapa validasi mendahului luas?** Shoelace selalu memberi angka. Untuk dasi kupu-kupu, dua segitiganya berputar berlawanan sehingga luasnya bisa nol.

**6. Kenapa `0.1 + 0.2` penting di sini?** Komputer menyimpan pecahan dalam biner dengan digit terbatas. Karena itu tes memakai `closeTo` dengan alasan, dan pertanyaan "apakah segaris" dijawab dengan jarak, bukan dengan `== 0`.

**Latihan**

1. Hitung luas (0,0), (4,0), (4,3) dengan tabel Shoelace, lalu balik urutannya.
2. Gambar bentuk C dan perkirakan titik beratnya sebelum melihat jawabannya.
3. Tentukan zona untuk bidang dengan bujur 110,98 sampai 111,10.

<details><summary>Jawaban</summary>

1. 6 m². Arah terbalik memberi luas bertanda −6, tetapi luasnya tetap 6.
2. (40,77, 50), di dalam cekungan.
3. Tengahnya 111,04, jadi zona 49.2, dan `crossesBoundary` bernilai true.

</details>

## Referensi

[P-01], [P-02] sampai [P-08], [P-12], [P-20] sampai [P-24], [P-68], [P-69]. Rincian di [references.md](references.md).
