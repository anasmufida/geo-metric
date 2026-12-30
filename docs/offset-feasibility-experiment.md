# Kelayakan Estimasi Objek

Dokumen ini memeriksa apakah posisi objek bisa diperkirakan dari arah dan kemiringan HP, **sebelum** fiturnya dibuat. Fiturnya sendiri dijelaskan di [Estimasi Objek](offset-geotagging.md). Rumus dasarnya ada di [Algoritma spasial](07-spatial-algorithms.md).

**Phase 11, batch A, 30 Desember 2026**

| Bagian | Status |
|---|---|
| 11.1 Audit kebutuhan, kode, dan Figma | **Completed** |
| 11.2 Riset sensor | **Completed** |
| 11.3 Alat uji | **Completed**, jalan di emulator Android dan simulator iOS |
| 11.3 Eksperimen di HP fisik | **Pending**, dipindahkan ke Phase 12 |
| Implementasi perangkat lunak | **CONDITIONAL GO**, disetujui 30 Desember 2026 |
| Kelayakan ukuran di lapangan | **INSUFFICIENT EVIDENCE** |
| ADR-012 dan ADR-015 | Tetap Pending Validation |

> Belum ada angka **ketelitian** sensor dari HP sungguhan. Angka di Bagian C adalah hitungan rumus.

## Bagian A. Audit

### Layar di Figma

| Node | Layar | Yang dibutuhkan |
|---|---|---|
| `28:45461` | Pilih posisi | Pilihan "Estimasi Objek" |
| `28:46008` | Bidik | Arah, sudut, jarak, tinggi HP, status GPS, tanda bidik |
| `28:46044` | Ubah tinggi HP | Tombol kurang dan tambah |
| `28:46080` | Bidikan tidak valid | "Bidik tanah pada jarak 0,1–100 m", tombol Bidik ulang |
| `28:46116` | Kamera lebar | Pratinjau 4:3 |
| `28:46152`, `28:46189` | Tersimpan | Keterangan foto, posisi HP, akurasi GPS perangkat, tinggi dan sudut |
| `28:46226` | Peta | Penanda oranye "Estimasi · 3 m" |
| `28:46288` | Detail | Sama dengan layar tersimpan, ditambah tindakan |
| `28:52745` | Riwayat | "Estimasi objek · 3 m ke timur" |
| `28:53422` | Hapus estimasi | Konfirmasi hapus |

Tidak ada layar untuk **sensor tidak tersedia** dan **sensor belum stabil**.

### Kode yang sudah bisa dipakai

| Kebutuhan | Keadaan |
|---|---|
| WGS84 ke TM-3 dan sebaliknya | Ada, `Tm3Transformer` |
| Kamera, GPS, simpan foto, pemulihan | Ada. Posisi dikunci sebelum memotret, dan harus berumur paling lama 5 detik |
| Orientasi HP, deklinasi, konvergensi | Belum ada |
| Tabel foto | `method` hanya menerima `direct`, dan tidak ada kolom untuk posisi HP, tinggi, sudut, atau arah |
| Asal sudut bidang | Hanya menyalin akurasi foto. Untuk foto estimasi, angka itu adalah akurasi **HP**, bukan objek |

Dua baris terakhir berarti skema versi 6 dibutuhkan.

### Anggapan yang belum terbukti

| Anggapan | Akibat kalau salah |
|---|---|
| Tanah datar, dasar objek setinggi pijakan | Tanah turun 10 cm menggeser jarak 5 m sebesar 0,33 m. Aplikasi tidak bisa mengetahuinya |
| Tanda bidik tepat di sumbu kamera | Selisih tetap pada setiap foto. Lensa penstabil juga bisa bergeser |
| Kompas menunjuk arah kamera | Salah di dekat besi, mobil, atau casing bermagnet |
| Tinggi lensa benar | Salah 5 cm menggeser jarak 5 m sebesar 0,17 m |
| Bacaan sensor sezaman dengan foto | HP bergerak selama kamera bekerja |

## Bagian B. Riset sensor

### Tiga sensor

| Sensor | Mengukur | Satuan | Kelemahan |
|---|---|---|---|
| Accelerometer | Gaya spesifik, termasuk reaksi terhadap gravitasi | m/s² | Hanya benar untuk kemiringan saat HP diam |
| Gyroscope | Kecepatan putar | rad/s | Kesalahan kecil menumpuk (*drift*) |
| Magnetometer | Medan magnet | µT | Besi di HP menggeser bacaan (*hard iron*), logam sekitar membelokkannya (*soft iron*) |

