# Estimasi Objek

Dokumen ini menjelaskan cara letak suatu objek diperkirakan dari letak HP, tinggi HP, sudut kamera, dan arah kompas. Dasar keputusannya ada di [Kelayakan Estimasi Objek](offset-feasibility-experiment.md). Proyeksinya di [Mesin hitung spasial](spatial-engine.md).

**Phase 11, 30 Desember 2026**

| Bagian | Status |
|---|---|
| Rumus, sensor, kamera, penyimpanan, peta, bidang, laporan | **Completed**, lulus tes otomatis |
| Skema database versi 6 | **Completed** |
| Penolakan HP tanpa kompas | **Completed** di tes dan simulator iOS. Redmi 12C belum |
| Ketelitian letak objek di lapangan | **Pending Physical Validation**, Phase 12 |
| Fitur secara keseluruhan | **Eksperimental**. Belum siap dipakai sebagai fitur produksi |
| ADR-012 dan ADR-015 | Tetap Pending Validation |

> Belum ada satu pun estimasi yang dibandingkan dengan meteran atau titik acuan. Hasilnya **bukan** hasil GPS, bukan pengukuran survei, dan tidak setara total station atau RTK GNSS.

## Bagian A. Gambaran

| | Posisi Saya (GPS langsung) | Estimasi Objek (offset) |
|---|---|---|
| Yang dicatat | Letak HP | Letak objek yang dibidik |
| Sumber | GPS | GPS, tinggi HP, sudut, dan kompas |
| Akurasi GPS | Milik titik itu | Milik **HP**, bukan milik objek |
| Penanda | Kotak hijau | Belah ketupat oranye |
| Nilai `method` | `direct` | `offset` |

Contoh pemakaian: patok berada di seberang saluran. Anda berdiri di tepi, membidik **dasar** patok, lalu memotret.

```mermaid
flowchart LR
  G["Letak HP dari GPS"] --> E["Letak objek"]
  H["Tinggi HP, diisi pengguna"] --> J["Jarak mendatar"]
  S["Sudut ke bawah"] --> J
  J --> E
  K["Arah kompas"] --> U["Arah grid"]
  U --> E
```

### Istilah posisi

- **GNSS** adalah nama umum sistem satelit penentu posisi. GPS salah satunya.
- **Akurasi GPS** adalah perkiraan dari HP. Di Android artinya peluang 68% posisi sebenarnya ada di dalam lingkaran itu [P-10].
- **Kesegaran** adalah umur posisi. Posisi berumur lebih dari 5 detik tidak boleh dipakai memotret.

## Bagian B. Sensor

### Yang dipelajari dan yang dipakai

| Sensor | Yang diukur | Kelemahan | Dipakai |
|---|---|---|---|
| Accelerometer | **Gaya spesifik**, m/s². Saat HP diam, isinya reaksi terhadap **gravitasi**, jadi arah "atas" diketahui | Salah saat HP bergerak | Lewat sistem |
| Gyroscope | **Kecepatan sudut**, rad/s | Salah kecil menumpuk, disebut ***drift*** | Lewat sistem |
| Magnetometer | Medan magnet, µT | Mudah terganggu logam dan listrik | Lewat sistem |

| Gangguan kompas | Artinya |
|---|---|
| *Hard iron* | Magnet yang ikut bergerak bersama HP, misalnya pengait casing. Bacaan bergeser tetap |
| *Soft iron* | Logam yang membelokkan medan bumi. Pergeserannya berubah menurut arah |
| Interferensi | Mobil, tiang listrik, pagar besi di sekitar |

**Kalibrasi** dengan gerakan angka 8 membantu sistem mengenali *hard iron* dan sebagian *soft iron*. Kalibrasi tidak menghilangkan mobil di sebelah Anda.

### Penggabungan sensor

**Sensor fusion** menggabungkan ketiganya: gyroscope cepat, accelerometer dan magnetometer mengoreksi *drift*. Aplikasi memakai hasil penggabungan **dari sistem operasi**.

| Filter | Cara kerja singkat | Status |
|---|---|---|
| Complementary | Gyroscope untuk gerak cepat, dua sensor lain untuk gerak lambat | Hanya dipelajari |
| Kalman | Menimbang prediksi dan ukuran menurut ketidakpastiannya | Hanya dipelajari |
| Madgwick | Mengoreksi quaternion dengan langkah penurunan galat | Hanya dipelajari |
| Mahony | Mengoreksi gyroscope dengan umpan balik proporsional dan integral | Hanya dipelajari |

Keempatnya baru perlu jika orientasi dari sistem terbukti buruk. Buktinya belum ada.

