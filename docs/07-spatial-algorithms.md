# Algoritma spasial

**Stage 07.** Setiap algoritma ditulis dengan 12 bagian yang sama. Kode Dart di sini adalah contoh belajar, bukan bagian aplikasi.

Semua angka contoh dihitung dengan skrip terpisah pada 27 Desember 2026. Kode yang sebenarnya dan hasil tesnya ada di [Mesin hitung spasial](spatial-engine.md). ALG-09 belum dibuat.

## Data latihan

A(0,0), B(120,0), C(120,80), D(0,80) dalam meter. Gambar di kertas, lalu ikuti hitungannya.

| Uji | Luas | Keliling | Pusat |
|---|---:|---:|---|
| A-B-C-D | 9.600 m² = 0,96 ha | 400 m | (60, 40) |
| A-B-C | 4.800 m² | 344,22 m | (80, 26,67) |
| D-C-B-A (arah terbalik) | 9.600 m² (nilai bertanda −9.600) | 400 m | (60, 40) |
| A-B-D-C (silang) | 0 | 528,44 m | Tidak sah |

Baris terakhir penting: rumus luas tetap memberi angka untuk poligon silang. Validasi harus mendahului luas.

## Urutan kerja

```mermaid
flowchart LR
  A["ALG-01<br/>lat/lon ke meter"] --> V["ALG-06 validasi<br/>memakai 02 dan 05"]
  V -->|sah| L["ALG-04 luas"]
  V -->|sah| K["ALG-03 keliling<br/>memakai 02"]
  V -->|sah| C["ALG-08 pusat"]
  V -->|sah| P["ALG-07 foto di dalam"]
  V -->|tidak sah| X["Alasan ditampilkan"]
  O["ALG-09 offset"] --> F["Titik foto"]
  F --> A
```

| ID | Dipakai di | Waktu | Memori |
|---|---|---|---|
| ALG-01 Transformasi | Semua ukuran, tampilan TM-3 | O(n) | O(n) |
| ALG-02 Euclidean | Panjang sisi | O(1) | O(1) |
| ALG-03 Keliling | Panel ukuran | O(n) | O(1) |
| ALG-04 Shoelace | Luas | O(n) | O(1) |
| ALG-05 Segment intersection | Validasi | O(1) per pasang | O(1) |
| ALG-06 Validasi | Tombol Selesai | O(n²) | O(1) |
| ALG-07 Point in polygon | Tautan foto | O(n) per foto | O(1) |
| ALG-08 Centroid | QR, label | O(n) | O(1) |
| ALG-09 Offset | Estimasi Objek | O(1) | O(1) |

**Membaca O(n):** bila sudut dua kali lebih banyak, kerjanya dua kali lebih banyak. O(n²) berarti empat kali lebih banyak. Untuk bidang 100 sudut hanya ada 4.950 pasang sisi, jadi tetap ringan.

---

## ALG-01 Coordinate Transformation

**1. Definisi.** Mengubah lat/lon di ellipsoid menjadi easting/northing di bidang datar, dan sebaliknya.

**2. Tujuan.** Menyediakan angka dalam meter untuk semua algoritma lain.

**3. Permasalahan yang diselesaikan.** GPS memberi derajat, sedangkan Pythagoras dan Shoelace membutuhkan satuan panjang yang sama di kedua sumbu.

**4. Cara kerja.**

1. Ambil selisih bujur terhadap meridian tengah.
2. Ubah lintang ellipsoid menjadi lintang bantu, supaya bumi pepat dapat diperlakukan seperti bola.
3. Proyeksikan bola itu ke silinder rebah.
4. Koreksi dengan deret kecil, kalikan skala 0,9999, lalu geser asal.

```text
t  = sinh(atanh(sin φ) − e·atanh(e·sin φ))
ξ' = atan2(t, cos Δλ)        η' = atanh(sin Δλ / √(1+t²))
E  = 200000  + k₀·A·(η' + Σ αⱼ cos(2jξ') sinh(2jη'))
N  = 1500000 + k₀·A·(ξ' + Σ αⱼ sin(2jξ') cosh(2jη'))
```

