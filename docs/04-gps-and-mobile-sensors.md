# GPS, GNSS, dan sensor ponsel

Belum ada pengukuran pada perangkat uji. Angka dari sumber luar diberi kode pustaka.

## Bagian A. Materi belajar

**Stage 04 GPS dan Mobile Sensors.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**GNSS** menentukan posisi dari sinyal satelit. **Sensor orientasi** menentukan ke mana ponsel menghadap dan seberapa miring. GeoMetric memakai yang pertama untuk "saya di mana" dan yang kedua untuk "saya membidik ke mana".

### 2. Tujuan

Mengetahui asal setiap angka koordinat, sehingga aplikasi dapat menampilkan keyakinan yang jujur dan menolak data yang tidak masuk akal.

### 3. Permasalahan yang diselesaikan

Ponsel selalu memberi angka, termasuk saat angkanya buruk. Tanpa pemahaman sensor, posisi lama, kompas yang terganggu, atau bidikan mendatar akan tersimpan sebagai data normal.

### 4. Cara kerja

**Posisi.** Satelit mengirim waktu dan lokasinya. Ponsel menghitung jarak dari selisih waktu, lalu mencari titik yang cocok dengan minimal empat satelit: tiga untuk ruang, satu untuk memperbaiki jam ponsel.

**Orientasi.** Accelerometer merasakan arah bawah, magnetometer merasakan arah utara, gyroscope merasakan putaran. Android menggabungkannya menjadi *rotation vector* dalam kerangka timur-utara-atas [P-15].

### 5. Hubungan dengan GeoMetric

| Layar | Data | Sensor |
|---|---|---|
| 03.02, 07.04–07.08 | Posisi, akurasi, waktu | GNSS |
| 04.01–04.04 | Azimut, sudut lensa, jarak | Rotation vector dan tinggi HP |
| 27.05, 27.03 | Mencari lokasi, GPS lemah | Status dan `accuracy` |
| 02.01 | Posisi Saya | GNSS |

### 6. Contoh kasus sederhana

Tutup mata, berdiri diam, lalu tunjuk pintu. Anda mungkin tahu posisi Anda dengan baik tetapi salah menunjuk 20 derajat. Untuk pintu di jarak 1 m salahnya kecil. Untuk pohon di jarak 100 m Anda menunjuk tempat lain. Itulah alasan offset jauh berbahaya walaupun GPS-nya bagus.

### 7. Contoh teknis

Membaca `accuracy = 3`:

```text
Artinya : kira-kira 68 dari 100 kali, posisi sebenarnya berada dalam radius 3 m
Bukan   : posisi pasti berada dalam radius 3 m
Bukan   : koordinat salah 3 m
```

Memilih posisi untuk sebuah jepretan (pseudocode belajar, bukan implementasi):

```text
posisi = posisi dengan selisih waktu terkecil terhadap saat rana ditekan
jika selisih > 2 detik  -> tunggu posisi baru
jika accuracy > ambang  -> peringatkan
```

Android menyarankan waktu sejak perangkat menyala (`elapsedRealtimeNanos`) untuk membandingkan urutan posisi, karena jam biasa dapat berubah [P-10]. Apakah plugin lokasi meneruskan nilai itu perlu diperiksa.

### 8. Diagram

```mermaid
flowchart LR
  S["Satelit"] --> P["Posisi HP ± akurasi"]
  A["Accelerometer"] --> F["Sensor fusion"]
  G["Gyroscope"] --> F
  M["Magnetometer"] --> F
  F --> O["Azimut dan pitch"]
  P --> T["Posisi sasaran"]
  O --> T
  H["Tinggi HP"] --> T
```

### 9. Alternatif pendekatan

| Kebutuhan | Pilihan usulan | Alternatif |
|---|---|---|
| Posisi | Aliran posisi selama kamera terbuka | Sekali ambil saat rana ditekan, lebih lambat |
| Posisi lebih stabil | Satu posisi terdekat waktunya | Rata-rata beberapa detik sambil diam |
| Orientasi | Rotation vector | Menggabungkan sensor mentah sendiri |
| Posisi objek | Offset trigonometri | Mendatangi objeknya, selalu lebih baik |

### 10. Kelebihan dan kekurangan

**GNSS ponsel:** mudah dan murah, tetapi ketelitiannya beberapa meter dan bergantung langit terbuka.

**Rotation vector:** stabil dan tanpa rumus tambahan, tetapi komponen arahnya tetap bergantung pada magnetometer.

### 11. Risiko dan keterbatasan

- GPS.gov menyebut sekitar 4,9 m di langit terbuka [P-12]. Studi 2011 menemukan median 5,0–8,5 m [P-13]. Contoh ± 3 m di desain adalah keadaan baik.
- Azimut ponsel dapat meleset 1°–90°, sedangkan pitch dan roll beberapa derajat [P-14].
- Izin lokasi perkiraan hanya memberi ketelitian sekitar 3 km² [P-11]. Tidak berguna untuk bidang.
- Rotation vector menunjuk utara **magnetik** menurut dokumentasi `SensorEvent`. Lihat [Kelayakan Estimasi Objek](offset-feasibility-experiment.md) dan cara pakainya di [Estimasi Objek](offset-geotagging.md).

### 12. Kesimpulan pembelajaran

Posisi dan arah punya galat berbeda, dan offset menjumlahkan keduanya. Kalimat untuk diingat: **GPS memberi tahu di mana saya, kompas hanya menduga ke mana saya melihat.**