### Arsitektur sensor

```mermaid
flowchart TB
  subgraph Native
    A["Android: TYPE_ROTATION_VECTOR"]
    I["iOS: CMDeviceMotion"]
  end
  A --> C["Platform channel geo_metric/orientation"]
  I --> C
  C --> P["PlatformOrientationSource"]
  P --> O["OrientationSource (kontrak)"]
  O --> M["Aim: jendela 1 detik"]
  M --> Q["OffsetAssessment"]
  Q --> K["PhotoCapture"]
```

| Berkas | Tugas |
|---|---|
| [OrientationFeed.kt](../android/app/src/main/kotlin/com/example/geo_metric/OrientationFeed.kt) | Membaca sensor Android dan deklinasi dari `GeomagneticField` |
| [AppDelegate.swift](../ios/Runner/AppDelegate.swift) | Membaca Core Motion setiap 20 ms, dan deklinasi dari `CLHeading` |
| [platform_orientation_source.dart](../lib/core/platform/orientation/platform_orientation_source.dart) | Satu-satunya pembuka jalur sensor di Dart. Dijaga tes arsitektur |
| [aim_provider.dart](../lib/features/geotag/presentation/providers/aim_provider.dart) | Menyalakan, merata-ratakan, dan mematikan sensor |

Tidak ada dependency baru dan tidak ada izin baru.

### Pemeriksaan kemampuan HP

Sensor yang **terdaftar** belum tentu bekerja. Redmi 12C mendaftarkan rotation vector, tetapi isinya nol semua.

| Yang diperiksa | Jika gagal |
|---|---|
| Kompas dan sensor orientasi ada | "Estimasi tidak tersedia" |
| Quaternion panjangnya mendekati 1 | Bacaan dibuang. Jika 3 detik tidak ada yang sah, "Estimasi tidak tersedia" |
| Ada bacaan dalam 3 detik | "Sensor arah tidak merespons", bisa dicoba lagi |
| Kerangka acuannya dikenal | Bacaan dibuang |
| Status akurasi kompas | "Tidak bisa diandalkan" menunda pemotretan |
| Umur bacaan paling lama 200 ms | Pemotretan ditunda |

Aplikasi **tidak pernah** mengganti kompas dengan accelerometer, arah berjalan dari GPS, atau angka buatan. Jalan keluarnya tombol **Catat posisi HP**.

### Siklus sensor

```mermaid
stateDiagram-v2
  [*] --> Mati
  Mati --> Memeriksa: layar Bidik dibuka
  Memeriksa --> TidakAda: tidak didukung
  Memeriksa --> Membaca: bacaan sah pertama
  Membaca --> Gagal: aliran putus
  Gagal --> Memeriksa: Coba lagi
  Membaca --> Mati: layar ditutup atau aplikasi ke belakang
  TidakAda --> Mati: Catat posisi HP
```

Sensor diperiksa **sebelum** izin lokasi dan kamera diminta. HP yang tidak mendukung tidak ditanyai izin untuk fitur yang tidak bisa ia pakai.

## Bagian C. Kerangka koordinat

| Kerangka | Sumbu |
|---|---|
| HP (*device*) | x ke kanan layar, y ke atas layar, z keluar dari layar. Tetap walaupun tampilan berputar |
| Layar (*screen*) | Mengikuti putaran tampilan. **Tidak** dipakai menghitung |
| Kamera belakang | Menghadap −z HP |
| Bumi, **ENU** | x timur, y utara, z atas |
| Bumi di iOS | x utara, y barat, z atas. Diubah ke ENU di Dart |

```mermaid
flowchart LR
  Q["Quaternion HP ke bumi"] --> R["Putar (0, 0, −1)"]
  R --> V["v = (timur, utara, atas)"]
  V --> D["Sudut ke bawah"]
  V --> A["Arah"]
```

### Quaternion, matriks, dan sudut Euler

- **Matriks putar** adalah sembilan angka yang memindahkan vektor dari satu kerangka ke kerangka lain.
- **Quaternion** `(x, y, z, w)` menyatakan putaran yang sama dengan empat angka. Panjangnya harus 1. `q` dan `−q` berarti putaran yang sama.
- **Sudut Euler** memecah putaran menjadi **pitch** (sumbu x), **roll** (sumbu y), dan **yaw** (sumbu tegak).
- ***Gimbal lock*** terjadi saat dua sumbu Euler berimpit, misalnya HP berdiri tegak. Yaw dan roll menjadi tidak bisa dibedakan.

HP yang membidik justru hampir berdiri tegak. Karena itu aplikasi memakai quaternion, dan pitch, roll, yaw tidak pernah dihitung.