φ lintang, Δλ selisih bujur, e eksentrisitas, A jari-jari rata-rata, αⱼ koefisien deret Krüger. Anda perlu paham peran tiap suku, tidak perlu menghafalnya.

**5. Hubungan dengan GeoMetric.** FR-02, laporan, dan baris TM-3 pada kamera. Input `GeoCoordinate` dan zona, output `ProjectedCoordinate` berisi E, N, dan EPSG.

**6. Contoh kasus sederhana.** Titik di Sleman berada 0,85° di timur meridian tengah. Kira-kira 0,85 × 111,3 × cos 7,7° = 93,8 km. Tambah asal semu 200 km, easting-nya sekitar 293,8 km. Perkiraan kasar ini sudah cocok dengan hasil tepat.

**7. Contoh teknis.** (−7,7, 110,35) dengan CM 109,5 menghasilkan E 293767,979 dan N 648518,736.

```text
zone = zoneFor(midLongitude(all vertices))
for v in vertices: result.add(project(v, zone))   // zona sama untuk semua
```

**8. Diagram.** Lihat alur dan pembagian zona di [03-coordinate-system.md](03-coordinate-system.md).

**9. Alternatif pendekatan.** Library proj4dart (usulan), rumus Snyder yang lebih pendek, atau menulis deret Krüger sendiri.

**10. Kelebihan dan kekurangan.** Library sudah diuji banyak orang, tetapi rumusnya tersembunyi. Menulis sendiri mendidik, tetapi risiko salah tanda tinggi. Jalan tengah: pakai library, lalu buktikan hasilnya dengan hitungan terpisah.

**11. Risiko dan keterbatasan.** Di luar 93°–141°, NaN, lintang dan bujur tertukar, dan bidang di batas zona. Skala tidak tepat 1. Ketelitian deret bukan masalah: di bawah 5 nanometer dalam 3.900 km [P-08]. Galat GPS jutaan kali lebih besar.

**12. Kesimpulan pembelajaran.** Rumus proyeksi adalah alat, sedangkan memilih **satu zona yang benar** adalah tanggung jawab Anda.

**Uji dan penerimaan:** empat titik contoh ± 0,01 m, bolak-balik ± 1e-9°, bujur 111° tepat, dan pembanding dari PROJ atau QGIS di ke-16 zona. Sejauh ini baru empat titik di satu zona yang diperiksa.

---

## ALG-02 Euclidean Distance

**1. Definisi.** Jarak lurus antara dua titik pada bidang datar.

**2. Tujuan.** Menghitung panjang satu sisi bidang.

**3. Permasalahan yang diselesaikan.** Sisi bidang jarang sejajar sumbu, sehingga selisih easting atau northing saja tidak cukup.

**4. Cara kerja.** Selisih timur dan utara membentuk segitiga siku-siku. Jaraknya adalah sisi miring: `d = √((E₂−E₁)² + (N₂−N₁)²)`.

**5. Hubungan dengan GeoMetric.** Label sisi 120 m dan 80 m pada sketsa laporan 23.02, serta kolom Sisi pada 23.03.

**6. Contoh kasus sederhana.** Jalan 3 m ke timur dan 4 m ke utara. Jarak lurus dari awal adalah 5 m.

**7. Contoh teknis.** A ke C: √(120² + 80²) = √20800 = 144,22 m, sama dengan label 144 m pada 23.04.

```text
assert a.epsg == b.epsg
return sqrt(dE*dE + dN*dN)
```

**8. Diagram.** Tidak diperlukan. Gambar segitiga siku-siku di kertas.

**9. Alternatif pendekatan.** Haversine memakai bola bumi, geodesik memakai ellipsoid. Keduanya bekerja langsung pada lat/lon.

**10. Kelebihan dan kekurangan.** Sederhana dan konsisten dengan luas TM-3. Kekurangannya, hanya sah bila kedua titik satu zona.

**11. Risiko dan keterbatasan.** Zona berbeda harus menghasilkan galat, bukan angka. Jaraknya mendatar, jadi pita ukur yang mengikuti lereng akan menunjukkan angka lebih panjang.

**12. Kesimpulan pembelajaran.** Pythagoras hanya sah setelah titik berada pada bidang datar yang sama.