GPS tidak bisa menggantikan kompas. *Bearing* dari GPS adalah arah **berjalan**, bukan arah kamera.

### Yang disediakan sistem

| Hal | Android | iOS |
|---|---|---|
| Orientasi gabungan | `TYPE_ROTATION_VECTOR` | `CMDeviceMotion` |
| Sumbu acuan | Timur, utara **magnetik**, atas | Utara magnetik, barat, atas |
| Utara sebenarnya | Dihitung dengan `GeomagneticField` | `CLHeading`, butuh lokasi, negatif berarti tidak sah |
| Perkiraan galat arah | Angka kelima, dalam radian, −1 jika tidak ada | `headingAccuracy` dalam derajat |
| Waktu bacaan | Nanodetik sejak HP menyala | Detik sejak HP menyala |

Dokumentasi `SensorEvent` menyebut sumbu Y menunjuk utara magnetik. Ini menjawab pertanyaan lama di ADR-012.

`TYPE_GAME_ROTATION_VECTOR` tidak dipakai, karena acuannya bukan utara.

### Perbandingan pilihan

| Pilihan | Versi, lisensi | Penilaian |
|---|---|---|
| **Kode native sendiri** | - | **Diusulkan.** Memberi orientasi, status akurasi, waktu, dan deklinasi. Tanpa paket baru |
| `flutter_rotation_sensor` | 0.4.1, MIT | Orientasi dan waktu ada. Perubahan status akurasi Android dibuang, dan galat arah iOS selalu −1. "True north" di Android sebenarnya magnetik |
| `sensors_plus` | 7.1.1, BSD-3 | Hanya data mentah, jadi penggabungan harus dibuat sendiri |
| `flutter_compass` | 0.8.1, MIT | Rilis terakhir November 2024. Tidak memberi sudut ke bawah |
| Penggabungan sensor sendiri | - | Ditolak. Sistem sudah melakukannya |

Kode native ini kecil. Proyek juga sudah punya kode native sendiri untuk menyimpan berkas.

**Filter lain.** *Complementary filter*, Kalman, Madgwick, dan Mahony adalah cara menggabungkan sensor mentah. Semuanya baru relevan kalau orientasi dari sistem terbukti buruk. Menghaluskan angka mengurangi getaran, tetapi tidak memperbaiki kompas yang menunjuk arah salah.

### Dari sensor ke arah bidik

Kamera belakang menghadap ke sumbu −z HP. Matriks putar `R` mengubahnya ke timur, utara, atas:

```text
v = R × (0, 0, −1) = (e, n, u)
sudut ke bawah = atan2(−u, √(e² + n²))
arah           = atan2(e, n)
```

Memutar HP dari tegak ke mendatar hanya memutar HP pada garis bidiknya, jadi hasilnya tidak berubah. Itulah alasan tidak memakai pitch dan roll.

### Tiga utara

```text
arah sebenarnya = arah magnetik + deklinasi      positif ke timur
arah grid       = arah sebenarnya − konvergensi
```

| Tempat | Deklinasi, WMM-2025 | Konvergensi TM-3 |
|---|---:|---:|
| Sabang | −0,57° | 0,08° |
| Jakarta | 0,65° | −0,03° |
| Sleman | 0,78° | −0,11° |
| Kupang | 1,01° | 0,16° |
| Merauke | 3,65° | −0,13° |

- Konvergensi dari PROJ, dari rumus, dan dari `Tm3Transformer` sama sampai tujuh angka desimal. Nilai terbesarnya di wilayah kerja 0,29°.
- Faktor skala TM-3 0,99990 sampai 1,00025. Pada jarak 10 m, bedanya paling besar 2,5 mm, jadi jarak tanah dan jarak grid boleh dianggap sama.
- **Tabel deklinasi HP bisa lama.** Emulator Android 17 memberi 0,55° di Sleman. Itu sama dengan WMM-2020, bukan WMM-2025. Selisihnya 0,23°, jauh lebih kecil daripada galat kompas.

## Bagian C. Kepekaan rumus

`d = h / tan θ`, jadi jarak makin peka saat bidikan makin mendatar. Tabel ini **hitungan**, dengan tinggi 1,5 m.