### ALG-A. Arah bidik

| Hal | Isi |
|---|---|
| Tujuan | Mengubah orientasi HP menjadi sudut ke bawah dan arah |
| Input | Quaternion tanpa satuan, kerangka HP ke ENU |
| Output | `depression` −90° sampai 90°, `heading` 0° sampai <360° atau null |
| Rumus | `v = R(q)·(0,0,−1)`, `depression = atan2(−u, √(e²+n²))`, `heading = atan2(e, n)` |
| Tanda | Menunduk positif. Arah searah jarum jam dari utara |
| Kode | [device_attitude.dart](../lib/core/geospatial/orientation/device_attitude.dart), [aim_direction.dart](../lib/core/geospatial/orientation/aim_direction.dart) |
| Contoh | HP telentang, q = (0,0,0,1) → sudut 90°, arah null |
| Hasil tes | 42 pasangan arah dan sudut, masing-masing dengan 5 putaran HP, meleset kurang dari 10⁻⁹ derajat |
| Gagal | Panjang quaternion meleset lebih dari 0,1 → null |
| Kompleksitas | O(1) |
| Batas | Bidikan hampir tegak lurus tidak punya arah |

```text
jika |panjang(q) − 1| > 0,1: tolak
q ← q / panjang(q)
v ← putar (0, 0, −1) dengan q
sudut ← atan2(−v.atas, hypot(v.timur, v.utara))
arah  ← null jika hypot < 0,02, selain itu atan2(v.timur, v.utara) mod 360
```

**Sudut depresi** diukur ke bawah dari garis mendatar. **Sudut elevasi** adalah kebalikannya, ke atas. Layar menulis −30,0° karena menunjukkan elevasi, sedangkan database menyimpan depresi 30.

### Sumbu optik dan tanda bidik

```text
        tengah pratinjau  +
              |
   lensa ●────┼──────────────→ sumbu optik (−z HP)
              |
        titik utama sensor gambar
```

- **Sumbu optik** adalah garis lurus dari pusat lensa ke depan.
- **Titik utama** (*principal point*) adalah tempat sumbu itu mengenai sensor gambar.

Aplikasi **menganggap** tengah pratinjau sama dengan titik utama, dan sumbu optik tepat −z. Keduanya belum dikalibrasi. Selisih 1° akan muncul pada setiap foto sebagai **bias**. Orientasi kamera (tegak atau mendatar) tidak berpengaruh, karena HP hanya berputar pada garis bidiknya.

## Bagian D. Tiga utara

```mermaid
flowchart LR
  M["Utara magnetik"] -->|"+ deklinasi"| T["Utara sebenarnya"]
  T -->|"− konvergensi"| G["Utara grid TM-3"]
```

| Utara | Menunjuk ke |
|---|---|
| Magnetik | Arah jarum kompas |
| Sebenarnya | Kutub utara, mengikuti garis bujur |
| Grid | Sumbu N di peta TM-3 |

| Koreksi | Rumus | Tanda | Sumber |
|---|---|---|---|
| Deklinasi δ | `sebenarnya = magnetik + δ` | Positif ke timur | Sistem HP, menurut letak dan tanggal |
| Konvergensi γ | `grid = sebenarnya − γ` | Positif jika utara grid berada di timur utara sebenarnya | Dihitung sendiri |

Setiap koreksi hanya punya **satu** tempat di kode, supaya tidak dihitung dua kali. Deklinasi ada di `OffsetAssessment`, konvergensi di `OffsetEstimate`. Jika deklinasi tidak diketahui, pemotretan **ditolak**. Arah magnetik tidak pernah dianggap arah sebenarnya.

### ALG-B. Konvergensi

| Hal | Isi |
|---|---|
| Input | Lintang φ, bujur λ, meridian tengah λ₀, semuanya derajat |
| Rumus | `γ = atan(tan(λ − λ₀) · sin φ)` |
| Kode | [meridian_convergence.dart](../lib/core/geospatial/projection/meridian_convergence.dart) |
| Batas | Rumus bola. Selisihnya dari PROJ di bawah 0,00001° pada titik uji |

| Titik uji | PROJ 9.8.1 |
|---|---:|
| Lintang −7,7, bujur 111,0 (tepi barat zona) | 0,201025° |
| Lintang −7,7, bujur 109,6 | −0,013399° |
| Tepat di meridian tengah | 0° |
| Lintang 5,5, bujur 95,3 | 0,076682° |
| Dekat khatulistiwa | −0,0000003° |
| Lintang −8,5, bujur 140,4 | −0,133039° |