**Uji dan penerimaan:** 120, 80, 144,222, hasil simetris, titik sama = 0, zona berbeda ditolak. Selisih ≤ 1e-6 m.

---

## ALG-03 Polygon Perimeter

**1. Definisi.** Jumlah panjang semua sisi, termasuk sisi yang menutup bentuk.

**2. Tujuan.** Mengetahui panjang batas, misalnya untuk memperkirakan pagar.

**3. Permasalahan yang diselesaikan.** Daftar sudut tidak menyebut sisi terakhir. Sisi dari sudut terakhir ke pertama sering terlupa.

**4. Cara kerja.** `P = Σ d(Vᵢ, V₍ᵢ₊₁₎ mod n)`. Operasi `mod` membuat sudut setelah yang terakhir kembali ke sudut pertama.

**5. Hubungan dengan GeoMetric.** Angka Keliling pada panel ukuran, detail bidang, dan laporan.

**6. Contoh kasus sederhana.** Berjalan mengelilingi kebun berarti kembali ke titik awal. Berhenti di patok keempat berarti baru 320 m, bukan 400 m.

**7. Contoh teknis.** 120 + 80 + 120 + 80 = 400.

```text
for i in 0..n-1: sum += dist(v[i], v[(i+1) % n])
```

**8. Diagram.** Tidak diperlukan.

**9. Alternatif pendekatan.** Menyimpan sudut pertama dua kali supaya bentuk selalu tertutup, seperti KML. GeoMetric tidak menyimpannya dua kali agar jumlah sudut tidak membingungkan.

**10. Kelebihan dan kekurangan.** Satu lintasan dan mudah. Kekurangannya, digitasi yang bergerigi memperpanjang keliling walaupun luasnya hampir sama.

**11. Risiko dan keterbatasan.** Untuk dua titik, rumus ini memberi dua kali jarak. New Flow menampilkan "—" sampai ada tiga titik (09.03), sehingga masalah itu tidak muncul di layar.

**12. Kesimpulan pembelajaran.** Bentuk tertutup selalu punya jumlah sisi sama dengan jumlah sudut.

**Uji dan penerimaan:** 400, 344,2221, arah terbalik sama. Jumlah kolom Sisi pada tabel sama dengan keliling sebelum pembulatan.

---

## ALG-04 Shoelace

**1. Definisi.** Rumus luas poligon sederhana dari koordinat sudutnya, dikenal juga sebagai rumus luas surveyor [P-20].

**2. Tujuan.** Menghitung luas bidang dengan bentuk apa pun tanpa memotongnya menjadi segitiga.

**3. Permasalahan yang diselesaikan.** Rumus panjang × lebar hanya berlaku untuk persegi panjang, sedangkan bidang tanah jarang siku.

**4. Cara kerja.** Untuk setiap sisi, kalikan silang koordinatnya: `xᵢ·yᵢ₊₁ − xᵢ₊₁·yᵢ`. Jumlahkan, ambil setengahnya, lalu buang tandanya. Setiap suku adalah dua kali luas segitiga antara sisi itu dan titik asal. Segitiga di luar bidang bernilai negatif dan saling menghapus.

`A = ½ |Σ (xᵢ·yᵢ₊₁ − xᵢ₊₁·yᵢ)|`, hektare = A / 10.000.

**5. Hubungan dengan GeoMetric.** Angka Luas di semua panel ukuran. Hektare di detail bidang.

**6. Contoh kasus sederhana.** Persegi 2 × 2 dengan sudut (0,0)(2,0)(2,2)(0,2): suku 0, 4, 4, 0. Jumlah 8, setengahnya 4.

**7. Contoh teknis.**

| Sisi | Perhitungan | Suku |
|---|---|---:|
| A→B | 0·0 − 120·0 | 0 |
| B→C | 120·80 − 120·0 | 9.600 |
| C→D | 120·80 − 0·80 | 9.600 |
| D→A | 0·0 − 0·80 | 0 |
| | Jumlah 19.200, dibagi 2 | **9.600 m²** |

