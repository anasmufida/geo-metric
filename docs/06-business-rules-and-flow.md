# Aturan bisnis dan alur

## Bagian A. Materi belajar

**Stage 06 Business Rules dan Flow.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**Aturan bisnis** adalah kalimat yang harus selalu benar, apa pun layar atau teknologinya. **Business flow** adalah urutan kerja untuk mencapai tujuan. **Activity diagram** menggambar urutan itu beserta cabangnya.

### 2. Tujuan

Memisahkan "apa yang harus benar" dari "bagaimana layarnya", sehingga aturan tetap sama saat tampilan berubah.

### 3. Permasalahan yang diselesaikan

Aturan yang hanya ada di kepala akan ditulis berbeda di setiap layar. Contoh: hapus foto dari Peta mungkin mempertahankan bidang, sedangkan hapus dari Riwayat merusaknya.

### 4. Cara kerja

1. Cari kejadian penting: foto tersimpan, bidang tersimpan, foto dihapus.
2. Tanyakan apa yang tidak boleh terjadi pada tiap kejadian.
3. Tulis sebagai satu kalimat dengan alasan.
4. Tentukan penjaganya: UI memberi petunjuk, domain memutuskan, database menahan yang lolos.

### 5. Hubungan dengan GeoMetric

Contoh tiga lapis penjaga untuk "minimal tiga sudut":

| Lapisan | Peran |
|---|---|
| UI | Tombol Selesai nonaktif, teks "Pilih 1 titik lagi" (09.03) |
| Domain | Validasi menolak kurang dari tiga titik |
| Database | Menolak luas nol dan koordinat di luar rentang |

### 6. Contoh kasus sederhana

Perpustakaan punya aturan "buku yang dipinjam tidak dapat dipinjam orang lain". Aturan itu berlaku di loket, di mesin mandiri, dan di aplikasi. Loket boleh diganti, aturannya tetap.

### 7. Contoh teknis

BR-12 dan BR-15 dalam tindakan:

```text
Sebelum : bidang "Kebun Sleman", sudut 2 = (-7.700000, 110.351088), sumber foto "Saluran timur"
Aksi    : hapus foto "Saluran timur"
Sesudah : sudut 2 = (-7.700000, 110.351088), sumber foto = kosong
          luas tetap 9.597,78 m², laporan berisi tiga foto
```

New Flow memperlihatkan ini di 19.08: "Titik 2 dihapus. File asli tetap di galeri. Koordinat bidang sudah disalin."

### 8. Diagram

Enam activity diagram ada di Bagian B. Diagram berikut merangkum siapa yang menjaga aturan:

```mermaid
flowchart LR
  U["UI: mencegah"] --> D["Domain: memutuskan"]
  D --> B["Database: menahan"]
```

### 9. Alternatif pendekatan

| Bentuk aturan | Kelebihan | Kekurangan |
|---|---|---|
| Kalimat bernomor (dipilih) | Dapat dirujuk uji dan kode | Perlu disiplin |
| Hanya diagram | Mudah dilihat | Alasan tidak tercatat |
| Hanya di kode | Selalu terkini | Sulit dibahas dengan narasumber |

### 10. Kelebihan dan kekurangan

**Kelebihan:** setiap penolakan punya alasan. **Kekurangan:** 22 aturan tetap perlu diprioritaskan. Yang paling berdampak adalah BR-01, BR-03, BR-07, BR-12, dan BR-22.

### 11. Risiko dan keterbatasan

BR-04, sebagian BR-11, dan bagian batas BR-13 adalah usulan. Nilai ambang seperti 5 m juga belum diuji di lapangan.

### 12. Kesimpulan pembelajaran

Aturan bisnis yang baik dapat dibaca orang yang tidak bisa memprogram. Uji pemahaman Anda dengan menjelaskan mengapa bidang tidak rusak ketika fotonya dihapus.

## Bagian B. Rincian

## Aturan

