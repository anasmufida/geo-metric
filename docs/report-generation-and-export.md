# Laporan, PDF, KMZ, dan kode QR

Dokumen ini menjelaskan bagaimana satu bidang tersimpan berubah menjadi laporan yang bisa dibaca, dicetak, dan dibuka di aplikasi peta lain. Rumus luas, keliling, dan proyeksi dijelaskan di [Mesin hitung spasial](spatial-engine.md), tabelnya di [Database lokal](local-database.md).

**Phase 10, 30 Desember 2026**

| Bagian | Status |
|---|---|
| Laporan di aplikasi, PDF, KMZ, QR lokasi | **Completed**, diuji di emulator Android dan simulator iOS |
| Skema versi 5: akurasi dan waktu foto asal | **Completed** |
| Simpan ke perangkat dan bagikan | **Completed**, diuji sampai lembar berbagi milik sistem terbuka |
| Membuka KMZ di Google Earth, QGIS, atau Kimar | **Pending**, belum ada aplikasinya di perangkat uji |
| HP fisik, cetak kertas, TalkBack, VoiceOver | **Pending** |
| ADR-010 dan ADR-014 | Belum Accepted. Kode memakai keputusan implementasi sementara |

> Sejak Phase 11, laporan membedakan titik manual, foto GPS, dan [estimasi objek](offset-geotagging.md). Akurasi GPS perangkat tidak ditulis sebagai akurasi titik estimasi. Skema sekarang versi 6.

> Foto di bagian Koordinat dan foto bisa ditekan untuk dibuka penuh. Foto yang berkasnya hilang atau rusak tidak bisa.

## Bagian A. Fitur

### Tujuan laporan

Laporan menjawab tiga pertanyaan: seberapa besar bidangnya, di mana sudutnya, dan seberapa jauh angkanya bisa dipercaya. Laporan **bukan** bukti legal. Kalimat "Estimasi HP · Bukan bukti legal batas tanah." ada di layar, di setiap halaman PDF, dan di KMZ.

| Keluaran | Untuk siapa | Isi |
|---|---|---|
| Layar laporan | Pengguna aplikasi | Ringkasan, sketsa, QR, daftar sudut, foto |
| PDF | Pembaca kertas atau dokumen | Sama, ditambah tabel koordinat lengkap |
| KMZ | Aplikasi peta | Batas bidang, titik sudut, foto |
| Kode QR | Kamera HP lain | Tautan Google Maps ke satu titik di dalam bidang |

### Alur pengguna

```mermaid
stateDiagram-v2
  [*] --> Detail
  Detail --> Laporan: Lihat laporan
  Laporan --> KoordinatFoto: Koordinat dan foto
  KoordinatFoto --> Memilih: Ekspor dan Bagikan
  Detail --> Memilih: Ekspor dan Bagikan
  Memilih --> Membuat: pilih format
  Membuat --> Memilih: Batalkan
  Membuat --> Gagal
  Gagal --> Membuat: Coba lagi
  Membuat --> Siap
  Siap --> Siap: simpan atau bagikan
  Siap --> [*]: Tutup
```

Membuka laporan tidak pernah membuat berkas, dan selesai membuat berkas tidak pernah langsung membagikannya.

### Pemetaan Figma

| Node | Layar | Kode | Perbedaan |
|---|---|---|---|
| `28:53824` | Laporan 1 | `ReportPage` | Sketsa TM-3 menggantikan citra peta. Hanya satu QR |
| `28:53908` | Laporan 2 | `ReportPage` bagian kedua | - |
| `28:54171` | Catatan teknis | `TechnicalNotesPage` | - |
| `28:54969` | Ekspor & Bagikan | `ExportSheet` | Ditambah pilihan foto |
| `28:55026`, `28:55073`, `28:55120` | Siap dibagikan | `ExportSheet` | - |
| `28:55219` | Lembar berbagi | Milik Android dan iOS | Tampilannya tidak dibuat sendiri |

Layar memuat, gagal, kemajuan, dan batal tidak ada di desain. Semuanya memakai komponen yang sudah ada.

## Bagian B. Rancangan kode

### Arsitektur