## Bagian B. Rincian

## Dari satelit ke koordinat

GNSS adalah nama umum untuk GPS, GLONASS, Galileo, BeiDou, dan sejenisnya. GPS hanya salah satunya. Ponsel mengukur waktu tempuh sinyal dari beberapa satelit, lalu mencari posisi yang cocok.

Analogi: Anda mendengar beberapa sirene dari menara yang lokasinya diketahui. Dari jeda suaranya, Anda dapat menebak posisi. Pantulan gedung membuat jeda keliru. Itulah multipath.

Android menggabungkan GNSS, Wi-Fi, dan seluler, lalu memberi posisi beserta radius `accuracy`. Dokumentasi Android mendefinisikannya sebagai radius dengan keyakinan 68% [P-10], bukan batas maksimum galat.

## Sensor

| Sensor | Mengukur | Dipakai untuk | Kelemahan |
|---|---|---|---|
| Accelerometer | Percepatan, termasuk gravitasi | Pitch dan roll | Terganggu gerakan |
| Gyroscope | Kecepatan putar | Menghaluskan orientasi | Hanyut bila dipakai sendiri |
| Magnetometer | Medan magnet | Azimut | Besi, kendaraan, casing magnetik |
| Kamera | Gambar | Bukti dan garis bidik | Garis bidik bukan sumbu ponsel secara otomatis |

**Sensor fusion** menggabungkan ketiganya: gyroscope cepat tetapi hanyut, dua lainnya lambat tetapi punya acuan. Android menyediakan rotation vector yang sudah digabungkan.

## Azimut, pitch, roll

- **Azimut**: arah bidik terhadap utara, 0–360°, searah jarum jam.
- **Pitch**: kemiringan bidik. Desain menulis −26,6°, artinya 26,6° ke bawah.
- **Roll**: ponsel miring ke kiri atau kanan.

Yang dibutuhkan adalah arah **sumbu kamera belakang**, bukan arah tepi atas ponsel. Saat ponsel tegak, azimut dari cara biasa dapat melompat. Solusinya: ambil matriks rotasi, kalikan dengan vektor kamera belakang (0, 0, −1), lalu hitung azimut dan depresi dari vektor hasil. Cara ini juga berlaku untuk portrait dan landscape.

```text
v = R × (0, 0, -1)            v dalam sumbu timur, utara, atas
azimut  = atan2(v.timur, v.utara)
depresi = atan2(-v.atas, sqrt(v.timur² + v.utara²))
```

## Dari jepretan ke data

```mermaid
sequenceDiagram
  actor U as Pengguna
  participant C as Kamera
  participant G as Aliran posisi
  participant S as Aliran orientasi
  participant D as Penyimpanan
  G-->>C: posisi terbaru + waktu
  S-->>C: orientasi terbaru + waktu
  U->>C: tekan rana
  C->>C: kunci posisi, orientasi, dan waktu
  C->>C: periksa umur posisi dan akurasi
  C->>D: tulis berkas, lalu data
  D-->>U: hitungan bertambah
```

Kode saat ini meminta posisi **sebelum** foto diambil. Jika pengguna berjalan 1,2 m/detik dan jedanya 2 detik, posisi tertinggal 2,4 m. Rekomendasi: jalankan aliran posisi selama kamera terbuka dan pakai posisi dengan waktu terdekat ke jepretan.

## Kondisi gagal dan fallback

| Kondisi | Deteksi | Perilaku usulan |
|---|---|---|
| GPS belum tersedia | Belum ada posisi | 27.05, rana nonaktif |
| Layanan lokasi mati | Status layanan | Buka pengaturan lokasi |
| GPS lemah | `accuracy` > 5 m (ambang desain) | Peringatkan, tetap izinkan setelah konfirmasi. Lihat ADR-015 |
| Hanya izin perkiraan | Akurasi sekitar 3 km² [P-11] | Minta lokasi presisi |
| Izin ditolak | Status izin | 27.01 atau 27.04, Riwayat tetap dapat dibuka |
| Posisi usang | Selisih waktu > 2 detik | Tunggu posisi baru |
| Lokasi tiruan | `isMocked` | Tandai titik, jangan diam-diam ditolak |
| Magnetometer tidak ada | Sensor tidak terdaftar | Nonaktifkan Estimasi Objek, arahkan ke Posisi Saya |
| Gangguan magnet | Akurasi sensor rendah atau azimut meloncat | Minta kalibrasi angka delapan |
| Ponsel bergerak | Variasi orientasi saat jepret | Minta tahan stabil |
| Bidikan mendatar | Depresi di bawah batas | 04.03, tidak dapat disimpan |

Ambang 2 detik dan batas depresi adalah usulan awal yang harus diuji.

## Uji lapangan yang disarankan

1. Berdiri di satu titik terbuka, rekam 30 posisi, hitung sebarannya. Ulangi di bawah pohon.
2. Bidik patok pada jarak 3, 5, dan 10 m yang diukur dengan meteran. Catat selisih jarak dan arah.
3. Ukur lapangan dengan ukuran diketahui, bandingkan luasnya.

Jangan menulis angka akurasi GeoMetric dalam laporan sebelum uji ini dilakukan.

## Referensi

[P-10] sampai [P-18]. Angka akurasi di atas berasal dari studi dengan perangkat lain. Akurasi HP uji berstatus **Pending Validation**.