| ID | Aturan | Alasan |
|---|---|---|
| BR-01 | Hitungan foto naik hanya setelah berkas dan data tersimpan | Hitungan palsu berarti bukti hilang |
| BR-02 | Satu jepretan berhasil = satu titik foto. Titik tetap ada walaupun bidang dibatalkan | Foto bernilai tanpa bidang |
| BR-03 | Posisi HP dan posisi sasaran disimpan terpisah | Asal estimasi dapat diperiksa |
| BR-04 | Bidikan di luar batas model tidak dapat disimpan sebagai estimasi | Jarak menjadi tidak terkendali |
| BR-05 | Koordinat yang dipakai: sasaran untuk offset, posisi HP untuk GPS. Sumber selalu ditampilkan | Pengguna tahu arti pin |
| BR-06 | Urutan ketukan menentukan urutan sudut. Aplikasi tidak mengurutkan ulang diam-diam | Urutan otomatis salah pada bidang cekung |
| BR-07 | Bidang butuh minimal tiga titik unik, tidak segaris, tidak bersilangan | Luas hanya bermakna untuk poligon sederhana |
| BR-08 | Ukuran dihitung ulang setiap perubahan, dibulatkan hanya saat tampil | Mencegah galat bertumpuk |
| BR-09 | Membatalkan sketsa tidak menghapus titik foto | Sketsa dan bukti berbeda |
| BR-10 | Edit dan snap hanya mengubah sudut terpilih. Sudut manual tidak punya akurasi GPS | Mencegah angka buatan |
| BR-11 | Nama bidang wajib, spasi tepi dibuang. Nama kembar boleh, identitas memakai ID | Nama berkas dan laporan |
| BR-12 | Bidang menyimpan salinan koordinat setiap sudut | Geometri tidak bergantung pada foto |
| BR-13 | Foto di dalam atau tepat di batas menjadi dokumentasi. Dokumentasi tidak otomatis menjadi sudut | Foto patok ada di batas |
| BR-14 | Menyembunyikan pin hanya mengubah tampilan | Data tetap ada |
| BR-15 | Menghapus titik foto tidak mengubah bidang. Foto keluar dari laporan berikutnya | Spesifikasi 09 |
| BR-16 | Menghapus bidang tidak menghapus foto. File galeri dihapus hanya bila pengguna mencentangnya | Tindakan tidak dapat dibatalkan |
| BR-17 | Detail, PDF, dan KMZ dibuat dari data tersimpan yang sama | Tidak ada dua versi angka |
| BR-18 | Peringatan "estimasi, bukan bukti legal" ada di detail dan laporan | Batas penggunaan |
| BR-19 | Sukses ekspor tampil setelah berkas selesai. Batal tidak mengubah bidang | Tidak ada berkas setengah jadi |
| BR-20 | Tanpa internet, data lokal tetap terbaca. Atribusi mengikuti basemap aktif | NFR-01, NFR-04 |
| BR-21 | Izin diminta saat fungsi dipakai dan penolakan punya jalan keluar | NFR-05 |
| BR-22 | Semua sudut satu bidang memakai satu zona TM-3 | Lihat dokumen 03 |

BR-13 (bagian "tepat di batas"), BR-04 (nilai batas), dan BR-11 (nama kembar) adalah rekomendasi. Sisanya berasal dari spesifikasi atau brief.

## Alur bisnis

```mermaid
flowchart LR
  A["Datang ke lokasi"] --> B{"Patok terjangkau?"}
  B -->|Ya| C["Foto di patok"]
  B -->|Tidak| D["Bidik dasar patok"]
  C --> E["Titik foto"]
  D --> E
  E --> F["Pilih titik sesuai keliling"]
  G["Gambar di peta"] --> H{"Poligon valid?"}
  F --> H
  H -->|Tidak| I["Perbaiki"]
  I --> H
  H -->|Ya| J["Beri nama, simpan"]
  J --> K["Riwayat"]
  K --> L["PDF, KMZ, QR"]
```

## Aktivitas

### 5.1 Foto Geotag, Posisi Saya