```mermaid
flowchart TD
  P["ReportPage, ExportSheet"] --> C["ExportController"]
  C --> K["ReportRepository<br/>kontrak"]
  L["LocalReportRepository"] -.-> K
  L --> R1["ParcelRepository"]
  L --> R2["PhotoRepository"]
  L --> Z["PhotoResizer"]
  L --> S["ExportStorage"]
  L --> I["Isolate:<br/>PDF, KMZ, QR"]
  C --> H["FileHandoff:<br/>simpan, bagikan"]
```

| Aturan | Penjaga |
|---|---|
| `report` boleh memakai `geotag` dan `parcel`, sebaliknya tidak | `dependency_test.dart` |
| `pdf`, `qr`, `archive`, `xml` hanya di `features/report/data` | `dependency_test.dart` |
| `share_plus` hanya di `core/platform/file_handoff` | `dependency_test.dart` |

`parcel` tidak mengenal `report`. Tombol di Detail hanya memanggil fungsi yang dirangkai di `app/app_shell.dart`.

### Pengumpulan data

`ParcelRepository.read(id)` membaca bidang, sudut, dan foto dokumentasi dalam **satu transaksi baca**. Tanpa itu, foto bisa dilepas di antara dua query dan laporan berisi campuran dua keadaan. Jumlah query tetap berapa pun jumlah fotonya.

### Laporan yang dibekukan

`ReportSnapshot` disusun sekali, lalu tidak bisa diubah. Layar, PDF, KMZ, dan QR hanya membaca objek ini.

```mermaid
flowchart LR
  DB["SQLite<br/>satu transaksi"] --> V["Periksa versi rumus,<br/>bentuk, dan ukuran"]
  V --> SN["ReportSnapshot"]
  SN --> UI["Pratinjau"]
  SN --> PDF
  SN --> KMZ
  SN --> QR
```

| Perubahan setelah laporan dibuka | Akibat |
|---|---|
| Nama diganti, foto dilepas, bidang dihapus | Berkas tetap memakai isi yang dilihat pengguna |
| Berkas foto hilang | Ditandai "Berkas foto tidak ada", bukan disembunyikan |
| Laporan dibuka lagi | Dibaca ulang dari database |

Data yang tidak bisa dipercaya ditolak, tidak diperbaiki diam-diam:

| Keadaan | Hasil |
|---|---|
| Bidang tidak ada | Pesan dan tombol Kembali |
| Versi rumus lain | Ditolak, tidak dihitung ulang |
| Bentuk bersilangan atau kurang dari tiga sudut | Ditolak |
| Ukuran tersimpan tidak cocok dengan batasnya | Ditolak |

### Empat jenis data yang sering tertukar

| Data | Contoh kolom | Berubah kalau foto dihapus? |
|---|---|---|
| Rujukan asal | `source_photo_id` | Ya, menjadi kosong |
| Keterangan asal (historis) | `source_accuracy_m`, `source_captured_at` | Tidak |
| Salinan koordinat | `latitude`, `longitude` | Tidak |
| Salinan ukuran | `area_m2`, `perimeter_m` | Tidak |

### Database versi 5

Versi 4 hanya menyimpan rujukan foto. Begitu fotonya dihapus, laporan tidak lagi tahu akurasinya. Versi 5 menyalin akurasi dan waktu foto ke sudutnya.

| Keadaan sudut | Akurasi | Tampil sebagai |
|---|---|---|
| Ditandai di peta | NULL, dipaksa oleh aturan tabel | "Manual" atau "-" |
| Dari foto | Disalin saat ditempel | "± 3,1 m" |
| Dari foto lama yang sudah dihapus sebelum versi 5 | NULL | "Tidak diketahui" |

Yang tidak diketahui tidak pernah ditulis 0, karena 0 berarti sempurna.

```mermaid
flowchart LR
  A["parcel_vertices v4"] --> B{"Foto asal ada dan<br/>koordinatnya persis sama?"}
  B -->|Ya| C["Salin akurasi dan waktu"]
  B -->|Tidak| D["Biarkan NULL"]
  C --> E["foreign_key_check"]
  D --> E
  E -->|Bersih| F["Versi 5"]
  E -->|Rusak| G["Batal, tetap versi 4"]
```

Kesamaan koordinat dipakai sebagai bukti. Sudut yang sudah digeser bukan lagi milik foto itu, jadi akurasinya tidak diisi.

### Aturan edit

| Tindakan | Koordinat | Asal, akurasi, waktu |
|---|---|---|
| Tempel ke foto | Disalin dari foto | Disalin bersamaan |
| Geser atau ketik | Berubah | Kembali menjadi manual |
| Urungkan | Kembali | Kembali bersamaan |