Aplikasi cocok dengan semua baris ini di dalam toleransi 0,00001°.

### Normalisasi dan statistik melingkar

Arah selalu dibungkus ke 0° sampai kurang dari 360°. Rata-rata 359° dan 1° adalah **0°**, bukan 180°. Karena itu yang dirata-ratakan adalah **vektor** arah kamera. Goyangan arah diukur sebagai lebar busur terkecil yang memuat semua bacaan.

### Jarak tanah dan jarak grid

**Faktor skala** TM-3 di wilayah kerja 0,99990 sampai 1,00025. Pada 10 m bedanya paling besar 2,5 mm. Aplikasi menganggap keduanya sama, dan anggapan ini disimpan dalam nama versi rumus `flat-ground-tm3-1`.

## Bagian E. Menghitung letak objek

```text
 lensa ●
       |\
       | \  jarak miring s
     h |  \
       |   \
       |  θ \   θ = sudut ke bawah
 tanah ●─────●  objek
          d
```

| Fungsi | Pada segitiga ini | Dipakai untuk |
|---|---|---|
| Tangen | `tan θ = h / d` | Jarak mendatar `d = h / tan θ` |
| Sinus | `sin θ = h / s` | Jarak miring `s = h / sin θ` |
| Kosinus | `cos θ = d / s` | Pemeriksaan |

### ALG-C. Letak objek

| Hal | Isi |
|---|---|
| Input | Letak HP (WGS84), h (m), θ (°), arah sebenarnya (°) |
| Output | Letak objek (WGS84), jarak, konvergensi, arah grid, zona |
| Kode | [ground_distance.dart](../lib/core/geospatial/estimation/ground_distance.dart), [offset_estimate.dart](../lib/core/geospatial/estimation/offset_estimate.dart) |
| Kompleksitas | O(1) |
| Anggapan | Tanah datar, dasar objek setinggi pijakan |
| Batas | Tidak bisa mengetahui tanah miring |

```mermaid
flowchart TB
  A["WGS84 HP"] -->|proyeksi maju| B["E, N zona HP"]
  C["d = h / tan θ"] --> D["ΔE = d sin α, ΔN = d cos α"]
  E["α = arah sebenarnya − γ"] --> D
  B --> F["E + ΔE, N + ΔN"]
  D --> F
  F -->|proyeksi balik| G["WGS84 objek"]
```

```text
periksa h > 0 dan 0 < θ < 90
d  ← h / tan θ
zona ← zona TM-3 letak HP
(E, N) ← proyeksi maju(letak HP, zona)
α  ← bungkus(arah sebenarnya − γ)
(E', N') ← (E + d·sin α, N + d·cos α)
objek ← proyeksi balik((E', N'), zona yang sama)
tolak jika objek di luar wilayah kerja
```

Meter **tidak** ditambahkan ke lintang atau bujur. Web Mercator juga tidak dipakai, karena jaraknya melar. HP dan objek selalu memakai satu zona, termasuk saat objek berada di seberang batas zona.

### Contoh dan hasil tes

h = 1,5 m dan θ = 30° memberi d = **2,598076211 m** dan jarak miring 3 m.

| Arah grid | ΔE (m) | ΔN (m) |
|---:|---:|---:|
| 0° | 0 | 2,598076211 |
| 45° | 1,837117307 | 1,837117307 |
| 90° | 2,598076211 | 0 |
| 180° | 0 | −2,598076211 |
| 270° | −2,598076211 | 0 |

Kelimanya cocok sampai 0,000001 m. Letak akhirnya juga dibandingkan dengan jalur geodesik elipsoid dari PROJ, **tanpa** memakai kode aplikasi: 7 tempat kali 5 arah, semuanya cocok sampai 0,00000001 derajat (sekitar 1 mm). Ini membuktikan **rumusnya**, bukan ketelitian HP.

| Masukan yang ditolak | Alasan |
|---|---|
| h nol, negatif, NaN, atau tak hingga | `invalidHeight` |
| Sudut atau arah NaN | `invalidAngle` |
| θ ≤ 0 | `notDownward`, garis bidik tidak pernah menyentuh tanah |
| θ ≥ 90 | `vertical` |
| HP atau objek di luar wilayah zona TM-3 | `outsideArea` |

## Bagian F. Ketidakpastian

### Analisis kepekaan

**Turunan parsial** menjawab: jika satu masukan berubah sedikit dan yang lain tetap, berapa hasilnya berubah?

