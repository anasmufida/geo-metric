# Analisis alur New Flow

Dokumen ini menelusuri setiap tugas dari awal sampai selesai: urutan layar, tombol yang membingungkan, jalan buntu, dan arah kembali. Sumbernya prototipe Figma New Flow (`28:44828`).

Status per 27 Desember 2026: **kelompok A (A1–A6) sudah diterapkan di Figma** atas persetujuan Anda. **Kelompok B dan C ditunda** dan belum diterapkan.

Tabel ringkasan memakai keadaan terbaru. Bagian "Rincian tiap tugas" menjelaskan masalah seperti saat dianalisis, supaya alasan setiap perubahan tetap terbaca. Kalimat yang diberi tanda **(selesai, A…)** sudah diperbaiki.

## Cara menilai

Setiap langkah diuji dengan empat pertanyaan:

1. Apakah nama tombol sama dengan yang terjadi?
2. Apakah tombol utama adalah langkah yang paling wajar berikutnya?
3. Apakah tombol kembali membawa ke tempat asal, tanpa menyimpan diam-diam?
4. Setelah selesai, apakah pengguna tahu hasilnya dan berada di tempat yang tepat?

## Ringkasan per tugas

| Tugas | Jalur utama | Penilaian |
|---|---|---|
| Foto geotag, posisi HP | 03.01 → 03.02 → 07.04 → 07.06 → 07.08 → 03.03 → 09.01 | Baik. Kamera tetap terbuka, jumlah foto terlihat |
| Foto geotag, estimasi objek | 03.01 → 04.01 → 04.05 → 04.01 (Foto Lagi) → 09.01 | Baik setelah A3 |
| Buat bidang dari foto | 01.03 → 09.01 → 09.05 → 16.06 → 17.01 | Baik. Batal selalu dikonfirmasi |
| Gambar manual | 01.03 → 13.01 → 13.05 → 13.09 → 17.04 | Baik, tetapi mode geser membingungkan (B1, B2) |
| Ganti peta dasar | layar asal → 02.08 → layar asal | Baik untuk satelit setelah A2. Peta jalan punya catatan |
| Lihat dan ubah bidang | 18.02 → 17.01 → 17.08 → 17.09 | Baik setelah A6 |
| Hapus titik atau bidang | 06.01 → 19.01 → 19.07 | Baik setelah A1 dan A5. Centang file asli masih membuka dialog kedua (B6) |
| Ekspor | 17.01 → 24.01 → 24.02 → 24.05 → 17.01 | Baik setelah A4 |

## Rincian tiap tugas

### 1. Foto geotag

```mermaid
flowchart LR
  A["01.02 Peta"] --> B["03.01 Pilih posisi"]
  B -->|Posisi Saya| C["03.02 Kamera"]
  C -->|jepret| D["07.04 sampai 03.03"]
  D -->|Buat Bidang| E["09.01"]
  D -->|kembali| A
  B -->|Estimasi Objek| F["04.01 Bidik"]
  F -->|jepret| G["04.05 Tersimpan"]
  G -->|Foto Lagi, tombol utama| F
  G -->|Buat Bidang, tombol kecil| E
```

- Sesi kamera berurutan sudah jelas. Keluar dari kamera tidak membuang foto.
- **(selesai, A3)** Pada 04.05 baru ada satu foto dari sesi itu, tetapi tombol utamanya "Buat Bidang". Bidang butuh minimal tiga titik (BR-07).
- Ikon GPS pada kamera dan label "GPS ± 3 m" pada peta membuka 27.05 "Mencari lokasi", padahal GPS sudah aktif.

### 2. Titik foto

- Pada 06.xx, tiga tempat membuka foto penuh yang sama: baris foto, baris tanggal, dan chip "Buka foto".
- "Lihat pada peta" di foto penuh kembali ke 06.xx. Bila berulang, pengguna berputar di dua layar. Di aplikasi, tombol ini cukup menutup foto penuh.

### 3. Buat bidang

- 09.xx: kembali membuka konfirmasi 09.06, dan "Selesai" baru aktif setelah tiga titik. Ini sudah tepat.
- "Buat Bidang dari Titik Ini" membuka sesi dengan titik itu sudah terpilih. Ini juga tepat.
- 13.xx memakai "Tempel ke foto" untuk **membuka daftar foto**, sedangkan 14.xx memakainya untuk **langsung menerapkan**. Satu label, dua arti.
- 14.xx: tombol kembali, gambar kecil, baris foto, dan tombol utama semuanya menuju 13.05. Tidak jelas mana yang membatalkan geseran.
- **(selesai, A2)** 02.08 dibuka dari sesi menggambar, tetapi "Pilih satelit" selalu menuju 01.02. Sketsa terlihat hilang.

### 4. Riwayat dan hapus

- **(selesai, A1)** Di belakang dialog hapus, pin dan bidang masih dapat diketuk dan membawa pengguna keluar dari dialog.
- **(selesai, A1)** Kartu "Periksa sebelum menghapus" dan "Bidang belum disimpan" diam-diam berfungsi sebagai tombol kembali.
- Mencentang "Hapus juga file dari galeri HP" membuka dialog kedua. Sebuah centang seharusnya hanya berubah di tempat.
- **(selesai, A5)** 19.11 "Tutup" menuju peta, sementara pengguna datang dari Riwayat atau titik foto.
- Pada 18.05 dan 18.06, kartu keterangan juga dapat diketuk dan menuju peta, berbeda dari tombol utama 18.05.

### 5. Ekspor