```dart
double shoelace(List<({double e, double n})> v) {
  final o = v.first;
  var twice = 0.0;
  for (var i = 0; i < v.length; i++) {
    final a = v[i], b = v[(i + 1) % v.length];
    twice += (a.e - o.e) * (b.n - o.n) - (b.e - o.e) * (a.n - o.n);
  }
  return twice.abs() / 2;
}
```

**8. Diagram.** Tabel di atas dapat dibaca menyilang seperti tali sepatu. Itulah asal namanya.

**9. Alternatif pendekatan.** Membagi menjadi segitiga, rumus luas geodesik, atau menghitung sel raster.

**10. Kelebihan dan kekurangan.** Satu lintasan dan dapat diperiksa dengan tangan. Kekurangannya, tidak tahu apakah poligonnya silang.

**11. Risiko dan keterbatasan.** Nilai E dan N ratusan ribu membuat hasil kali sangat besar dan membuang digit kecil. Karena itu asal digeser ke sudut pertama. Rumus dinyatakan untuk poligon sederhana [P-21].

**12. Kesimpulan pembelajaran.** Tanda hasil menunjukkan arah putaran, nilai mutlaknya menunjukkan luas. Keduanya informasi, bukan gangguan.

**Uji dan penerimaan:** 9600, 4800, arah terbalik, bentuk C 5200, digeser ke (293768, 648519) tetap 9600. Selisih relatif ≤ 1e-9 pada data terkontrol.

---

## ALG-05 Segment Intersection

**1. Definisi.** Memeriksa apakah dua potong garis bertemu, dan bagaimana bertemunya.

**2. Tujuan.** Menemukan sisi bidang yang saling memotong.

**3. Permasalahan yang diselesaikan.** Urutan titik yang salah membuat bentuk seperti dasi kupu-kupu. Mata melihatnya langsung, komputer harus menghitungnya.

**4. Cara kerja.** Uji orientasi menjawab: titik c ada di kiri, kanan, atau tepat pada garis a-b?

`orient(a,b,c) = (b−a) × (c−a)`. Positif berarti kiri, negatif kanan, nol segaris.

Dua segmen berpotongan bila ujung segmen kedua berada di dua sisi berbeda dari segmen pertama, **dan** sebaliknya.

**5. Hubungan dengan GeoMetric.** Pesan "Batas bersilangan" pada 09.10.

**6. Contoh kasus sederhana.** Dua orang berdiri di seberang jalan yang berbeda. Garis di antara mereka pasti memotong jalan, asalkan jalannya cukup panjang. Syarat kedua memeriksa "cukup panjang" itu.

**7. Contoh teknis.** B(120,0)–D(0,80) dan C(120,80)–A(0,0): orient(B,D,C) = −9600, orient(B,D,A) = +9600. Tandanya berlawanan, begitu juga arah sebaliknya. Titik potongnya (60,40).

```text
if orient(a,b,c)*orient(a,b,d) < 0 and orient(c,d,a)*orient(c,d,b) < 0: crossing
if any endpoint within tol of other segment: touching/overlap
```

**8. Diagram.**

```mermaid
flowchart TD
  A["Hitung empat orientasi"] --> B{"Kedua pasang<br/>berlawanan tanda?"}
  B -->|Ya| C["Berpotongan"]
  B -->|Tidak| D{"Ada ujung yang<br/>menempel segmen lain?"}
  D -->|Ya| E["Bersentuhan atau tumpang tindih"]
  D -->|Tidak| F["Terpisah"]
```

**9. Alternatif pendekatan.** Menyelesaikan persamaan dua garis. Perlu pembagian, sehingga garis sejajar menjadi kasus khusus.

**10. Kelebihan dan kekurangan.** Uji orientasi tidak memakai pembagian dan mudah dijelaskan. Kekurangannya, tidak langsung memberi titik potong.

**11. Risiko dan keterbatasan.** Pembulatan dapat memberi tanda yang salah saat nilai sebenarnya hampir nol [P-23]. Karena itu toleransi dinyatakan sebagai jarak 0,001 m, bukan sebagai nilai perkalian.

**12. Kesimpulan pembelajaran.** Banyak masalah geometri dapat dipecah menjadi satu pertanyaan kecil: kiri, kanan, atau segaris.