| Masukan yang salah | Rumus pergeseran | h = 1,5 m, d = 5 m |
|---|---|---:|
| Tinggi | `∂d/∂h = cot θ` | Salah 5 cm → 0,17 m |
| Sudut | `∂d/∂θ = −h / sin² θ` (θ dalam radian) | Salah 1° → 0,34 m |
| Arah | ke samping `d · Δα` | Salah 10° → 0,87 m |

Kode ada di [offset_sensitivity.dart](../lib/core/geospatial/estimation/offset_sensitivity.dart). Tes membandingkannya dengan selisih rumus jarak langsung.

```mermaid
flowchart LR
  A["Galat tinggi"] --> D["Galat jarak"]
  B["Galat sudut"] --> D
  C["Galat kompas"] --> S["Geser ke samping"]
  D --> T["Galat letak objek"]
  S --> T
  G["Galat GPS HP"] --> T
  L["Tanah miring, sumbu lensa"] -->|"tidak diketahui"| T
```

**Rambatan galat** (*error propagation*) biasanya menjumlahkan kuadrat setiap galat acak lalu menarik akarnya. Aplikasi **tidak** menampilkan angka gabungan itu, karena besar galat kompas, sudut, dan tanahnya belum pernah diukur. Yang ditampilkan peringatan dengan kata-kata.

### Istilah galat

| Istilah | Arti | Contoh |
|---|---|---|
| Galat sistematis, **bias** | Meleset ke arah yang sama terus | Sumbu lensa miring 1° |
| Galat acak | Naik turun setiap kali | Tangan bergetar |
| Keterulangan | Seberapa dekat hasil yang diulang satu sama lain | Lima foto patok yang sama |
| MAE | Rata-rata besar galat | `(1/n) Σ abs(e)` |
| RMSE | Akar rata-rata kuadrat galat, galat besar lebih dihukum | `√((1/n) Σ e²)` |

MAE dan RMSE baru bisa dihitung di Phase 12, karena keduanya membutuhkan nilai acuan.

### Lima hal yang sering tertukar

| Hal | Yang dilakukan | Yang tidak dilakukan |
|---|---|---|
| Penggabungan (*fusion*) | Menyatukan tiga sensor | Memperbaiki kompas yang terganggu |
| Penghalusan (*filter*) | Merata-ratakan bacaan 1 detik | Menghilangkan bias |
| Stabilitas | Memeriksa HP cukup diam | Membuktikan arahnya benar |
| Kalibrasi | Mengenali magnet di HP | Menghilangkan besi di sekitar |
| Bias | Selisih tetap | Terlihat dari bacaan yang tenang |

Kompas bisa sangat tenang dan tetap salah.

## Bagian G. Kebijakan mutu

> Semua angka di bagian ini **kebijakan rekayasa sementara, Pending Physical Validation**. Dasarnya hitungan kepekaan, bukan pengukuran. Semuanya diatur di [offset_policy.dart](../lib/features/geotag/domain/models/offset_policy.dart).

| Hal | Diterima | Peringatan | Ditolak |
|---|---|---|---|
| Sudut ke bawah | 15° sampai 80° | 8,5° sampai <15° | Di luar itu |
| Jarak | Sampai 5 m | >5 sampai 10 m | >10 m |
| Tinggi HP | 0,5 sampai 2,5 m dan sudah diperiksa | Masih nilai awal 1,50 m | Di luar itu |
| Status kompas | Sedang, tinggi | Rendah, tidak diketahui | Tidak bisa diandalkan |
| Galat arah dari HP | Sampai 10° | >10° sampai 20° | >20° |
| Goyangan sudut dan arah selama 1 detik | Sampai 2° dan 4° | - | Lebih dari itu |
| Umur bacaan sensor | Sampai 200 ms | - | Lebih lama |
| Posisi GPS | Segar, lokasi akurat | Akurasi buruk | Tidak ada, lama, perkiraan |

Semua syarat dinilai bersama, dan yang **paling ketat** menang. Akibatnya, pada tinggi 1,5 m batas 5 m sudah tercapai di sudut 16,7°, sebelum batas 15°.

| Kesimpulan | Rana | Arti |
|---|---|---|
| Valid | Aktif | Tidak ada temuan |
| Valid dengan peringatan | Aktif | Dicatat pada foto |
| Belum tersedia sementara | Mati | Tunggu, tahan HP, atau kalibrasi |
| Tidak valid | Mati | Ubah bidikan atau tinggi |
| Tidak didukung | Layar diganti | Sensor HP tidak memadai |

### ALG-D. Bacaan yang ditampilkan