| Jarak | Sudut | Sudut salah 1° | Sudut salah 2° | Arah salah 10° | Arah salah 20° |
|---:|---:|---:|---:|---:|---:|
| 1 m | 56,3° | 0,04 m | 0,08 m | 0,17 m | 0,35 m |
| 2 m | 36,9° | 0,07 m | 0,15 m | 0,35 m | 0,69 m |
| 3 m | 26,6° | 0,14 m | 0,28 m | 0,52 m | 1,04 m |
| 5 m | 16,7° | 0,34 m | 0,72 m | 0,87 m | 1,74 m |
| 10 m | 8,5° | 1,35 m | 3,10 m | 1,74 m | 3,47 m |
| 20 m | 4,3° | 6,10 m | 17,52 m | 3,49 m | 6,95 m |

```mermaid
xychart-beta
  title "Galat jarak bila sudut salah 1 derajat (hitungan)"
  x-axis "Jarak (m)" [1, 2, 3, 5, 8, 10, 15, 20]
  y-axis "Galat (m)" 0 --> 7
  line [0.04, 0.07, 0.14, 0.34, 0.85, 1.35, 3.2, 6.1]
```

Yang terlihat:

1. Sampai sekitar 5 m, galat **arah** lebih besar daripada galat jarak.
2. Setelah 10 m, sudut salah sedikit saja merusak jaraknya.
3. Batas 100 m di layar `28:46080` tidak bisa dipertanggungjawabkan.
4. Galat GPS beberapa meter selalu ditambahkan di atas semua ini.

Penelitian lain menemukan kemiringan HP meleset beberapa derajat dan kompasnya 1° sampai 90° [P-14]. Itu HP lain, jadi tidak menggantikan pengujian sendiri.

## Bagian D. Alat uji

Aplikasinya ada di `experiments/sensor_lab/`, terpisah dari GeoMetric. Identitasnya berbeda, jadi data GeoMetric tidak tersentuh.

| Bagian | Isi |
|---|---|
| Tampilan langsung | Semua sensor, quaternion, matriks, tiga arah, sudut, jarak, umur bacaan, GPS |
| Rekam 10 detik | Rata-rata, median, sebaran, jeda, dan bacaan hilang. Arah memakai statistik melingkar |
| Potret | Lama memotret dan pergeseran bidikan selama itu |
| Bagikan CSV | Tiga berkas. Koordinat **tidak** ditulis |

Sudut dihitung dengan dua cara: dari orientasi gabungan dan dari accelerometer saja. Kalau keduanya berbeda jauh saat HP diam, ada yang salah.

### Yang sudah terbukti

| Pemeriksaan | Hasil |
|---|---|
| Tes rumus | 13 lulus |
| Emulator diberi nilai untuk arah 90° dan sudut 30° | Terbaca 90,00° dan 29,98° |
| Layar diputar mendatar | Arah tetap 90,02° |
| Rekaman 10 detik | 1.003 bacaan, jeda 10 ms, tidak ada yang hilang |
| Aplikasi ditutup | Keempat sensor berhenti |
| Simulator iOS | Melaporkan sensor "tidak ada", tanpa angka buatan |

Emulator hanya membuktikan jalur data dan arah sumbunya benar. Pembacaan sensor iOS yang sesungguhnya **belum** pernah dijalankan.

Satu pelajaran: setelah arah diubah mendadak, orientasi emulator masih meleset 3,8° empat detik kemudian. Jadi angka yang tampak tenang belum tentu sudah benar.

### HP fisik pertama

| Hal | Hasil pemeriksaan, 30 Desember 2026 |
|---|---|
| Perangkat | Xiaomi Redmi 12C (`22120RN86G`), Android 13, API 33, MediaTek MT6769 |
| Accelerometer | Ada, `sc7a20`. Mengirim data sekitar 50 kali per detik |
| Gyroscope | **Tidak ada** |
| Magnetometer | **Tidak ada**, jadi HP ini tidak punya kompas |
| Rotation vector | Terdaftar dari MediaTek, tetapi **semua isinya nol**. Lebih dari 1.000 bacaan diperiksa |
| GPS | Ada. Akurasi menurut HP sekitar 2 m saat diperiksa |

Akibatnya:

1. HP ini bisa menguji sudut dan jarak lewat accelerometer, tetapi **tidak bisa** menguji arah.
2. Posisi objek tidak bisa dihitung dengan HP ini, seberapa pun bagus sudutnya.
3. Menanyakan "apakah rotation vector ada" tidak cukup. Aplikasi harus memeriksa magnetometer dan menolak orientasi yang isinya nol.

Pemeriksaan ini juga menemukan cacat di alat uji: aliran sensor berhenti saat gyroscope tidak ada. Sekarang alat uji memakai accelerometer pada HP seperti ini, dan arahnya dikosongkan. Rekaman dimulai 5 detik setelah tombol ditekan, dan CSV disimpan otomatis.