Kolom Edit posisi menampilkan enam desimal, tetapi kolom yang tidak disentuh tetap memakai angka lengkap. Kalau pengguna mengetik ulang satu kolom, yang dipakai adalah ketikannya.

## Bagian C. Perhitungan

Setiap rumus memakai contoh yang sama: A(0,0), B(120,0), C(120,80), D(0,80), dalam meter.

### Koordinat, presisi, dan pembulatan

Letak disimpan sebagai WGS84 (derajat), dan dihitung di TM-3 (meter). Zona yang dipakai adalah zona yang tersimpan, bukan hasil memilih ulang.

| Tempat | Desimal | Alasan |
|---|---|---|
| Database dan KML | Lengkap | Tidak ada yang hilang |
| Tabel PDF dan tautan QR | 7 | Sekitar 1 cm |
| Layar | 6 | Sekitar 11 cm, sudah di bawah galat GPS |
| Sisi di tabel PDF | 0,01 m | Tetap terbaca |

Pembulatan hanya terjadi saat menulis teks. Banyaknya desimal **bukan** tanda akurasi.

### Panjang sisi dan keliling

| Hal | Isi |
|---|---|
| Tujuan | Jarak setiap sudut ke sudut berikutnya |
| Input | Daftar sudut TM-3, satuan meter |
| Output | Satu jarak per sudut, dan jumlahnya |
| Rumus | `d = √((E₂ − E₁)² + (N₂ − N₁)²)`, keliling `P = Σ d` |
| Simbol | `E` timur, `N` utara, `d` sisi, `P` keliling |
| Kode | `sideLengths` di `polygon_perimeter.dart` |
| Kompleksitas | O(n) |
| Batas | Jarak di grid, bukan jarak miring di tanah |

```text
untuk setiap i dari 0 sampai n-1
  j = (i + 1) mod n        // sudut terakhir kembali ke sudut pertama
  sisi[i] = jarak(titik[i], titik[j])
```

Contoh: 120, 80, 120, 80. Jumlahnya 400 m.

### Luas dengan shoelace

`A = ½ |Σ (Eᵢ Nⱼ − Eⱼ Nᵢ)|`

Contoh: jumlahnya 19.200, setengahnya **9.600 m²** = 0,96 ha. Tanda jumlahnya menunjukkan arah urutan: positif berarti berlawanan arah jarum jam. Penjelasan lengkap ada di [Mesin hitung spasial](spatial-engine.md).

### Memeriksa ukuran yang tersimpan

Laporan menghitung ulang luas dan keliling **hanya untuk membandingkan**. Angka yang ditampilkan selalu angka tersimpan.

| Yang diperiksa | Batas selisih | Asalnya |
|---|---|---|
| Keliling | 0,001 m | Jauh di atas pembulatan komputer, jauh di bawah galat GPS |
| Luas | keliling × 0,001 m | Batas yang bergeser sejauh `t` mengubah luas kira-kira `P × t` |

Untuk contoh, batas luasnya 400 × 0,001 = 0,4 m². Selisih yang lebih besar berarti datanya tidak cocok, sehingga laporan ditolak.

### Titik pusat, titik navigasi, dan yang bukan keduanya

| Titik | Arti | Bisa di luar bidang? |
|---|---|---|
| Titik berat luas (centroid) | Titik keseimbangan bentuk | Ya, pada bidang cekung |
| Titik navigasi | Yang dipakai QR. Sama dengan centroid jika centroid di dalam | Tidak |
| Tengah kotak pembatas | Tengah dari nilai terkecil dan terbesar | Ya. Tidak dipakai |
| Rata-rata sudut | Condong ke sisi yang sudutnya rapat | Ya. Tidak dipakai |

Contoh: centroid persegi panjang di (60, 40).