1. Simpan bacaan sah selama 1 detik terakhir. Bacaan rusak mengosongkan jendela.
2. Rata-ratakan vektor arah kamera.
3. HP dianggap diam jika ada minimal 10 bacaan, rentangnya minimal 800 ms, dan goyangannya di bawah batas.
4. Layar diperbarui paling sering 10 kali per detik.

Untuk n bacaan di jendela, rata-rata O(n), dan lebar busur O(n log n) karena perlu mengurutkan.

## Bagian H. Memotret dan menyimpan

### Data yang dikunci

**Capture context** adalah semua data yang harus berasal dari satu saat: posisi HP, tinggi, sudut, arah, deklinasi, dan hasil hitungnya.

```mermaid
sequenceDiagram
  actor P as Pengguna
  participant C as PhotoCapture
  participant A as Aim
  participant K as Kamera
  participant R as Repository
  P->>C: tekan rana
  C->>A: freeze()
  A-->>C: posisi, arah, jarak, objek
  C->>K: ambil gambar
  K-->>C: gambar dan waktunya
  C->>A: heldStill()
  alt HP bergerak atau sensor berhenti
    C->>K: buang gambar
    C-->>P: ulangi
  else tetap diam
    C->>R: cap keterangan, simpan
    R-->>P: tersimpan
  end
```

- Data dikunci **sebelum** memotret, dan tidak dihitung ulang setelahnya. Kelas `PhotoOffset` hanya punya field `final`, jadi **tidak bisa diubah**.
- Setelah memotret, semua bacaan sejak dikunci diperiksa. Jika HP bergeser lebih dari 2° atau 4°, gambarnya dibuang.
- Waktu bacaan sensor berasal dari **jam monoton**, yaitu jam yang tidak ikut berubah saat jam HP disetel. Sisi native mengirim **umur** bacaan, lalu Dart mengurangkannya dari waktu sekarang. Dengan cara itu sensor, GPS, dan kamera berada pada satu garis waktu.
- **Coba lagi** setelah penyimpanan gagal memakai data dan identitas yang sama.

### Tulisan pada foto

```text
ESTIMASI OBJEK
-7.700007, 110.350024
91° timur   2,6 m dari HP
GPS perangkat ± 3 m
TM-3 49.1   E …   N …
tanggal
```

Baris pertama menyebut estimasi sebelum koordinatnya. Akurasi GPS ditulis dengan kata "perangkat". Angka di contoh ini berasal dari tes, bukan lokasi nyata.

### Penyimpanan dan pemulihan

Foto estimasi memakai jalur simpan yang sama dengan foto biasa. Lihat [Penyimpanan foto](photo-storage.md).

```mermaid
flowchart TB
  A["Gambar jadi"] --> B["Berkas sementara"]
  B --> C["Baris database"]
  C -->|berhasil| D["Berkas dipindah ke tetap"]
  C -->|gagal| E["Data tetap di memori, Coba lagi"]
  D --> F["Selesai"]
  X["Aplikasi mati di tengah"] --> Y["Dicocokkan saat dibuka lagi"]
```

| Kegagalan | Akibat |
|---|---|
| Sensor putus | Kamera dan GPS ikut dimatikan |
| HP bergerak | Gambar dibuang, tidak ada baris baru |
| Kamera gagal | Pesan, bisa memotret lagi |
| Penyimpanan penuh | Foto menunggu, bisa diulang |
| Aplikasi mati sebelum tersimpan | Foto yang belum tersimpan hilang, data lain aman |

### Database versi 6

```mermaid
erDiagram
  parcels ||--|{ parcel_vertices : "punya sudut"
  photo_points |o--o{ parcel_vertices : "asal sudut, SET NULL"
  parcels ||--o{ parcel_photos : dokumentasi
  photo_points ||--o{ parcel_photos : dokumentasi
  photo_points {
    TEXT id PK
    TEXT method "direct atau offset"
    REAL latitude "objek untuk offset"
    REAL longitude
    REAL accuracy_m "milik HP"
    REAL device_latitude "letak HP"
    REAL lens_height_m
    REAL depression_deg
    REAL distance_m
    REAL true_heading_deg
    TEXT offset_version
  }
  parcel_vertices {
    TEXT parcel_id FK
    INTEGER sequence
    TEXT source_type "manual atau photo"
    TEXT source_photo_id FK
    TEXT source_method "direct atau offset"
    REAL source_accuracy_m
  }
```

| Perubahan | Isi |
|---|---|
| `photo_points` | `method` menerima `offset`, ditambah 16 kolom estimasi |
| Aturan tabel | Foto `direct` wajib mengosongkan semuanya. Foto `offset` wajib mengisi semuanya, kecuali galat arah |
| `parcel_vertices` | `source_method` disalin ke sudut |