```mermaid
flowchart TD
  A([Mulai]) --> B{"Izin kamera dan lokasi?"}
  B -->|Ditolak| C["27.01 / 27.04"]
  B -->|Ya| D["Aliran posisi berjalan"]
  D --> E{"Posisi baru dan cukup akurat?"}
  E -->|Belum| D
  E -->|Ya| F["Tekan rana"]
  F --> G["Kunci posisi dan waktu"]
  G --> H["Tulis berkas"]
  H --> I{"Berhasil?"}
  I -->|Tidak| J["Pesan gagal, hitungan tetap"]
  I -->|Ya| K["Simpan data titik"]
  K --> L{"Berhasil?"}
  L -->|Tidak| M["Hapus berkas"] --> J
  L -->|Ya| N["Hitungan + 1"]
  J --> O{"Foto lagi?"}
  N --> O
  O -->|Ya| D
  O -->|Tidak| P([Selesai])
```

### 5.2 Estimasi Objek

```mermaid
flowchart TD
  A["Atur tinggi HP"] --> B["Bidik dasar patok"]
  B --> C{"Sensor tersedia?"}
  C -->|Tidak| D["Tawarkan Posisi Saya"]
  C -->|Ya| E{"Depresi dan jarak dalam batas?"}
  E -->|Tidak| F["04.03 Bidik ulang"] --> B
  E -->|Ya| G["Jepret"]
  G --> H["d = h / tan(depresi)"]
  H --> I["Geser posisi HP sejauh d ke arah azimut"]
  I --> J["Simpan posisi HP, sasaran, dan bahan hitung"]
```

### 5.3 dan 5.4 Buat Bidang

```mermaid
flowchart TD
  A["01.03"] --> B{"Metode"}
  B -->|Titik foto| C["Ketuk pin"]
  B -->|Manual| D["Ketuk peta, geser, snap"]
  C --> E["Perbarui sketsa dan ukuran"]
  D --> E
  E --> F{"Selesai ditekan?"}
  F -->|Belum| B2["Lanjut atau urungkan"] --> E
  F -->|Ya| G{"BR-07 lolos?"}
  G -->|Tidak| H["Tunjukkan masalah"] --> E
  G -->|Ya| I["Isi nama"]
  I --> J["Simpan bidang, sudut, dan tautan foto dalam satu transaksi"]
```

### 5.5 Hapus titik foto

```mermaid
flowchart TD
  A["Hapus titik"] --> B["Tampilkan bidang yang memakai"]
  B --> C{"Lanjut?"}
  C -->|Batal| D["Tidak ada perubahan"]
  C -->|Ya| E["Transaksi: hapus titik dan tautan,<br/>sumber sudut menjadi kosong"]
  E --> F{"Hapus file galeri dicentang?"}
  F -->|Ya| G["Hapus file galeri"]
  F -->|Tidak| H["Hapus salinan internal saja"]
  G --> H
  H --> I["Bidang tetap sama"]
```

### 5.6 Ekspor

```mermaid
flowchart TD
  A["Pilih format"] --> B["Baca bidang tersimpan"]
  B --> C["Buat berkas sementara"]
  C --> D{"Berhasil?"}
  D -->|Tidak| E["Hapus sementara, pesan galat"]
  D -->|Ya| F["Ganti nama menjadi berkas final"]
  F --> G["24.02 Siap dibagikan"]
  C -->|Batal| E
```

## Aliran data

```mermaid
flowchart LR
  U((Pengguna)) --> P1["Rekam titik"]
  GPS[/GNSS dan sensor/] --> P1
  P1 --> S1[(Titik foto)]
  P1 --> F1[(Berkas foto)]
  S1 --> P2["Susun bidang"]
  U --> P2
  P2 --> P3["Hitung dan validasi"]
  P3 --> S2[(Bidang dan sudut)]
  S2 --> P4["Buat laporan"]
  F1 --> P4
  P4 --> O[/PDF dan KMZ/]
```

## Referensi

Sumber internal: spesifikasi v1.0 bagian 04–10 dan New Flow. Aturan bertanda rekomendasi menunggu keputusan Anda.