- **(selesai, A4)** "Simpan ke perangkat" menuju 01.02 tanpa pesan berhasil. Pengguna tidak tahu berkasnya tersimpan di mana.
- **(selesai, A4)** Semua pilihan pada 24.06 juga berakhir di 01.02. Layar ini milik Android, jadi di aplikasi pengguna cukup kembali ke layar asalnya.

### 6. Izin, jaringan, dan panduan

- 27.01 punya "Buka pengaturan" yang tidak terhubung. Wajar, karena tujuannya pengaturan Android.
- 27.04 hanya menawarkan "Buka Riwayat", bukan cara mengizinkan kamera.
- 27.05 menawarkan "Lihat posisi saya" saat posisi belum ada.
- Panduan 01.07 hanya dapat dibuka dari tengah sesi memilih titik, bukan dari awal.

## Usulan perbaikan

### Kelompok A: membuat pengguna tersesat atau kehilangan konteks (sudah diterapkan)

| Kode | Layar | Sebelumnya | Sekarang di Figma |
|---|---|---|---|
| A1 | 09.06, 13.10, 17.08, 18.08–18.10, 19.01–19.06, 19.11 | Latar dan kartu keterangan dapat diketuk | Hanya tombol dan centang pada dialog yang bekerja. Panah pada baris foto 19.01–19.04 disembunyikan |
| A2 | 02.08 | Selalu ke 01.02 | Pilihan satelit kembali ke layar asal |
| A3 | 04.05, 04.06 | "Buat Bidang" menjadi tombol utama | "Foto Lagi" menjadi tombol utama, "Buat Bidang" menjadi tombol kedua |
| A4 | 24.02–24.04, 24.06 | Ke peta tanpa kabar | "Simpan" membuka layar baru 24.05 "Berkas tersimpan", lalu kembali ke layar tempat ekspor dimulai. 24.06 hanya kembali |
| A5 | 19.11 | "Tutup" ke peta | "Tutup" ke Riwayat 18.01 |
| A6 | 17.08 | "Simpan" ke Riwayat | "Simpan" ke detail bidang 17.09. Tombol "Riwayat" di 17.09 kini ke 18.07 supaya nama baru tetap terlihat |

**Penyesuaian saat diterapkan**

- **24.05 adalah satu layar tambahan**, sehingga New Flow kini 116 layar. Tanpa layar itu pesan "Berkas tersimpan" tidak punya tempat. Ekspor dapat dimulai dari detail atau laporan, jadi pengguna kembali ke tempat ia memulainya.
- **24.06 tidak menampilkan "Berkas tersimpan".** Layar itu milik Android, dan aplikasi tidak selalu tahu pengguna jadi menyimpan atau tidak.
- Supaya "kembali" tidak berputar, tombol "Pilih peta dasar" di 27.08 dan label OpenStreetMap di 02.04 kini juga kembali ke 02.08.

**Batas prototipe**

- Memilih peta jalan tetap membuka contoh 02.04, dari mana pun asalnya. Figma tidak punya gambar peta jalan untuk setiap layar menggambar. Di aplikasi, hanya latar peta yang berganti.
- Setelah 19.11, Riwayat 18.01 masih memperlihatkan empat titik karena datanya contoh tetap. Di aplikasi, titik yang dihapus harus hilang.

### Kelompok B: tombol ganda atau bermakna dua (ditunda)

| Kode | Layar | Sekarang | Usulan |
|---|---|---|---|
| B1 | 13.01–13.05 | "Tempel ke foto" membuka daftar | Ganti menjadi "Pilih titik foto" |
| B2 | 14.01–14.04 | Empat jalan ke hasil yang sama | Tombol utama "Simpan posisi". Baris foto untuk menempel. Kembali membatalkan geseran |
| B3 | 02.04 | "Satelit" dan "Kembali ke peta" sama-sama ke 01.02 | Hapus "Satelit" |
| B4 | 06.01–06.07 | Tiga jalan ke foto penuh | Sisakan baris foto, hapus chip "Buka foto" dan tautan tanggal |
| B5 | 18.05, 18.06 | Kartu keterangan dapat diketuk | Kartu hanya keterangan |
| B6 | 19.01–19.04 | Centang membuka dialog kedua | Centang berubah di tempat |

### Kelompok C: jalan yang belum ada (ditunda)

| Kode | Layar | Sekarang | Usulan |
|---|---|---|---|
| C1 | 01.03 | Panduan tidak punya jalan masuk awal | Tambah tombol bantuan pada pilihan metode |
| C2 | 27.04 | Tidak ada cara mengizinkan kamera | Tambah "Buka pengaturan" seperti 27.01 |
| C3 | 01.02, 03.02, 07.xx | GPS aktif membuka "Mencari lokasi" | Buka 02.01 bila GPS sudah aktif |
| C4 | 27.05 | "Lihat posisi saya" sebelum ada posisi | Ganti menjadi "Buka peta" |

**Rekomendasi berikutnya:** B1 dan B2, karena keduanya menyangkut sketsa yang sedang digeser.

## Dampak bagi Flutter

- **A1 dan B6** selesai sendiri bila memakai `showDialog` atau `showModalBottomSheet`. Latar modal memang tidak meneruskan ketukan.
- **A2, A4, A5, dan A6** berarti memakai `context.pop()` ke layar asal, bukan `go('/map')`.
- **B2** membutuhkan salinan posisi lama sebelum digeser, supaya kembali dapat membatalkan.

## Latihan

Pilih A4. Ceritakan apa yang dilakukan pengguna di lapangan pada rancangan lama, ketika setelah menekan Simpan ia hanya melihat peta. Bandingkan jawaban Anda dengan pertanyaan nomor 4 di atas.