**Mengapa `source_method` disalin?** Saat foto dihapus, rujukannya menjadi kosong. Tanpa salinan ini, sudut estimasi akan terlihat seperti hasil GPS.

```mermaid
flowchart LR
  V5["Versi 5"] --> A["Susun ulang photo_points, kolom baru kosong"]
  A --> B["Susun ulang parcel_vertices, foto lama = direct"]
  B --> C{"Relasi utuh?"}
  C -->|Ya| V6["Versi 6"]
  C -->|Tidak| V5
```

Foto lama boleh diisi `direct` karena tabel versi 5 memang menolak nilai lain. Jika ada satu relasi rusak, semuanya kembali ke versi 5. Aplikasi versi lama **tidak** bisa membuka database versi 6.

## Bagian I. Dipakai di bagian lain

| Tempat | Perlakuan |
|---|---|
| Peta | Belah ketupat oranye. Bentuknya berbeda, jadi tidak bergantung pada warna |
| Riwayat | "Estimasi objek · 2,6 m ke timur" |
| Detail | Posisi perangkat, akurasi GPS perangkat, jarak estimasi, arah, tinggi, sudut, mutu kompas |
| Bidang | Sudut memakai letak **objek**. Jumlah titik estimasi disebut di tinjauan dan Detail |
| Tempel ke foto | Memberi tahu bahwa titiknya estimasi |
| PDF dan pratinjau | "Estimasi", "Estimasi, foto dihapus", akurasi "Tidak diukur". Rata-rata akurasi hanya dari foto langsung |
| KMZ | Koordinat objek, dengan `akurasi_gps_perangkat_m` sebagai ganti `akurasi_m` |
| QR | Tidak berubah |

```mermaid
flowchart LR
  F["Foto estimasi"] -->|salin letak, cara, akurasi| S["Sudut bidang"]
  S --> U["Luas dan keliling"]
  U --> N["Laporan beku"]
  S --> N
  N --> PDF
  N --> KMZ
```

Semua angka di Riwayat, Detail, dan laporan dibaca dari catatan tersimpan. Tidak ada yang dihitung ulang.

## Bagian J. Pengujian

### Tes otomatis

| Hal | Hasil |
|---|---|
| Sebelum Phase 11 | 1.054 lulus |
| Sesudah | **1.220 lulus**, 0 gagal, 0 dilewati |
| `flutter analyze` | 0 temuan |
| Tes arsitektur | Lulus, ditambah tiga pelanggaran contoh untuk jalur sensor |

| Kelompok | Yang dibuktikan |
|---|---|
| Orientasi | Sumbu kamera, putaran HP, kerangka iOS, arah melewati utara |
| Rumus | Jarak, 35 letak tujuan, 7 konvergensi, kepekaan |
| Jalur sensor | Quaternion nol, kerangka asing, galat, data rusak, sensor dimatikan |
| Mutu | Setiap batas sudut, jarak, kompas, GPS, dan tinggi |
| Kamera | HP bergerak, sensor mati, tekanan ganda, simpan gagal, aplikasi ke belakang, foto berurutan |
| Database | Versi 1 sampai 5 ke 6, gagal di tengah, aturan tabel |
| Bidang dan laporan | Foto estimasi dihapus, label, rata-rata akurasi, PDF, KMZ |

Sensor tiruan hanya ada di folder `test/`.

### Perangkat

| Perangkat | Yang dijalankan | Hasil |
|---|---|---|
| Emulator Android 17, sensor diatur ke 90° dan 30° | Bidik, tolak, potret 4 kali, Detail, bidang, laporan, PDF, KMZ, Peta, Riwayat, foto GPS langsung | Lulus |
| Simulator iOS 27.2 | Kompas tidak ada: ditolak tanpa meminta izin, pilihan GPS langsung tetap ada. Database naik ke versi 6 | Lulus. Pembacaan sensor iOS **belum** pernah berjalan |
| Redmi 12C | Aplikasi baru terpasang. Layarnya terkunci saat diperiksa | **Belum diuji**. Database di dalamnya masih versi 5 |
| Salinan database Redmi 12C | Diperbarui di komputer | Versi 6, isi lama sama persis |
| iPhone fisik | - | **Belum diuji** |

Empat foto di emulator menyimpan jarak 2,5991 sampai 2,5993 m (rumus untuk 30° tepat: 2,5981 m), arah magnetik 89,98°, dan deklinasi 0,554°. Selisih waktu bacaan sensor ke perintah memotret 10 sampai 61 ms. Ini memeriksa **jalur data**, bukan ketelitian sensor.