### Rekaman yang tidak tersimpan

Lima rekaman uji A dilakukan di Redmi 12C, tetapi **tidak ada satu pun berkas CSV** di HP saat diperiksa.

| Yang diperiksa | Hasil |
|---|---|
| Folder data alat uji | Tidak ada folder `sesi-…` |
| Proses aplikasi | Masih proses yang sama, jadi tidak pernah tertutup paksa |
| Pesan galat di layar | Tidak ada |

**Penyebabnya belum dipastikan.** Dua dugaan: rekaman batal diam-diam karena layar mati, atau rekaman selesai tanpa tersimpan. Tidak ada angka dari rekaman itu yang dipakai di dokumen ini. Alat uji tidak diperbaiki lagi, karena produksi tidak memakainya.

## Bagian E. Panduan eksperimen

### Kriteria, ditetapkan sebelum mengukur

| Hal | Ketentuan |
|---|---|
| Satu rekaman | 10 detik, sekitar 500 bacaan |
| Pengulangan | 5 rekaman per keadaan, HP ditata ulang setiap kali. Uji A cukup 1 per posisi karena hanya memeriksa sumbu |
| Satuan hitung | Rata-rata satu **rekaman**. Bacaan dalam satu rekaman saling bergantung, jadi 500 bacaan bukan 500 bukti |
| Acuan | Meteran. Arah memakai dua titik di peta, bukan kompas HP |
| Rekaman gagal | Tetap disimpan dan dilaporkan beserta alasannya |

Dengan `e` = hasil dikurangi acuan, dan `n` = jumlah rekaman:

| Ukuran | Rumus |
|---|---|
| Bias | rata-rata `e`, tandanya dipertahankan |
| MAE | rata-rata nilai mutlak `e` |
| RMSE | akar dari rata-rata `e²` |
| Simpangan baku | sebaran `e` dengan pembagi `n − 1` |
| Galat terburuk | nilai mutlak `e` terbesar |
| Galat arah | selisih terpendek pada lingkaran, −180° sampai 180° |

| Uji | Diterima bila |
|---|---|
| A | Telentang ≥ 88°, telungkup ≤ −88°, tiga posisi berdiri di antara −2° dan 2° |
| C | MAE sudut ≤ 1° |
| D | MAE jarak ≤ 0,5 m untuk acuan sampai 5 m |
| E | MAE arah ≤ 10° di tempat terbuka |

Kelonggaran 2° di uji A untuk tonjolan kamera dan dinding yang tidak tegak sempurna. Uji A memeriksa sumbu, bukan ketelitian. Batas pemakaian ditentukan dari gabungan tinggi lensa, sudut, jarak, dan mutu sensor, bukan dari sudut saja.

### Langkah

Siapkan HP, meteran, selotip, dan penyangga. Pilih tanah datar yang aman, jauh dari kendaraan. 
Pasang alat uji dengan HP tersambung lewat USB:

```bash
cd experiments/sensor_lab && fvm flutter run --profile
```

| Uji | Cara | Acuan |
|---|---|---|
| **A Sumbu** | HP telentang, lalu telungkup di meja. Lalu berdiri dengan punggung menempel dinding: tegak, rebah ke kiri, rebah ke kanan. Di HP berkompas, bidik juga satu benda jauh dalam tiga posisi itu | Telentang 90°, telungkup −90°, berdiri 0°. Arah harus tetap |
| **B Diam** | Sandarkan HP, jangan disentuh, rekam 10 detik | Tidak perlu |
| **C Sudut** | Lensa sejauh `L` dari dinding. Tandai titik setinggi lensa, lalu titik `z` di bawahnya. Bidik titik bawah | `θ = atan(z / L)`. Untuk L = 2 m: 5° = 17,5 cm, 10° = 35,3 cm, 15° = 53,6 cm, 30° = 115,5 cm. Untuk L = 1 m: 45° = 100 cm, 60° = 173 cm |
| **D Jarak** | Ukur tinggi lensa. Bidik tanda di tanah pada 1, 2, 3, 5, 10 m, dan 20 m bila aman | Meteran, mendatar dari titik tepat di bawah lensa |
| **E Arah** | Berdiri di ujung jalan lurus sepanjang 100 m atau lebih, bidik ujung lainnya. Ulangi ke arah balik dan satu arah lain. Ulangi di samping mobil dan dengan casing | Arah sebenarnya dari koordinat kedua ujung di peta, bukan dari kompas HP |
| **F Gerak** | Rekam sambil berjalan pelan dan sambil menggoyang. Tekan Potret 10 kali saat diam dan 10 kali saat bergerak | Tidak perlu |
| **G Gabungan** | Memakai hasil D dan E | Hanya galat **relatif** terhadap HP. Galat koordinat mutlak butuh titik kontrol |
| **H Perangkat** | Terisi otomatis di setiap berkas | - |