Uji di dalam bidang memakai *ray casting*: tarik garis mendatar dari titik, lalu hitung berapa sisi yang dipotong. Ganjil berarti di dalam. Lihat [Titik di dalam bidang](photo-management-and-association.md#titik-di-dalam-bidang).

### Titik pengganti untuk bidang cekung

| Hal | Isi |
|---|---|
| Tujuan | Titik yang pasti di dalam, dan selalu sama untuk bidang yang sama |
| Input | Poligon sederhana di TM-3 |
| Output | Satu titik TM-3 |
| Kode | `interiorPoint` di `interior_point.dart` |
| Kompleksitas | O(n²) untuk n sudut. Hanya dijalankan bila centroid di luar |
| Gagal bila | Tidak ada untuk poligon sah, karena luasnya lebih dari nol |

```text
urutkan semua nilai utara yang berbeda
untuk setiap dua nilai yang bersebelahan
  tinggi = selisihnya
  garis  = tepat di tengahnya           // tidak pernah mengenai sudut
  potong = semua perpotongan garis dengan sisi, urut dari barat
  untuk setiap pasangan (potong[0],potong[1]), (potong[2],potong[3]), …
    lebar = jarak pasangan
    lega  = min(lebar, tinggi)
    simpan tengah pasangan bila lega terbesar
```

Contoh huruf U selebar 90 m, alasnya setinggi 10 m, dan dua kakinya selebar 20 m setinggi 80 m. Centroidnya (45, 40,1), jatuh di celah tengah, di luar bidang. Ruang yang ada adalah alas 90 × 10 dengan `lega` 10, dan kaki 20 × 80 dengan `lega` 20. Kaki barat dipilih, yaitu (10, 50).

Kalau dua ruang hampir sama lega, selisih pembulatan yang sangat kecil bisa menentukan pilihannya. Hasilnya tetap selalu sama untuk data tersimpan yang sama, dan selalu di dalam.

Titik ini bukan jalan masuk dan bukan titik berat. Pustaka lain, seperti PostGIS `ST_PointOnSurface`, menjanjikan hal yang sama, tetapi titiknya bisa berbeda.

### Sketsa

`SketchLayout` menghitung letak gambar, dan dipakai oleh layar **dan** PDF, sehingga keduanya tidak mungkin berbeda.

```text
skala = min(lebar tersedia / rentang timur, tinggi tersedia / rentang utara)
x = kiri  + (E − E_min) × skala
y = bawah − (N − N_min) × skala     // sumbu y layar mengarah ke bawah
```

| Hal | Keputusan |
|---|---|
| Perbandingan sisi | Satu skala untuk dua sumbu, jadi bentuk tidak gepeng |
| Koordinat besar | `E_min` dikurangkan dulu, supaya digit kecil tidak hilang |
| Tulisan bertumpuk | Nomor dan panjang sisi yang tidak muat dilewati. Semuanya tetap ada di tabel |
| Skala | Garis skala bernilai 1, 2, atau 5 × 10ⁿ. Tidak ada tulisan "1:500", karena ukuran cetak bisa berubah |
| Panah utara | **Utara grid**, bukan utara sebenarnya. Selisihnya, konvergensi meridian, kecil di dalam satu zona TM-3 |

### Mengapa tidak ada peta dasar

Laporan harus bisa dibuat tanpa internet, dan aturan server ubin OpenStreetMap melarang pengambilan massal untuk dipakai offline. Mencetak peta juga wajib mencantumkan kredit. Karena itu laporan hanya memakai sketsa buatan sendiri, dan tidak butuh atribusi peta.

## Bagian D. Berkas

### PDF

```mermaid
flowchart LR
  SN["ReportSnapshot"] --> H1["Halaman 1:<br/>ringkasan, sketsa, QR"]
  SN --> T["Tabel sudut"]
  IMG["Foto 1.280 px"] --> F["Foto dokumentasi"]
  T --> F --> N["Catatan"]
  FONT["Poppins"] --> H1
```

| Hal | Cara |
|---|---|
| Ukuran | A4 tegak |
| Huruf | Poppins ditanam di berkas, jadi m², °, dan ± terbaca tanpa internet |
| Huruf yang tidak ada di Poppins, misalnya emoji | Ditulis "?", dan laporan menyebutkannya |
| Teks | Teks asli yang bisa dicari dan disalin, bukan gambar |
| Tabel panjang | Judul kolom diulang, satu baris tidak pernah terpotong |
| Foto | Dua per baris, perbandingan sisi tetap, keterangan tidak terpisah dari gambarnya |
| Kaki halaman | Peringatan dan "Halaman x dari y" |

Foto dikecilkan **satu per satu** ke sisi terpanjang 1.280 piksel dengan mutu JPEG 80. Memori tidak pernah menampung semua foto dalam ukuran penuh. Berkas asli tidak pernah ditulis. Foto yang tersimpan sudah memuat cap koordinat, jadi cap itu tidak digambar dua kali.

### Kode QR

Isinya satu tautan resmi Google Maps, lintang dulu:

```text
https://www.google.com/maps/search/?api=1&query=-7.6989019%2C110.3508319
```

| Hal | Nilai |
|---|---|
| Koma | Ditulis `%2C`, sesuai panduan Google Maps URLs |
| Koreksi kesalahan | M, tetap terbaca saat sekitar 15% rusak |
| Kapasitas pada M | 2.331 bita. Lebih dari itu ditolak, tidak dipotong |
| Tepi putih | 4 kotak |
| Dibuat di | HP, tanpa layanan luar |

Pemindai membuka google.com, jadi Google mengetahui titik yang dibuka. Membuat kodenya sendiri tidak mengirim apa pun.

**QR untuk Kimar tidak dibuat.** Format yang diterimanya tidak ditemukan di sumber mana pun, dan mengarang format berarti memberi kode yang mungkin tidak terbaca. Batas lengkap dikirim lewat KMZ.

### KML

KML adalah XML untuk menggambarkan letak di bumi.

| Aturan | Cara di kode |
|---|---|
| Koordinat WGS84 dengan urutan **bujur, lintang** | `_pair`. Kebalikan dari urutan di layar |
| `LinearRing` ditutup | Sudut pertama ditulis lagi di akhir |
| Batas luar berlawanan arah jarum jam | `kmlRing` membalik **salinannya**. Sudut 1 tetap awal, dan nomor sudut tidak berubah |
| Tanpa ketinggian | `clampToGround` |
| Nama dengan `<`, `&`, atau `]]>` | Dilolosikan oleh pembuat XML. Huruf kendali dibuang |
| Ukuran dan zona | `ExtendedData`, angka lengkap |

```xml
<LinearRing><coordinates>
110.3502888,-7.6992646 110.3513765,-7.6992625 … 110.3502888,-7.6992646
</coordinates></LinearRing>
```

### KMZ

KMZ adalah ZIP berisi KML dan gambarnya:

```text
Kebun Sleman 2026-12-30.kmz
├── doc.kml
└── files/
    ├── photo_001.jpg
    └── photo_002.jpg
```

```mermaid
flowchart LR
  SN["ReportSnapshot"] --> K["doc.kml"]
  IMG["Foto kecil"] --> G["files/photo_NNN.jpg"]
  K --> Z["ZIP"]
  G --> Z
  Z --> C{"Baca ulang:<br/>CRC, XML, nama,<br/>rujukan, jumlah sudut"}
  C -->|Cocok| O["Diserahkan"]
  C -->|Tidak| X["Gagal"]
```

Rujukan gambar relatif (`files/photo_001.jpg`), jadi tetap benar di komputer mana pun. Nama gambar dibuat aplikasi, sehingga nama titik foto seperti `../../x` tidak pernah menjadi lokasi berkas.

### Nama berkas

"Nama bidang tanggal", misalnya `Kebun Sleman 2026-12-30.pdf`. Garis miring, titik dua, huruf kendali, dan titik di ujung dibuang. Nama paling panjang 50 huruf, dan nama kosong menjadi "Bidang".

## Bagian E. Ekspor dan berbagi

### Siklus ekspor

```mermaid
sequenceDiagram
  participant U as Pengguna
  participant C as ExportController
  participant R as LocalReportRepository
  participant I as Isolate
  participant S as ExportStorage
  U->>C: pilih format
  C->>R: export(snapshot)
  R->>R: kecilkan foto satu per satu
  R->>I: susun PDF dan KMZ
  I-->>R: isi berkas
  R->>S: tulis ke folder sementara
  S->>S: ganti nama folder
  S-->>C: lokasi berkas
  C-->>U: Siap dibagikan
```

Berkas disusun di *isolate*, yaitu jalur kerja terpisah, sehingga layar tidak macet. Isolate bisa dihentikan kapan saja, dan itulah cara tombol Batalkan bekerja.

### Semua atau tidak sama sekali

Berkas ditulis ke `staging-…`, lalu foldernya diganti nama dalam satu langkah. PDF tanpa KMZ-nya tidak pernah muncul.

```mermaid
flowchart TD
  G["Gangguan"] --> A["Batal"] --> A1["Isolate dihentikan,<br/>berkas dibuang"]
  G --> B["Penyimpanan penuh"] --> B1["Folder sementara dihapus,<br/>Coba lagi"]
  G --> D["Aplikasi mati"] --> D1["Sisa dibersihkan<br/>pada ekspor setelah satu hari"]
  G --> E["Foto hilang atau rusak"] --> E1["Ditandai,<br/>ekspor tetap selesai"]
```

| Kejadian | Perilaku |
|---|---|
| Ketukan ganda | Satu ekspor. Selama bekerja, sentuhan di luar sheet diabaikan |
| Aplikasi mati saat bekerja | Harus diekspor ulang. Bidang dan foto tidak tersentuh |
| Ekspor yang sama diulang | Folder baru, yang lama tidak tertimpa |

### Penyimpanan sementara

Berkas berada di folder cache aplikasi, `exports/`. Paket yang lebih lama dari satu hari dihapus saat ekspor berikutnya. Berkas tidak langsung dihapus setelah dibagikan, karena aplikasi penerima mungkin masih membacanya. Pembersihan hanya menyentuh `exports/`, tidak pernah foto asli atau berkas yang sudah disimpan pengguna.

### Menyimpan dan membagikan

```mermaid
flowchart LR
  S["Siap dibagikan"] --> B["Bagikan"] --> B1["Lembar berbagi sistem"]
  S --> D["Simpan ke perangkat"]
  D --> D1["Android:<br/>ACTION_CREATE_DOCUMENT"]
  D --> D2["iOS:<br/>UIDocumentPicker"]
```

Pengguna memilih sendiri tempatnya, jadi aplikasi **tidak meminta izin penyimpanan apa pun**. Lembar berbagi hanya memberi tahu bahwa berkas diserahkan. Karena itu aplikasi tidak pernah menulis "terkirim".

### Privasi

| Hal | Keadaan |
|---|---|
| Isi berkas | Koordinat, batas, ukuran, nama bidang, dan foto. Diberitahukan sebelum ekspor |
| Foto | Bisa tidak disertakan. Berkasnya menyebutkan jumlah yang tidak ikut |
| Yang tidak ikut | Identitas internal, nama berkas asli, dan lokasi folder |
| Log | Tidak memuat koordinat, foto, atau lokasi berkas |
| Enkripsi | **Tidak ada.** Siapa pun yang menerima berkas bisa membacanya |
| Cadangan Google dan iCloud | Belum diputuskan. Pengaturan bawaan sistem tidak diubah |

## Bagian F. Teknologi

| Paket | Versi | Lisensi | Tugas | Yang ditolak |
|---|---|---|---|---|
| `pdf` | 3.14.0 | Apache-2.0 | Menyusun PDF | `printing`: tidak ada kebutuhan mencetak langsung |
| `qr` | 3.0.3 | BSD-3 | Menyusun kotak QR | `qr_flutter`: hanya untuk widget, PDF juga membutuhkannya |
| `archive` | 4.8.3 | MIT | ZIP | - |
| `xml` | 7.1.0 | MIT | Menulis dan memeriksa KML | Merangkai teks sendiri: rawan salah pada `&` dan `<` |
| `share_plus` | 13.3.1 | BSD-3 | Lembar berbagi | Paket penyimpan berkas: cukup sedikit kode Kotlin dan Swift |

`archive` dan `xml` sebelumnya sudah ikut secara tidak langsung. Tidak ada paket yang meminta internet atau izin baru.

## Bagian G. Pengujian

| Yang diuji | Cara | Hasil |
|---|---|---|
| Tes otomatis | 1.054 tes, seluruh proyek | Lulus, 0 gagal, 0 dilewati |
| PDF | Dibuka dengan PDFKit, lalu halamannya dilihat | 4, 100, dan 1.000 titik; 0, 6, dan 11 foto; nama panjang; bidang cekung |
| KMZ | `unzip -t`, `xmllint`, dan pembaca Python terpisah | Lulus |
| QR | Dibaca dari gambar halaman PDF oleh Core Image dan Vision | Isinya sama dengan tautannya |
| Android, emulator | Versi 4 ke 5, ekspor, simpan, bagikan, offline, batal, tutup paksa, penyimpanan penuh | Lulus |
| iOS, simulator | Versi 4 ke 5, ekspor, simpan, bagikan | Lulus |

Versi 4 ke 5 di kedua perangkat: seluruh kolom lama dibandingkan sebelum dan sesudah, dan hasilnya identik.

Satu kesalahan ditemukan di emulator dan sudah diperbaiki. Setelah format dipilih, sheet mengecil. Ketukan kedua jatuh di luar sheet dan membatalkan ekspor.

### Performa

Diukur di Mac dengan kode debug, jadi hanya untuk melihat pola.

| Titik | Foto | Menyusun laporan | PDF | KMZ |
|---|---|---|---|---|
| 4 | 0 | 0,1 ms | 29 ms, 18 KB | 6 ms, 1 KB |
| 100 | 0 | 3 ms | 69 ms, 42 KB | 35 ms, 7 KB |
| 1.000 | 0 | 28 ms | 647 ms, 245 KB | 100 ms, 68 KB |
| 4 | 50 | 0,1 ms | 20 ms, 1,1 MB | 7 ms, 1,1 MB |

Fotonya gambar polos sekitar 22 KB. Foto asli lebih besar, jadi berkasnya juga lebih besar. Mengecilkan satu foto 1920 × 2560 butuh sekitar 100 ms. Di emulator, 1.000 titik untuk PDF dan KMZ selesai sekitar 3,3 detik. HP fisik belum diukur.

## Bagian H. Belajar dari kode

1. **Mengapa laporan dibekukan?** Supaya PDF, KMZ, QR, dan layar tidak mungkin berisi angka yang berbeda.
2. **Mengapa tidak menghitung ulang luas lalu memakai hasilnya?** Angka tersimpan adalah catatan. Menggantinya diam-diam membuat dua laporan bidang yang sama berbeda.
3. **Mengapa akurasi disalin ke sudut?** Supaya asal-usulnya tetap diketahui setelah fotonya dihapus.
4. **Mengapa akurasi kosong tidak ditulis 0?** Nol berarti tanpa galat. Kosong berarti tidak tahu.
5. **Mengapa rata-rata akurasi kadang tidak tampil?** Kalau satu saja tidak diketahui, rata-ratanya tidak mewakili semua titik.
6. **Apakah akurasi 3 m berarti luasnya tepat dalam 3 m²?** Tidak. Itu radius letak HP, bukan galat luas dan bukan letak patok.
7. **Mengapa QR tidak memuat batas?** Seratus sudut sudah hampir memenuhi satu kode dan sulit dipindai dari kertas.
8. **Mengapa KML menulis bujur dulu?** Itu aturan standarnya. Tertukar berarti bidang pindah ke tempat lain di bumi.
9. **Mengapa sketsa layar dan PDF sama?** Keduanya memakai `SketchLayout`.
10. **Mengapa tidak ada tulisan skala 1:500?** Printer bisa mengubah ukuran halaman. Garis skala ikut berubah, tulisan tidak.

## Keterbatasan

- KMZ belum dibuka di Google Earth, QGIS, atau Kimar.
- Emoji dan huruf di luar Poppins menjadi "?" di PDF. Di KMZ tetap utuh.
- Ekspor berhenti kalau sistem mematikan aplikasi.
- Tidak ada riwayat ekspor, kata sandi PDF, atau GeoJSON.
- Di Detail, penanda bidang dengan ratusan titik bertumpuk di peta. Sketsa laporan tidak mengalaminya.

## Daftar periksa di HP fisik

1. Ekspor bidang dengan foto kamera asli, catat waktu dan ukuran berkas.
2. Buka KMZ di Google Earth, cocokkan letak dan urutan sudut.
3. Cetak PDF di A4, lalu pindai QR dari kertas.
4. Kirim berkas ke satu aplikasi lain, lalu buka di penerima.
5. Ulangi dengan TalkBack dan VoiceOver.

## Referensi

- Google, [Maps URLs](https://developers.google.com/maps/documentation/urls/get-started)
- Google, [KML Reference](https://developers.google.com/kml/documentation/kmlreference) dan [KMZ Files](https://developers.google.com/kml/documentation/kmzarchives)
- OpenStreetMap Foundation, [Tile Usage Policy](https://operations.osmfoundation.org/policies/tiles/) dan [Attribution Guidelines](https://osmfoundation.org/wiki/Licence/Attribution_Guidelines)
- Rumus dan sumbernya: [Mesin hitung spasial](spatial-engine.md) dan [referensi](references.md)