**Uji dan penerimaan:** silang, sejajar, bentuk T, tumpang tindih, terpisah. Hasil sama bila segmen ditukar.

---

## ALG-06 Polygon Validation

**1. Definisi.** Pemeriksaan apakah urutan sudut membentuk poligon sederhana yang boleh disimpan.

**2. Tujuan.** Menjamin setiap luas yang ditampilkan punya arti.

**3. Permasalahan yang diselesaikan.** Shoelace memberi 0 untuk A-B-D-C. Bentuk silang yang tidak simetris bahkan dapat memberi angka yang tampak masuk akal.

**4. Cara kerja.** Dari pemeriksaan termurah ke termahal:

| Urutan | Pemeriksaan | Usulan batas |
|---|---|---|
| 1 | Koordinat berhingga dan dalam rentang | - |
| 2 | Minimal tiga titik | 3 |
| 3 | Titik ganda | Jarak ≤ 0,01 m |
| 4 | Semua segaris | Simpangan ≤ 0,01 m |
| 5 | Sisi berpotongan atau tumpang tindih | 0,001 m |
| 6 | Luas mendekati nol | < 1 m² |

**5. Hubungan dengan GeoMetric.** BR-07, tombol Selesai, 09.10. New Flow belum menggambar keadaan ini untuk Gambar Manual.

**6. Contoh kasus sederhana.** Tiga pasak pada satu garis lurus tidak mengurung tanah apa pun, walaupun jumlahnya sudah tiga.

**7. Contoh teknis.**

| Urutan | Hasil |
|---|---|
| A-B-C-D | Sah |
| A-B-D-C | Silang |
| (0,0)(50,0)(120,0) | Segaris |
| (0,0)(120,0)(60,0)(60,80) | Tumpang tindih |
| (0,0)(60,0)(120,0)(120,80)(0,80) | Sah, titik di tengah sisi lurus boleh |

```dart
sealed class PolygonCheck {}
class ValidPolygon extends PolygonCheck {}
class TooFewPoints extends PolygonCheck {}
class SelfIntersection extends PolygonCheck {
  SelfIntersection(this.sideA, this.sideB);
  final int sideA, sideB;
}
```

Daftar lengkapnya juga memuat titik ganda, segaris, dan luas terlalu kecil. `sealed` membuat layar wajib menangani setiap alasan.

**8. Diagram.**

```mermaid
flowchart LR
  A["Rentang"] --> B["Jumlah"] --> C["Ganda"] --> D["Segaris"] --> E["Potong"] --> F["Luas"] --> G["Sah"]
```

**9. Alternatif pendekatan.** Memperbaiki urutan otomatis dengan sudut terhadap pusat, algoritma sapuan garis untuk ribuan sisi, atau library geometri.

**10. Kelebihan dan kekurangan.** Memeriksa semua pasang mudah dipahami. Kekurangannya O(n²), yang baru terasa pada ribuan sudut.

**11. Risiko dan keterbatasan.** Urutan yang keliru tetapi tidak silang tidak terdeteksi pada bidang cekung, sehingga pengguna tetap harus melihat bentuknya. Dua foto di patok yang sama dapat terpisah beberapa meter karena GPS. Untuk itu beri **peringatan** bila dua sudut lebih dekat daripada akurasinya, jangan ditolak.

**12. Kesimpulan pembelajaran.** Menolak dengan alasan yang jelas lebih berguna daripada memperbaiki diam-diam.

**Uji dan penerimaan:** semua baris tabel, serta 0, 1, dan 2 titik. Tidak ada bidang tidak sah yang dapat disimpan melalui jalur mana pun.

---

## ALG-07 Point in Polygon

**1. Definisi.** Menentukan apakah sebuah titik berada di dalam, di luar, atau tepat di batas poligon.

**2. Tujuan.** Menautkan foto lapangan yang berada di dalam bidang.

**3. Permasalahan yang diselesaikan.** Kotak pembatas tidak cukup. Titik di lekukan bidang berbentuk C berada di dalam kotak tetapi di luar bidang.

**4. Cara kerja.** Tarik garis mendatar dari titik ke kanan, lalu hitung sisi yang dilewati. Ganjil berarti di dalam, genap berarti di luar. Metode ini disebut *ray casting* [P-22].