Tidak diukur: baterai, suhu, dan beban prosesor. Memori di emulator dengan versi debug sekitar 405 MB, dan angka debug tidak mewakili versi rilis.

### Yang belum diuji

Semuanya masuk Phase 12: arah terhadap acuan luar, sudut terhadap acuan luar, jarak dengan meteran, sumbu lensa, letak mutlak objek, HP Android berkompas, iPhone fisik, baterai, suhu, VoiceOver, dan TalkBack.

## Bagian K. Privasi dan batasan

- Sensor mentah tidak disimpan, tidak dicatat di log, dan tidak dikirim ke mana pun. Yang disimpan satu ringkasan per foto.
- Foto estimasi memuat **dua** letak di database: HP dan objek. Laporan dan KMZ hanya membawa letak objek.
- Pengaturan pencadangan Android dan iCloud tidak diubah, dan masih menunggu keputusan.

| Batasan | Akibat |
|---|---|
| Tanah harus datar | Tanah turun 10 cm menggeser jarak 5 m sebesar 0,33 m |
| Yang dibidik harus **dasar** objek | Membidik puncak patok membuatnya tampak lebih jauh |
| Kompas bisa terganggu | HP tidak selalu mengetahuinya |
| Tinggi diisi pengguna | Aplikasi tidak bisa memeriksanya |
| Deklinasi mengikuti tabel di HP | Emulator Android 17 memakai WMM-2020, selisihnya 0,23° di Sleman |
| Galat GPS tetap ada | Selalu ditambahkan ke galat estimasi |

## Bagian L. Tanya jawab presentasi

**1. Apakah koordinat objek diukur GPS?** Tidak. GPS mengukur letak HP. Letak objek dihitung.

**2. Mengapa memakai tangen?** Tinggi HP dan jarak mendatar adalah dua sisi siku-siku. Tangen menghubungkan keduanya dengan sudut.

**3. Mengapa meter tidak langsung ditambahkan ke lintang?** Lintang dalam derajat, dan panjang satu derajat bujur berubah menurut lintang. Jadi letaknya diubah dulu ke meter TM-3.

**4. Mengapa ada dua koreksi arah?** Kompas menunjuk utara magnetik, sedangkan perhitungan memakai utara grid. Deklinasi membawa ke utara sebenarnya, konvergensi membawa ke grid.

**5. Mengapa tidak memakai satu nilai deklinasi untuk Indonesia?** Sabang −0,57° dan Merauke 3,65°. Satu angka pasti salah di salah satunya.

**6. Mengapa quaternion?** HP yang membidik hampir tegak, dan di situlah sudut Euler mengalami *gimbal lock*.

**7. Mengapa jarak dibatasi 10 m?** Pada 10 m, sudut yang salah 1° menggeser 1,35 m, dan 2° menggeser 3,10 m. Batas ini belum diuji di lapangan.

**8. Mengapa HP saya ditolak padahal sensornya terdaftar?** Terdaftar belum tentu bekerja. Aplikasi memeriksa isinya.

**9. Bisakah kompas diganti arah jalan dari GPS?** Tidak. Arah jalan bukan arah kamera, dan tidak ada saat berdiri diam.

**10. Mengapa foto dibuang jika HP bergerak?** Data dikunci sebelum memotret. Jika HP bergeser, foto dan koordinatnya tidak lagi menunjuk benda yang sama.

**11. Bacaan yang tenang berarti benar?** Tidak. Bias tidak terlihat dari bacaan yang tenang.

**12. Mengapa akurasi GPS tidak ditulis sebagai akurasi objek?** Masih ada galat arah, sudut, tinggi, dan tanah yang belum diketahui besarnya.

**13. Mengapa tidak membuat Kalman filter sendiri?** Sistem operasi sudah menggabungkan sensor, dan belum ada bukti hasilnya kurang.

**14. Apa yang terjadi pada bidang jika foto estimasinya dihapus?** Bentuk, luas, dan keterangan "Estimasi" tetap. Hanya rujukan fotonya yang kosong.

**15. Apa bukti rumusnya benar?** 35 letak tujuan dan 7 konvergensi dibandingkan dengan PROJ, tanpa kode aplikasi.

**16. Apa yang belum terbukti?** Seberapa dekat hasilnya dengan objek sebenarnya di lapangan.

## Referensi

[P-07], [P-10], dan [P-14] sampai [P-17] ada di [daftar referensi](references.md). Rujukan sensor Android, iOS, dan paket pembanding ada di akhir [Kelayakan Estimasi Objek](offset-feasibility-experiment.md).