Kolom **Catatan kondisi** diisi, misalnya "tegak", "dekat mobil", atau "casing magnet".

Setelah itu CSV dihitung menjadi rata-rata galat mutlak, RMSE, bias, keterulangan, dan galat terburuk.

### Status eksperimen

Semua uji fisik **Pending** dan masuk daftar kerja Phase 12.

| Uji | Yang sudah ada | Yang dibutuhkan di Phase 12 |
|---|---|---|
| A Sumbu | Rekaman tidak tersimpan | Ulangi di HP berkompas |
| B Diam | Belum | HP berkompas |
| C Sudut | Belum | HP apa pun yang punya accelerometer |
| D Jarak | Belum | HP apa pun yang punya accelerometer |
| E Arah | Belum | HP berkompas, dua titik acuan di peta |
| F Gerak | Lama memotret di emulator saja | HP berkompas |
| G Gabungan | Belum | Hasil uji E |
| H Perangkat | Redmi 12C sudah diperiksa | Minimal satu HP Android dan satu iPhone berkompas |

## Bagian F. Keputusan

Ada **dua status yang berbeda**, dan keduanya tidak boleh dicampur.

| Pertanyaan | Status | Artinya |
|---|---|---|
| Bolehkah perangkat lunaknya dibuat? | **CONDITIONAL GO** | Boleh, dengan batas di bawah dan tanda eksperimental |
| Apakah hasil ukurnya terbukti di lapangan? | **INSUFFICIENT EVIDENCE** | Belum. Tidak ada klaim ketelitian |

Batas sementara yang disetujui. Dasarnya hitungan di Bagian C, **bukan** hasil lapangan.

| Hal | Diterima | Dengan peringatan | Ditolak |
|---|---|---|---|
| Sudut ke bawah | 15° sampai 80° | 8,5° sampai kurang dari 15° | Selain itu |
| Jarak | Sampai 5 m | Lebih dari 5 sampai 10 m | Lebih dari 10 m |

- Kondisi yang paling ketat yang dipakai. Tinggi HP, GPS, arah, dan mutu sensor ikut dinilai.
- Batas kestabilan dan umur bacaan ditetapkan sebagai **kebijakan teknis sementara**, berstatus Pending Physical Validation.
- HP tanpa kompas diarahkan ke Posisi Saya. Tidak ada arah pengganti.
- Fitur ini **belum siap produksi** sebelum Phase 12 selesai.
- ADR-012 dan ADR-015 tetap Pending Validation.

**Syarat lulus di Phase 12**, ditulis sebelum mengukur supaya tidak disesuaikan dengan hasil:

| Ukuran | GO | CONDITIONAL GO |
|---|---|---|
| Galat sudut rata-rata, uji C | ≤ 1° | ≤ 2°, batas sudut dinaikkan |
| Galat jarak rata-rata sampai 5 m, uji D | ≤ 0,5 m | ≤ 1 m |
| Galat arah rata-rata di tempat terbuka, uji E | ≤ 10° | ≤ 20°, peringatan selalu tampil |

Lebih buruk dari itu berarti **NO-GO** untuk koordinat objek. Pilihan 3 di ADR-012 masih bisa dipakai: simpan posisi HP dengan catatan arah.

## Referensi

- Android, [SensorEvent](https://developer.android.com/reference/android/hardware/SensorEvent), [GeomagneticField](https://developer.android.com/reference/android/hardware/GeomagneticField), dan [jenis sensor](https://source.android.com/docs/core/interaction/sensors/sensor-types)
- Apple, [xMagneticNorthZVertical](https://developer.apple.com/documentation/coremotion/cmattitudereferenceframe/xmagneticnorthzvertical), [trueHeading](https://developer.apple.com/documentation/corelocation/clheading/trueheading), dan [headingAccuracy](https://developer.apple.com/documentation/corelocation/clheading/headingaccuracy)
- Paket: [flutter_rotation_sensor](https://pub.dev/packages/flutter_rotation_sensor), [sensors_plus](https://pub.dev/packages/sensors_plus), [flutter_compass](https://pub.dev/packages/flutter_compass)
- [P-14] dan pustaka lain: [referensi](references.md)