Untuk sisi dengan `(yᵢ > y) ≠ (yⱼ > y)`, balik status bila `x < (xⱼ−xᵢ)(y−yᵢ)/(yⱼ−yᵢ) + xᵢ`.

**5. Hubungan dengan GeoMetric.** FR-02.6, teks "Foto di dalam batas ikut tersimpan otomatis" pada 13.09, dan jumlah foto pada 17.04.

**6. Contoh kasus sederhana.** Berjalan lurus keluar dari rumah melewati satu pintu berarti Anda tadi di dalam. Melewati dua pintu berarti Anda masuk lalu keluar, jadi tadi di luar.

**7. Contoh teknis.** (60,40) melewati satu sisi → dalam. (130,40) nol → luar. (120,40) → batas. Bentuk C dengan titik (60,50) → luar.

```text
if distanceToAnyEdge(p) <= tol: return boundary
inside = false
for each edge: if crosses(ray, edge): inside = !inside
return inside ? inside : outside
```

**8. Diagram.**

```mermaid
flowchart TD
  P["Titik foto"] --> B{"Dalam kotak pembatas?"}
  B -->|Tidak| O["outside"]
  B -->|Ya| E{"Jarak ke sisi terdekat<br/>dalam toleransi?"}
  E -->|Ya| T["boundary"]
  E -->|Tidak| R{"Jumlah potongan ganjil?"}
  R -->|Ya| I["inside"]
  R -->|Tidak| O
```

**9. Alternatif pendekatan.** *Winding number* menghitung putaran poligon mengelilingi titik. Hasilnya sama untuk poligon sederhana dan lebih tegas untuk poligon silang, yang memang tidak kita izinkan.

**10. Kelebihan dan kekurangan.** Pendek dan cepat. Kekurangannya, titik tepat di batas dapat terbaca dalam atau luar, tergantung pembulatan [P-22].

**11. Risiko dan keterbatasan.** Kelemahan di atas persis menimpa foto patok yang di-snap ke sudut. Karena itu batas diperiksa **lebih dulu** dengan toleransi 0,01 m, dan `boundary` diusulkan dianggap di dalam ([ADR-009](decisions/ADR-009-aturan-batas.md)). Galat GPS tetap tidak diperhitungkan: foto 1 m di luar batas dengan akurasi 3 m bisa saja sebenarnya di dalam.

**12. Kesimpulan pembelajaran.** Algoritma pendek pun butuh aturan bisnis untuk kasus tepinya.

**Uji dan penerimaan:** dalam, luar, sisi, sudut, cekung, dan dua arah putaran. Tiga keadaan dibedakan.

---

## ALG-08 Polygon Centroid

**1. Definisi.** Titik berat luas poligon, seolah bidang dipotong dari karton dan diseimbangkan di ujung pensil.

**2. Tujuan.** Memberi satu titik untuk QR Google Maps dan label.

**3. Permasalahan yang diselesaikan.** Rata-rata sudut tertarik ke arah yang sudutnya rapat. Menambah titik pada satu sisi akan memindahkan "pusat" walaupun bentuknya sama.

**4. Cara kerja.** Rata-ratakan titik tengah tiap segitiga Shoelace, dengan luas bertanda sebagai bobot:

`Cx = Σ(xᵢ+xᵢ₊₁)·cᵢ / 6A`, sama untuk Cy, dengan `cᵢ` suku Shoelace.

**5. Hubungan dengan GeoMetric.** Titik pusat pada 23.02 dan QR 01.

**6. Contoh kasus sederhana.** Persegi panjang 120 × 80 seimbang di tengahnya, (60,40).

**7. Contoh teknis.** A-B-C → (80, 26,67). Koordinat desain empat sudut → −7,700362, 110,350544. Tiga sudut → −7,700241, 110,350725. Keduanya sama dengan teks 23.02 dan 23.04.

```text
cx += (x[i]+x[j])*c;  cy += (y[i]+y[j])*c
return (cx/(6A), cy/(6A))        // A bertanda
```

**8. Diagram.**

```mermaid
flowchart LR
  A["Hitung centroid"] --> B{"Di dalam bidang?"}
  B -->|Ya| C["Pakai centroid"]
  B -->|Tidak| D["Garis mendatar di tengah tinggi,<br/>ambil tengah potongan terpanjang"]
```

**9. Alternatif pendekatan.** Rata-rata sudut, tengah kotak pembatas, atau *point on surface*. PostGIS membedakan keduanya: centroid tidak selalu di dalam, point on surface dijamin di dalam [P-24].

**10. Kelebihan dan kekurangan.** Centroid mudah dijelaskan tetapi bisa di luar. Point on surface selalu di dalam tetapi letaknya kurang intuitif.

**11. Risiko dan keterbatasan.** Bentuk C (5.200 m²) punya centroid (40,77, 50) di luar bidang. Memakai `abs()` pada suku hitungan merusak letak pusat. Pusat juga bukan jalan masuk ke lahan.

**12. Kesimpulan pembelajaran.** "Pusat" punya beberapa arti. Pilih satu, lalu tulis artinya. Usulan ada di [ADR-010](decisions/ADR-010-titik-pusat.md).

**Uji dan penerimaan:** persegi, segitiga, arah terbalik, dan bentuk C memakai titik pengganti. Titik QR selalu di dalam atau di batas.

---

## ALG-09 Offset Measurement

**1. Definisi.** Memperkirakan posisi objek dari posisi HP, arah bidik, tinggi, dan kemiringan.

**2. Tujuan.** Merekam patok yang tidak dapat didatangi, misalnya di seberang saluran.

**3. Permasalahan yang diselesaikan.** GPS hanya tahu posisi HP. Tanpa offset, patok di seberang saluran akan tercatat di tempat pengguna berdiri.

**4. Cara kerja.** Ada segitiga siku-siku: tinggi HP adalah sisi tegak, garis bidik sisi miring, dan jarak di tanah sisi datar.

```text
d     = h / tan θ                      θ = sudut ke bawah dari mendatar
α     = azimut sebenarnya − konvergensi grid
E_t   = E + d·sin α
N_t   = N + d·cos α
```

**5. Hubungan dengan GeoMetric.** FR-01.3, layar 04.01–04.08. Posisi HP dan sasaran disimpan terpisah (BR-03).

**6. Contoh kasus sederhana.** Pada sudut 45°, tangennya 1, jadi jarak sama dengan tinggi HP. Makin mendatar bidikannya, makin jauh sasarannya.

**7. Contoh teknis.**

| Tinggi | Sudut | Jarak | Layar |
|---:|---:|---:|---|
| 1,50 m | 26,6° | 2,995 m | 04.01, 04.05 |
| 1,60 m | 28,1° | 2,997 m | 04.02, 04.06 |

Dari −7,700362, 110,350544, bergeser 3 m ke timur menghasilkan bujur 110,350571. Sama dengan desain.

```text
if sensor unavailable or theta < thetaMin: return invalid(reason)
d = h / tan(theta); if d > dMax: return invalid(tooFar)
p = project(device); t = p + d*(sin a, cos a); return unproject(t)
```

**8. Diagram.** Activity diagram 5.2 ada di [06-business-rules-and-flow.md](06-business-rules-and-flow.md).

**9. Alternatif pendekatan.**

| Metode | Penilaian |
|---|---|
| Trigonometri + geser di TM-3 (usulan) | Mudah dijelaskan, memakai ALG-01 |
| Titik tujuan geodesik | Setara untuk jarak pendek |
| Dua bidikan dari dua tempat | Tidak perlu tinggi HP, tetapi memakai dua azimut |
| Laser rangefinder | Jarak lebih baik, perlu alat tambahan |
| Mendatangi objek | Paling baik bila mungkin |

**10. Kelebihan dan kekurangan.** Tidak perlu alat tambahan. Kekurangannya, empat galat menumpuk: GPS, azimut, sudut, dan tinggi tanah.

**11. Risiko dan keterbatasan.** Sudut dangkal memperbesar galat. Tinggi 1,50 m, sudut meleset 1°:

| Depresi | Jarak | Bila sudut 1° lebih dangkal | Galat |
|---:|---:|---:|---:|
| 26,6° | 3,00 m | 3,13 m | 0,1 m |
| 10° | 8,5 m | 9,5 m | 1,0 m |
| 8,5° | 10,0 m | 11,4 m | 1,4 m |
| 5° | 17,1 m | 21,4 m | 4,3 m |
| 2° | 43,0 m | 85,9 m | 43 m |

Untuk mencapai 100 m, sudutnya 0,86° dan galat 0,5° saja mengubah jarak menjadi 239 m. Panduan "0,1–100 m" pada 04.03 **tidak layak dijadikan batas penerimaan**.

Penelitian memberi gambaran galat yang lebih besar dari contoh itu: pitch beberapa derajat dan azimut 1°–90° [P-14]. Dampaknya:

- Pitch meleset 2° pada 8,5° mengubah 10,0 m menjadi 13,2 m.
- Azimut meleset 10° menggeser sasaran 0,5 m pada jarak 3 m dan 1,7 m pada 10 m.
- Azimut meleset 30° menggeser 1,55 m pada jarak 3 m dan 5,2 m pada 10 m.

Usulan awal depresi minimal 8,5° **mungkin masih terlalu longgar** dan harus diputuskan dari uji perangkat ([ADR-012](decisions/ADR-012-offset.md)).

Model juga menganggap dasar patok setinggi tanah pijakan. Bila patok 0,5 m lebih rendah, jarak sebenarnya 4,0 m sedangkan aplikasi menulis 3,0 m. Aplikasi tidak dapat mendeteksinya.

**12. Kesimpulan pembelajaran.** Rumus yang tepat dengan masukan yang goyah menghasilkan jawaban yang goyah. Karena itu bahan hitung disimpan dan label estimasi selalu tampil.

**Tiga koreksi utara:** sensor diperkirakan membaca utara magnetik. Deklinasi mengubahnya ke utara sebenarnya, misalnya lewat model WMM di `GeomagneticField` [P-16]. Konvergensi mengubahnya ke utara grid.

**Uji dan penerimaan:** empat arah mata angin, 26,6°, 28,1°, 0°, sudut di bawah batas, azimut 0 dan 360 sama. Hitungan ± 0,01 m. Akurasi lapangan dilaporkan terpisah.

---

## Ketidakpastian luas

Layar 16.05 memakai keliling × akurasi = 400 × 3 = 1.200 m². Itu perkiraan kasar yang cenderung besar.

Pendekatan perambatan galat, dengan asumsi galat tiap sudut saling bebas:

```text
σ_A = (σ/2)·√(Σ |Vᵢ₊₁ − Vᵢ₋₁|²)
```

**Mengapa memakai Vᵢ₊₁ − Vᵢ₋₁?** Bila satu sudut bergeser, luas berubah sebesar setengah pergeseran dikali garis yang menghubungkan dua tetangganya. Untuk persegi panjang contoh, garis itu adalah diagonal 144,2 m pada keempat sudut.

| Asumsi | σ luas untuk contoh |
|---|---:|
| 3 m per sumbu | 433 m² (simulasi 100.000 kali: 431 m²) |
| 3 m sebagai radius 68% | 286 m² |

Dalam satu sesi, galat GPS antar sudut biasanya tidak bebas, sehingga angka ini juga bukan kepastian. **Rekomendasi:** pertahankan desain 16.05 dengan label "perkiraan kasar", dan bahas rumus kedua di laporan tugas.

## Evaluasi kode lama

`lib/core/gis/geometry.dart` menghitung di bola bumi: contoh yang sama menghasilkan 9.638,38 m², 0,42% lebih besar dari TM-3. Selisih 41 m² ini bukan galat GPS, melainkan pilihan rumus. Temuan ini hanya bahan belajar, kodenya tidak diubah.

## Referensi

Proyeksi: [P-07], [P-08]. Luas dan pusat: [P-20], [P-21], [P-24]. Titik dalam poligon: [P-22]. Orientasi: [P-23]. Sensor: [P-14], [P-16]. Rincian di [references.md](references.md). Tidak ditemukan standar khusus untuk ALG-09, sehingga ketelitian lapangannya **Pending Validation**.
