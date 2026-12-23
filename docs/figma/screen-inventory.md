# Inventaris layar New Flow

Sumber: Figma "Apps GIS", halaman **New Flow** (`28:44828`). Jumlah frame dibaca langsung lewat Figma MCP: **119 layar** dan **22 label kelompok**, semuanya 390 × 844. Awalnya ada 117 layar. Atas permintaan Anda, 25.01 Pengaturan dan 25.06 Tentang dihapus pada 27 Desember 2026. Setelah itu 24.05 ditambahkan untuk pesan "Berkas tersimpan" (usulan A4), dan 00.01 sampai 00.03 Splash pada 28 Desember 2026.

Isi tabel dibuat dari ekspor `GeoMetric-UI.json`. Pada 27 Desember 2026 nama 84 layar diseragamkan di Figma menjadi bentuk **Tugas / Keadaan**, dan kolom Nama di bawah mengikuti nama baru. Nomor layar tidak berubah. Beberapa istilah di layar juga disamakan, sehingga ekspor JSON tidak lagi sama persis dengan Figma. Dua layar yang dihapus sudah dikeluarkan dari tabel. Relasi prototipe diambil dari ekspor itu dan tidak dibandingkan satu per satu dengan file langsung.

Semua layar sudah dilihat sebagai gambar pada skala kecil. Teks, struktur, dan prototipenya juga dibaca. Materi cara membaca desain ada di [README.md](README.md).

## Cara membaca

- **Entry/Exit**: ID layar yang mengarah ke atau dituju dari layar itu. Daftar panjang dipotong, sisanya ditulis `(+n)`. Kolom Exit layar yang terkena usulan A1–A6 sudah diperbarui. Kolom Entry layar lain masih memuat hitungan sebelum A1–A6, sehingga bisa sedikit lebih banyak dari keadaan sekarang.
- **Jenis**: Root (tab), Halaman, Sheet, Dialog, Variasi (keadaan lain dari layar yang sama), Sistem.
- **Widget Flutter**: usulan nama, belum disetujui.

## Kesimpulan utama

116 frame **bukan** 116 halaman Flutter. Frame itu dapat diwakili 25 widget layar, sheet, atau dialog, ditambah satu share sheet milik Android.

| Widget Flutter (usulan) | Jumlah frame | Frame |
|---|---:|---|
| ParcelFromPhotosPage | 17 | 09.01, 09.02, 09.03, 09.07, 09.08, 09.09, 10.01, 10.02, 10.03, 10.04, 10.05, 09.04, 09.05, 10.06, 10.07, 10.08, 09.10 |
| HistoryPage | 11 | 18.01, 18.03, 18.02, 18.07, 18.04, 18.05, 18.06, 19.07, 19.08, 19.09, 19.10 |
| DeleteConfirmDialog | 10 | 18.08, 18.09, 18.10, 19.01, 19.02, 19.03, 19.04, 19.05, 19.06, 19.11 |
| ParcelDigitizePage | 9 | 13.01, 13.02, 13.03, 13.04, 13.05, 14.01, 14.02, 14.03, 14.04 |
| ReportPreviewPage | 8 | 23.02, 23.04, 23.10, 14.07, 23.03, 23.05, 23.11, 14.08 |
| PhotoDetailPage | 7 | 04.05, 04.06, 04.08, 05.04, 05.06, 05.08, 05.10 |
| MapPage | 6 | 01.02, 02.01, 02.02, 02.03, 02.04, 04.07 |
| SystemStatusView | 6 | 27.01, 27.02, 27.03, 27.04, 27.05, 27.08 |
| CapturePage | 5 | 03.02, 07.04, 07.06, 07.08, 03.03 |
| ParcelDetailSheet | 5 | 11.10, 17.01, 14.06, 17.04, 17.09 |
| OffsetCapturePage | 4 | 04.01, 04.02, 04.03, 04.04 |
| SaveParcelSheet | 4 | 11.08, 16.06, 14.05, 13.09 |
| PhotoPointSheet | 4 | 06.01, 06.03, 06.05, 06.07 |
| ExportSheet | 5 | 24.01, 24.02, 24.03, 24.04, 24.05 |
| GuidePage | 3 | 01.07, 01.08, 01.09 |
| DiscardDraftDialog | 2 | 09.06, 13.10 |
| HomePage | 1 | 01.01 |
| BasemapSheet | 1 | 02.08 |
| CaptureModeSheet | 1 | 03.01 |
| ParcelMethodSheet | 1 | 01.03 |
| VertexEditorPage | 1 | 13.06 |
| PhotoSnapPage | 1 | 02.10 |
| RenameParcelSheet | 1 | 17.08 |
| TechnicalNotesPage | 1 | 23.12 |
| AccuracyNotePage | 1 | 16.05 |
| Share sheet Android | 1 | 24.06 |

Jenis frame: Variasi 51, Halaman 28, Sheet 20, Dialog 12, Root 4, Sistem 1.

## Beranda

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 00.01 | Splash / Native | Tampil dari sistem sebelum Flutter siap. | - | 00.02 | Sistem | Memuat | Splash bawaan Android dan iOS | `81:7609` |
| 00.02 | Splash / Memuat | Memuat data dan menyusun Beranda di belakang layar. | 00.01 | 00.03 | Sistem | Memuat | SplashPage | `81:7593` |
| 00.03 | Splash / Siap | Bar penuh, lalu memudar ke Beranda. | 00.02 | 01.01 | Variasi 00.02 | Success | SplashPage | `81:7619` |
| 01.01 | Beranda | Pilih Foto Geotag atau Buat Bidang. Ketuk peta kecil untuk masuk ke peta survei. | 01.02, 18.01, 18.02, 18.03, 18.04, 18.05 (+2) | 18.01, 01.02, Position=Moving, 03.01, 01.03 | Root | Success, berisi data | HomePage | `28:44829` |

## Peta

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 01.02 | Peta survei | Lihat pin dan bidang, ganti peta dasar, atau mulai salah satu dari dua aktivitas. | 01.01, 18.01, 07.04, 07.06, 07.08, 03.03 (+34) | 01.01, 18.01, 17.01, 06.01, 06.03, 06.05 (+9) | Root | Success, berisi data | MapPage | `28:44862` |
| 04.07 | Peta / Estimasi objek | Bedakan lokasi perangkat dari estimasi posisi objek. Tinjau tinggi, sudut dan arah bidik. | 04.05, 04.06, 04.08 | 17.01, 06.01, 06.03, 06.05, 06.07, 27.05 (+10) | Variasi | Success, ada titik offset | MapPage | `28:46226` |
| 02.01 | Peta / Posisi saya | Atur tampilan peta tanpa mengubah isi survei. | 01.02, 04.05, 04.06, 04.07, 04.08, 02.02 (+4) | 17.01, 06.01, 06.03, 06.05, 06.07, 03.01 | Sheet | GPS siap, posisi saya | MapPage | `28:45073` |
| 02.02 | Peta / Perbesar bidang | Atur tampilan peta tanpa mengubah isi survei. | 01.02, 04.07, 17.01, 17.04, 17.09, 02.03 | 17.01, 06.01, 06.03, 06.05, 06.07, 27.05 (+8) | Variasi | Zoom ke bidang | MapPage | `28:45127` |
| 02.03 | Peta / Pin disembunyikan | Atur tampilan peta tanpa mengubah isi survei. | 01.02, 04.07, 02.02, 01.08, 01.09 | 17.01, 27.05, 02.02, 02.01, 02.08, 01.02 (+4) | Variasi | Pin disembunyikan | MapPage | `28:45187` |
| 02.04 | Peta / Jalan | Atur tampilan peta tanpa mengubah isi survei. | 02.08 | Kembali, 17.01, 06.01, 06.03, 06.05, 06.07 (+3) | Variasi | Basemap jalan | MapPage | `28:45227` |
| 02.08 | Peta / Pilih peta dasar | Atur tampilan peta tanpa mengubah isi survei. | 01.02, 04.07, 09.01, 09.02, 09.03, 09.04 (+27) | 06.01, 06.03, 06.05, 06.07, Kembali, 02.04, 27.08 | Sheet | Pilihan basemap | BasemapSheet | `28:45295` |

## Foto Geotag

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 03.01 | Foto Geotag / Pilih posisi | Tentukan apakah koordinat mewakili posisi HP atau estimasi sasaran. | 01.01, 01.02, 04.01, 04.02, 04.03, 04.04 (+7) | 17.01, 06.01, 06.03, 06.05, 06.07, 03.02 (+2) | Sheet | Initial | CaptureModeSheet | `28:45461` |
| 03.02 | Foto Geotag / Ambil foto | Rekam foto GPS tanpa meninggalkan sesi kamera. Periksa hitungan titik yang sudah tersimpan. | 03.01, 03.03 | Kembali, 18.01, 07.04, 27.05 | Halaman | Siap memotret, 0 tersimpan | CapturePage | `28:45513` |
| 07.04 | Foto Geotag / 1 tersimpan | Rekam foto GPS tanpa meninggalkan sesi kamera. Periksa hitungan titik yang sudah tersimpan. | 03.02 | 01.02, 09.01, 18.01, 07.06, 27.05 | Variasi | Success, 1 tersimpan | CapturePage | `28:46532` |
| 07.06 | Foto Geotag / 2 tersimpan | Rekam foto GPS tanpa meninggalkan sesi kamera. Periksa hitungan titik yang sudah tersimpan. | 07.04 | 01.02, 09.01, 18.01, 07.08, 27.05 | Variasi | Success, 2 tersimpan | CapturePage | `28:46609` |
| 07.08 | Foto Geotag / 3 tersimpan | Rekam foto GPS tanpa meninggalkan sesi kamera. Periksa hitungan titik yang sudah tersimpan. | 07.06 | 01.02, 09.01, 18.01, 03.03, 27.05 | Variasi | Success, 3 tersimpan | CapturePage | `28:46693` |
| 03.03 | Foto Geotag / 4 tersimpan | Empat titik pada contoh telah tersimpan. Lanjut mengambil foto atau pilih pin untuk bidang. | 07.08 | 01.02, 03.02, 09.01 | Variasi | Jeda sesi, 4 tersimpan | CapturePage | `28:45570` |

## Estimasi Objek

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 04.01 | Estimasi objek / Bidik | Bedakan lokasi perangkat dari estimasi posisi objek. Tinjau tinggi, sudut dan arah bidik. | 03.01, 04.02, 04.03, 04.04, 04.05, 04.08 | 03.01, 04.03, 04.04, 04.02, 27.03, 04.05 | Halaman | Siap membidik | OffsetCapturePage | `28:46008` |
| 04.02 | Estimasi objek / Ubah tinggi HP | Bedakan lokasi perangkat dari estimasi posisi objek. Tinjau tinggi, sudut dan arah bidik. | 04.01, 04.03, 04.04, 04.06 | 03.01, 04.03, 04.04, 04.01, 27.03, 04.06 | Variasi | Tinggi HP diubah | OffsetCapturePage | `28:46044` |
| 04.03 | Estimasi objek / Bidikan tidak valid | Ubah sudut bidikan hingga jarak dapat diestimasi. Jangan memakai estimasi yang tidak valid. | 04.01, 04.02, 04.04 | 03.01, 04.01, 04.04, 04.02 | Variasi | Invalid offset | OffsetCapturePage | `28:46080` |
| 04.04 | Estimasi objek / Kamera lebar | Bedakan lokasi perangkat dari estimasi posisi objek. Tinjau tinggi, sudut dan arah bidik. | 04.01, 04.02, 04.03 | 03.01, 04.03, 04.01, 04.02, 27.03, 04.05 | Variasi | Rasio kamera lain | OffsetCapturePage | `28:46116` |
| 04.05 | Estimasi objek / Tersimpan, HP 1,50 m | Bedakan lokasi perangkat dari estimasi posisi objek. Tinjau tinggi, sudut dan arah bidik. | 04.01, 04.04 | 04.07, 02.01, 04.01, 09.01 | Halaman | Success, titik tersimpan | PhotoDetailPage | `28:46152` |
| 04.06 | Estimasi objek / Tersimpan, HP 1,60 m | Bedakan lokasi perangkat dari estimasi posisi objek. Tinjau tinggi, sudut dan arah bidik. | 04.02 | 04.07, 02.01, 04.02, 09.01 | Halaman | Success, titik tersimpan | PhotoDetailPage | `28:46189` |
| 04.08 | Estimasi objek / Detail | Bedakan lokasi perangkat dari estimasi posisi objek. Tinjau tinggi, sudut dan arah bidik. | 04.07, 18.03 | Kembali, 02.01, 04.01, 04.07, 09.01, 19.05 (+1) | Halaman | Success, detail offset | PhotoDetailPage | `28:46288` |

## Titik foto

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 06.01 | Peta / Titik foto 1 | Periksa sumber dan posisi foto pada peta atau lihat dokumentasi penuh. | 01.02, 18.01, 03.01, 04.07, 09.06, 13.10 (+32) | 17.01, 06.03, 06.05, 06.07, 01.02, 05.04 (+2) | Sheet | Success, ringkasan titik | PhotoPointSheet | `28:45630` |
| 05.04 | Foto penuh / Titik 1 | Periksa sumber dan posisi foto pada peta atau lihat dokumentasi penuh. | 13.06, 02.10, 06.01, 19.01, 23.02, 23.03 (+7) | Kembali, 06.01 | Halaman | Success, foto penuh | PhotoDetailPage | `28:45928` |
| 06.03 | Peta / Titik foto 2 | Periksa sumber dan posisi foto pada peta atau lihat dokumentasi penuh. | 01.02, 18.01, 03.01, 04.07, 09.06, 13.10 (+32) | 17.01, 06.01, 06.05, 06.07, 01.02, 05.06 (+2) | Sheet | Success, ringkasan titik | PhotoPointSheet | `28:45684` |
| 05.06 | Foto penuh / Titik 2 | Periksa sumber dan posisi foto pada peta atau lihat dokumentasi penuh. | 13.06, 02.10, 06.03, 19.02, 23.02, 23.03 (+7) | Kembali, 06.03 | Halaman | Success, foto penuh | PhotoDetailPage | `28:45946` |
| 06.05 | Peta / Titik foto 3 | Periksa sumber dan posisi foto pada peta atau lihat dokumentasi penuh. | 01.02, 18.01, 03.01, 04.07, 09.06, 13.10 (+32) | 17.01, 06.01, 06.03, 06.07, 01.02, 05.08 (+2) | Sheet | Success, ringkasan titik | PhotoPointSheet | `28:45738` |
| 05.08 | Foto penuh / Titik 3 | Periksa sumber dan posisi foto pada peta atau lihat dokumentasi penuh. | 13.06, 02.10, 06.05, 19.03, 23.02, 23.03 (+7) | Kembali, 06.05 | Halaman | Success, foto penuh | PhotoDetailPage | `28:45964` |
| 06.07 | Peta / Titik foto 4 | Periksa sumber dan posisi foto pada peta atau lihat dokumentasi penuh. | 01.02, 18.01, 03.01, 04.07, 09.06, 13.10 (+30) | 17.01, 06.01, 06.03, 06.05, 01.02, 05.10 (+2) | Sheet | Success, ringkasan titik | PhotoPointSheet | `28:45792` |
| 05.10 | Foto penuh / Titik 4 | Periksa sumber dan posisi foto pada peta atau lihat dokumentasi penuh. | 13.06, 02.10, 06.07, 19.04, 23.02, 23.03 (+3) | Kembali, 06.07 | Halaman | Success, foto penuh | PhotoDetailPage | `28:45982` |

## Buat Bidang

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 01.03 | Buat Bidang / Pilih metode | Pilih sumber batas. Gunakan titik foto yang tersedia atau tandai sudut secara manual. | 01.01, 01.02, 04.07, 02.02, 02.03, 02.04 | 09.01, 13.01, Kembali | Sheet | Initial | ParcelMethodSheet | `29:57838` |

## Dari Titik Foto

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 09.01 | Pilih Titik / Mulai | Susun pin sesuai keliling bidang. Pastikan batas benar sebelum menyimpan. | 07.04, 07.06, 07.08, 03.03, 04.05, 04.06 (+8) | Kembali, 01.07, 09.02, 09.07, 09.08, 09.09 (+1) | Halaman | Initial, 0 titik | ParcelFromPhotosPage | `28:46947` |
| 09.02 | Pilih Titik / 1 | Susun pin sesuai keliling bidang. Pastikan batas benar sebelum menyimpan. | 09.01, 09.03, 10.01, 10.03, 06.01 | 09.06, 01.07, 09.01, 09.03, 10.01, 10.03 (+1) | Variasi | Belum cukup titik | ParcelFromPhotosPage | `28:47009` |
| 09.03 | Pilih Titik / 1 · 2 | Susun pin sesuai keliling bidang. Pastikan batas benar sebelum menyimpan. | 09.02, 09.04, 09.07, 10.06 | 09.06, 01.07, 09.07, 09.02, 09.04, 10.06 (+1) | Variasi | Belum cukup titik | ParcelFromPhotosPage | `28:47070` |
| 09.04 | Pilih Titik / 1 · 2 · 3 | Susun pin sesuai keliling bidang. Pastikan batas benar sebelum menyimpan. | 09.03, 09.05, 10.01, 10.02 | 09.06, 01.07, 10.02, 10.01, 09.03, 09.05 (+2) | Variasi | Valid, siap disimpan | ParcelFromPhotosPage | `28:47132` |
| 09.05 | Pilih Titik / 1 · 2 · 3 · 4 | Susun pin sesuai keliling bidang. Pastikan batas benar sebelum menyimpan. | 09.04, 10.08 | 09.06, 01.07, 10.08, 10.07, 10.06, 09.04 (+2) | Variasi | Valid, siap disimpan | ParcelFromPhotosPage | `28:47196` |
| 09.06 | Pilih Titik / Batalkan | Susun pin sesuai keliling bidang. Pastikan batas benar sebelum menyimpan. | 09.02, 09.03, 09.04, 09.05, 09.07, 09.08 (+9) | Kembali, 01.02 | Dialog | Konfirmasi batal | DiscardDraftDialog | `28:47258` |
| 09.10 | Pilih Titik / Batas bersilangan | Perbaiki urutan batas bersilangan sebelum memakai hasil luas. | 10.06, 10.07 | Kembali, 09.01 | Sheet | Invalid polygon | ParcelFromPhotosPage | `28:56010` |
| 09.07 | Pilih Titik / 2 | Variasi pilihan pada peta yang sama. Nomor pin mewakili urutan sudut. | 09.01, 09.03, 10.02, 10.04, 06.03 | 09.06, 01.07, 09.03, 09.01, 10.02, 10.04 (+1) | Variasi | Belum cukup titik | ParcelFromPhotosPage | `28:47300` |
| 09.08 | Pilih Titik / 3 | Variasi pilihan pada peta yang sama. Nomor pin mewakili urutan sudut. | 09.01, 10.01, 10.02, 10.05, 06.05 | 09.06, 01.07, 10.01, 10.02, 09.01, 10.05 (+1) | Variasi | Belum cukup titik | ParcelFromPhotosPage | `28:47361` |
| 09.09 | Pilih Titik / 4 | Variasi pilihan pada peta yang sama. Nomor pin mewakili urutan sudut. | 09.01, 10.03, 10.04, 10.05, 06.07 | 09.06, 01.07, 10.03, 10.04, 10.05, 09.01 (+1) | Variasi | Belum cukup titik | ParcelFromPhotosPage | `28:47422` |
| 10.01 | Pilih Titik / 1 · 3 | Variasi pilihan pada peta yang sama. Nomor pin mewakili urutan sudut. | 09.02, 09.04, 09.08, 10.07 | 09.06, 01.07, 09.08, 09.04, 09.02, 10.07 (+1) | Variasi | Belum cukup titik | ParcelFromPhotosPage | `28:47598` |
| 10.02 | Pilih Titik / 2 · 3 | Variasi pilihan pada peta yang sama. Nomor pin mewakili urutan sudut. | 09.04, 09.07, 09.08, 10.08 | 09.06, 01.07, 09.04, 09.08, 09.07, 10.08 (+1) | Variasi | Belum cukup titik | ParcelFromPhotosPage | `28:47660` |
| 10.03 | Pilih Titik / 1 · 4 | Variasi pilihan pada peta yang sama. Nomor pin mewakili urutan sudut. | 09.02, 09.09, 10.06, 10.07 | 09.06, 01.07, 09.09, 10.06, 10.07, 09.02 (+1) | Variasi | Belum cukup titik | ParcelFromPhotosPage | `28:47722` |
| 10.04 | Pilih Titik / 2 · 4 | Variasi pilihan pada peta yang sama. Nomor pin mewakili urutan sudut. | 09.07, 09.09, 10.06, 10.08 | 09.06, 01.07, 10.06, 09.09, 10.08, 09.07 (+1) | Variasi | Belum cukup titik | ParcelFromPhotosPage | `28:47784` |
| 10.05 | Pilih Titik / 3 · 4 | Variasi pilihan pada peta yang sama. Nomor pin mewakili urutan sudut. | 09.08, 09.09, 10.07, 10.08 | 09.06, 01.07, 10.07, 10.08, 09.09, 09.08 (+1) | Variasi | Belum cukup titik | ParcelFromPhotosPage | `28:47846` |
| 10.06 | Pilih Titik / 1 · 2 · 4 | Variasi pilihan pada peta yang sama. Nomor pin mewakili urutan sudut. | 09.03, 09.05, 10.03, 10.04 | 09.06, 01.07, 10.04, 10.03, 09.10, 09.03 (+2) | Variasi | Valid, siap disimpan | ParcelFromPhotosPage | `28:47908` |
| 10.07 | Pilih Titik / 1 · 3 · 4 | Variasi pilihan pada peta yang sama. Nomor pin mewakili urutan sudut. | 09.05, 10.01, 10.03, 10.05 | 09.06, 01.07, 10.05, 09.10, 10.03, 10.01 (+2) | Variasi | Valid, siap disimpan | ParcelFromPhotosPage | `28:47972` |
| 10.08 | Pilih Titik / 2 · 3 · 4 | Variasi pilihan pada peta yang sama. Nomor pin mewakili urutan sudut. | 09.05, 10.02, 10.04, 10.05 | 09.06, 01.07, 09.05, 10.05, 10.04, 10.02 (+2) | Variasi | Valid, siap disimpan | ParcelFromPhotosPage | `28:48036` |

## Gambar Manual

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 13.01 | Gambar Manual / 0 titik | Tambahkan atau koreksi sudut pada peta. Periksa ukuran saat bentuk berubah. | 01.03, 13.02, 01.07 | Kembali, 13.02, 02.08, 02.10 | Halaman | Initial, 0 titik | ParcelDigitizePage | `28:48941` |
| 13.02 | Gambar Manual / 1 titik | Tambahkan atau koreksi sudut pada peta. Periksa ukuran saat bentuk berubah. | 13.01, 13.03 | 13.10, 13.03, 13.06, 02.08, 13.01, 02.10 | Variasi | Belum cukup titik | ParcelDigitizePage | `28:48985` |
| 13.03 | Gambar Manual / 2 titik | Tambahkan atau koreksi sudut pada peta. Periksa ukuran saat bentuk berubah. | 13.02, 13.04 | 13.10, 13.04, 13.06, 02.08, 13.02, 02.10 | Variasi | Belum cukup titik | ParcelDigitizePage | `28:49029` |
| 13.04 | Gambar Manual / 3 titik | Tambahkan atau koreksi sudut pada peta. Periksa ukuran saat bentuk berubah. | 13.03, 13.05, 13.06 | 13.10, 13.05, 13.06, 02.08, 13.03, 02.10 (+1) | Variasi | Valid, siap disimpan | ParcelDigitizePage | `28:49076` |
| 13.05 | Gambar Manual / 4 titik | Tambahkan atau koreksi sudut pada peta. Periksa ukuran saat bentuk berubah. | 13.04, 14.01, 14.02, 14.03, 14.04 | 13.10, 13.06, 14.01, 14.02, 14.03, 14.04 (+4) | Variasi | Valid, siap disimpan | ParcelDigitizePage | `28:49127` |
| 13.06 | Gambar Manual / Edit posisi | Tambahkan atau koreksi sudut pada peta. Periksa ukuran saat bentuk berubah. | 13.02, 13.03, 13.04, 13.05, 14.01, 14.02 (+2) | Kembali, 05.04, 05.06, 05.08, 05.10, 02.10 (+1) | Halaman | Form koordinat | VertexEditorPage | `28:49251` |
| 02.10 | Gambar Manual / Tempel ke foto | Gunakan koordinat foto yang dipilih untuk satu sudut digitasi. | 13.01, 13.02, 13.03, 13.04, 13.05, 13.06 | Kembali, 05.04, 05.06, 05.08, 05.10 | Halaman | Pilih foto acuan | PhotoSnapPage | `28:49568` |
| 13.10 | Gambar Manual / Batalkan | Tambahkan atau koreksi sudut pada peta. Periksa ukuran saat bentuk berubah. | 13.02, 13.03, 13.04, 13.05 | Kembali, 01.02 | Dialog | Konfirmasi batal | DiscardDraftDialog | `28:49526` |
| 14.01 | Gambar Manual / Geser titik 1 | Tinjau perpindahan sudut dan dampaknya pada luas serta keliling. | 13.05 | 13.05, 02.08, 13.06 | Variasi | Pratinjau geser sudut | ParcelDigitizePage | `28:49734` |
| 14.02 | Gambar Manual / Geser titik 2 | Tinjau perpindahan sudut dan dampaknya pada luas serta keliling. | 13.05 | 13.05, 02.08, 13.06 | Variasi | Pratinjau geser sudut | ParcelDigitizePage | `28:49795` |
| 14.03 | Gambar Manual / Geser titik 3 | Tinjau perpindahan sudut dan dampaknya pada luas serta keliling. | 13.05 | 13.05, 02.08, 13.06 | Variasi | Pratinjau geser sudut | ParcelDigitizePage | `28:49856` |
| 14.04 | Gambar Manual / Geser titik 4 | Tinjau perpindahan sudut dan dampaknya pada luas serta keliling. | 13.05 | 13.05, 02.08, 13.06 | Variasi | Pratinjau geser sudut | ParcelDigitizePage | `28:49917` |

## Simpan bidang

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 11.08 | Simpan bidang / Titik foto, 3 titik | Periksa jumlah titik dan ukuran, lalu beri nama bidang. Batal mengembalikan sesi pengukuran. | 09.04, 10.06, 10.07, 10.08 | Tutup, 11.10 | Sheet | Form nama | SaveParcelSheet | `28:48638` |
| 16.06 | Simpan bidang / Titik foto, 4 titik | Periksa jumlah titik dan ukuran, lalu beri nama bidang. Batal mengembalikan sesi pengukuran. | 09.05 | Tutup, 17.01 | Sheet | Form nama | SaveParcelSheet | `28:51429` |
| 14.05 | Simpan bidang / Gambar manual, 3 titik | Periksa jumlah titik dan ukuran, lalu beri nama bidang. Batal mengembalikan sesi pengukuran. | 13.04 | Tutup, 14.06 | Sheet | Form nama | SaveParcelSheet | `28:49978` |
| 13.09 | Simpan bidang / Gambar manual, 4 titik | Periksa jumlah titik dan ukuran, lalu beri nama bidang. Batal mengembalikan sesi pengukuran. | 13.05 | Tutup, 17.04 | Sheet | Form nama | SaveParcelSheet | `28:49481` |

## Detail bidang

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 11.10 | Detail bidang / Titik foto, 3 titik | Baca bentuk dan ukuran bidang tersimpan. Buka laporan atau pilih format ekspor. | 11.08 | 06.01, 06.03, 06.05, 01.02, 18.02, 17.08 (+3) | Sheet | Success, bidang tersimpan | ParcelDetailSheet | `28:48767` |
| 17.01 | Detail bidang / Titik foto, 4 titik | Baca bentuk dan ukuran bidang tersimpan. Buka laporan atau pilih format ekspor. | 01.02, 03.01, 04.07, 09.06, 13.10, 16.06 (+24) | 02.02, 06.01, 06.03, 06.05, 06.07, 01.02 (+5) | Sheet | Success, bidang tersimpan | ParcelDetailSheet | `28:51834` |
| 14.06 | Detail bidang / Gambar manual, 3 titik | Baca bentuk dan ukuran bidang tersimpan. Buka laporan atau pilih format ekspor. | 14.05 | 06.01, 06.03, 06.05, 01.02, 18.02, 17.08 (+3) | Sheet | Success, bidang tersimpan | ParcelDetailSheet | `28:50024` |
| 17.04 | Detail bidang / Gambar manual, 4 titik | Baca bentuk dan ukuran bidang tersimpan. Buka laporan atau pilih format ekspor. | 13.09 | 02.02, 06.01, 06.03, 06.05, 06.07, 01.02 (+5) | Sheet | Success, bidang tersimpan | ParcelDetailSheet | `28:52044` |
| 17.08 | Detail bidang / Ubah nama | Ganti nama bidang sambil mempertahankan geometri dan foto. | 11.10, 17.01, 14.06, 17.04, 17.09 | Kembali, 17.09 | Sheet | Form nama | RenameParcelSheet | `28:52327` |
| 17.09 | Detail bidang / Nama diperbarui | Buka kembali foto atau bidang dan kelola identitas serta visibilitas data. | 17.08, 18.07 | 02.02, 06.01, 06.03, 06.05, 06.07, 01.02 (+5) | Sheet | Success, nama baru | ParcelDetailSheet | `28:52372` |

## Riwayat

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 18.01 | Riwayat / Titik foto | Buka salah satu foto atau beralih ke daftar bidang. | 01.01, 01.02, 03.02, 07.04, 07.06, 07.08 (+13) | 18.02, 18.08, 06.01, 06.03, 06.05, 06.07 (+3) | Root | Success, tab Titik Foto | HistoryPage | `28:52630` |
| 18.02 | Riwayat / Bidang | Buka kembali foto atau bidang dan kelola identitas serta visibilitas data. | 01.02, 18.01, 04.07, 11.10, 17.01, 14.06 (+9) | 18.01, 18.09, 17.01, 06.01, 06.03, 06.05 (+3) | Variasi | Success, tab Bidang | HistoryPage | `28:52685` |
| 18.03 | Riwayat / Titik foto dan estimasi | Buka kembali foto atau bidang dan kelola identitas serta visibilitas data. | 04.07, 04.08 | 18.01, 18.02, 18.08, 06.01, 06.03, 06.05 (+5) | Root | Success, tab Titik Foto | HistoryPage | `28:52745` |
| 18.04 | Riwayat / Pin disembunyikan | Periksa tampilan saat pin disembunyikan. Data foto tetap tersedia. | 18.01, 18.03 | 18.01, 18.02, 18.08, 06.01, 06.03, 06.05 (+3) | Variasi | Pin disembunyikan | HistoryPage | `28:52807` |
| 18.05 | Riwayat / Titik foto kosong | Buka kembali foto atau bidang dan kelola identitas serta visibilitas data. | 18.08 | 18.01, 18.02, 01.02, 03.01, 01.01 | Variasi | Empty, foto | HistoryPage | `28:52862` |
| 18.06 | Riwayat / Bidang kosong | Buka kembali foto atau bidang dan kelola identitas serta visibilitas data. | 18.09, 18.10 | 18.01, 18.02, 01.02, 01.01 | Variasi | Empty, bidang | HistoryPage | `28:52890` |
| 18.07 | Riwayat / Nama diperbarui | Buka kembali foto atau bidang dan kelola identitas serta visibilitas data. | 17.09 | 18.01, 18.02, 18.09, 17.01, 06.01, 06.03 (+5) | Variasi | Success, tab Bidang | HistoryPage | `28:52919` |

## Hapus

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 18.08 | Hapus / Semua titik foto | Periksa objek dan konsekuensi penghapusan sebelum melanjutkan. | 18.01, 18.03, 18.04 | Kembali, 18.05 | Dialog | Konfirmasi hapus | DeleteConfirmDialog | `28:52979` |
| 18.09 | Hapus / Semua bidang | Periksa objek dan konsekuensi penghapusan sebelum melanjutkan. | 18.02, 18.07 | Kembali, 18.06 | Dialog | Konfirmasi hapus | DeleteConfirmDialog | `28:53023` |
| 18.10 | Hapus / Satu bidang | Periksa objek dan konsekuensi penghapusan sebelum melanjutkan. | 11.10, 17.01, 14.06, 17.04, 17.09 | Kembali, 18.06 | Dialog | Konfirmasi hapus | DeleteConfirmDialog | `28:53067` |
| 19.01 | Hapus / Titik foto 1 | Periksa objek dan konsekuensi penghapusan sebelum melanjutkan. | 06.01 | 19.06, Kembali, 19.07 | Dialog | Konfirmasi hapus titik | DeleteConfirmDialog | `28:53214` |
| 19.02 | Hapus / Titik foto 2 | Periksa objek dan konsekuensi penghapusan sebelum melanjutkan. | 06.03 | 19.06, Kembali, 19.08 | Dialog | Konfirmasi hapus titik | DeleteConfirmDialog | `28:53266` |
| 19.03 | Hapus / Titik foto 3 | Periksa objek dan konsekuensi penghapusan sebelum melanjutkan. | 06.05 | 19.06, Kembali, 19.09 | Dialog | Konfirmasi hapus titik | DeleteConfirmDialog | `28:53318` |
| 19.04 | Hapus / Titik foto 4 | Periksa objek dan konsekuensi penghapusan sebelum melanjutkan. | 06.07 | 19.06, Kembali, 19.10 | Dialog | Konfirmasi hapus titik | DeleteConfirmDialog | `28:53370` |
| 19.05 | Hapus / Estimasi objek | Periksa objek dan konsekuensi penghapusan sebelum melanjutkan. | 04.08 | Kembali, 18.01 | Dialog | Konfirmasi hapus titik | DeleteConfirmDialog | `28:53422` |
| 19.06 | Hapus / File asli | Periksa objek dan konsekuensi penghapusan sebelum melanjutkan. | 19.01, 19.02, 19.03, 19.04 | Kembali, 19.11 | Dialog | Konfirmasi hapus file asli | DeleteConfirmDialog | `28:53466` |
| 19.07 | Riwayat / Titik 1 dihapus | Periksa hasil penghapusan, sisa dokumentasi dan keterangan penyimpanan. | 19.01 | 01.02, 06.03, 06.05, 06.07 | Variasi | Success, setelah hapus | HistoryPage | `28:53510` |
| 19.08 | Riwayat / Titik 2 dihapus | Periksa hasil penghapusan, sisa dokumentasi dan keterangan penyimpanan. | 19.02 | 01.02, 06.01, 06.05, 06.07 | Variasi | Success, setelah hapus | HistoryPage | `28:53548` |
| 19.09 | Riwayat / Titik 3 dihapus | Periksa hasil penghapusan, sisa dokumentasi dan keterangan penyimpanan. | 19.03 | 01.02, 06.01, 06.03, 06.07 | Variasi | Success, setelah hapus | HistoryPage | `28:53586` |
| 19.10 | Riwayat / Titik 4 dihapus | Periksa hasil penghapusan, sisa dokumentasi dan keterangan penyimpanan. | 19.04 | 01.02, 06.01, 06.03, 06.05 | Variasi | Success, setelah hapus | HistoryPage | `28:53624` |
| 19.11 | Hapus / File asli dihapus | Periksa hasil penghapusan, sisa dokumentasi dan keterangan penyimpanan. | 19.06 | 18.01 | Dialog | Success, file asli dihapus | DeleteConfirmDialog | `28:53662` |

## Laporan

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 23.02 | Laporan 1 / Titik foto, 4 titik | Periksa laporan berbasis foto. Cocokkan bentuk, tabel dan foto dengan sudut terpilih. | 17.01, 17.09, 01.08, 01.09 | Kembali, 23.03, 05.04, 05.06, 05.08, 05.10 (+1) | Halaman | Pratinjau hal. 1 | ReportPreviewPage | `28:53824` |
| 23.03 | Laporan 2 / Titik foto, 4 titik | Periksa laporan berbasis foto. Cocokkan bentuk, tabel dan foto dengan sudut terpilih. | 23.02 | Kembali, 23.12, 05.04, 05.06, 05.08, 05.10 (+1) | Variasi | Pratinjau hal. 2 | ReportPreviewPage | `28:53908` |
| 23.04 | Laporan 1 / Titik foto, 3 titik | Periksa laporan berbasis foto. Cocokkan bentuk, tabel dan foto dengan sudut terpilih. | 11.10 | Kembali, 23.05, 05.04, 05.06, 05.08, 23.12 | Halaman | Pratinjau hal. 1 | ReportPreviewPage | `28:54020` |
| 23.05 | Laporan 2 / Titik foto, 3 titik | Periksa laporan berbasis foto. Cocokkan bentuk, tabel dan foto dengan sudut terpilih. | 23.04 | Kembali, 23.12, 05.04, 05.06, 05.08, 24.01 | Variasi | Pratinjau hal. 2 | ReportPreviewPage | `28:54104` |
| 23.10 | Laporan 1 / Gambar manual, 4 titik | Periksa hasil digitasi atau baca penjelasan teknis dan ketidakpastian. | 17.04 | Kembali, 23.11, 05.04, 05.06, 05.08, 05.10 (+1) | Halaman | Pratinjau hal. 1 | ReportPreviewPage | `28:54528` |
| 23.11 | Laporan 2 / Gambar manual, 4 titik | Periksa hasil digitasi atau baca penjelasan teknis dan ketidakpastian. | 23.10 | Kembali, 23.12, 05.04, 05.06, 05.08, 05.10 (+1) | Variasi | Pratinjau hal. 2 | ReportPreviewPage | `28:54612` |
| 14.07 | Laporan 1 / Gambar manual, 3 titik | Periksa hasil digitasi atau baca penjelasan teknis dan ketidakpastian. | 14.06 | Kembali, 14.08, 05.04, 05.06, 05.08, 23.12 | Halaman | Pratinjau hal. 1 | ReportPreviewPage | `28:54676` |
| 14.08 | Laporan 2 / Gambar manual, 3 titik | Periksa hasil digitasi atau baca penjelasan teknis dan ketidakpastian. | 14.07 | Kembali, 23.12, 05.04, 05.06, 05.08, 24.01 | Variasi | Pratinjau hal. 2 | ReportPreviewPage | `28:54760` |
| 23.12 | Laporan / Catatan teknis | Periksa hasil digitasi atau baca penjelasan teknis dan ketidakpastian. | 23.02, 23.03, 23.04, 23.05, 23.10, 23.11 (+2) | Kembali, 01.07, 16.05 | Halaman | Statis | TechnicalNotesPage | `28:54171` |
| 16.05 | Laporan / Ketidakpastian luas | Baca arti estimasi ketidakpastian luas dan batas ketelitian GPS ponsel. | 23.12, 01.08, 01.09 | Kembali, 05.04, 05.06, 05.08, 05.10 | Halaman | Statis, dihitung | AccuracyNotePage | `28:51380` |

## Ekspor

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 24.01 | Ekspor / Pilih format | Pilih format atau tujuan ekspor. Perhatikan informasi lokasi di dalam berkas. | 11.10, 17.01, 14.06, 17.04, 17.09, 23.03 (+3) | 24.02, 24.03, 24.04, Tutup | Sheet | Pilih format | ExportSheet | `28:54969` |
| 24.02 | Ekspor / PDF + KMZ | Pilih format atau tujuan ekspor. Perhatikan informasi lokasi di dalam berkas. | 24.01 | 24.05, 24.06, Tutup | Variasi | Success, berkas siap | ExportSheet | `28:55026` |
| 24.03 | Ekspor / PDF | Pilih format atau tujuan ekspor. Perhatikan informasi lokasi di dalam berkas. | 24.01 | 24.05, 24.06, Tutup | Variasi | Success, berkas siap | ExportSheet | `28:55073` |
| 24.04 | Ekspor / KMZ | Pilih format atau tujuan ekspor. Perhatikan informasi lokasi di dalam berkas. | 24.01 | 24.05, 24.06, Tutup | Variasi | Success, berkas siap | ExportSheet | `28:55120` |
| 24.05 | Ekspor / Berkas tersimpan | Pastikan berkas sudah tersimpan, lalu kembali ke layar tempat ekspor dimulai. | 24.02, 24.03, 24.04 | Tutup | Variasi | Success, berkas tersimpan | ExportSheet | `74:22701` |
| 24.06 | Ekspor / Bagikan | Pilih format atau tujuan ekspor. Perhatikan informasi lokasi di dalam berkas. | 24.02, 24.03, 24.04 | Kembali | Sistem | Pilih tujuan | Share sheet Android | `28:55219` |

## Panduan

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 01.07 | Panduan / Mulai | Pelajari cara merekam titik, membuat bidang serta membaca hasil. | 09.01, 09.02, 09.03, 09.04, 09.05, 09.07 (+11) | Kembali, 01.02, 17.01, 06.01, 06.03, 06.05 (+5) | Halaman | Statis | GuidePage | `28:55455` |
| 01.08 | Panduan / Peta dan laporan | Pelajari cara merekam titik, membuat bidang serta membaca hasil. | 01.07, 01.09 | Kembali, 02.01, 02.08, 02.03, 18.01, 23.02 (+4) | Halaman | Statis | GuidePage | `28:55506` |
| 01.09 | Panduan / Jangan tampilkan lagi | Pelajari cara merekam titik, membuat bidang serta membaca hasil. | 01.08 | Kembali, 02.01, 02.08, 02.03, 18.01, 23.02 (+4) | Halaman | Statis | GuidePage | `28:55546` |

## Kondisi sistem

| Screen ID | Nama | Tujuan | Entry | Exit | Jenis | UI state | Widget Flutter | Node ID |
|---|---|---|---|---|---|---|---|---|
| 27.02 | Status / Offline | Jelaskan kendala posisi atau jaringan dan berikan jalan untuk melanjutkan. | 27.08 | Kembali, 18.01 | Halaman | Network unavailable | SystemStatusView | `28:55668` |
| 27.03 | Status / Sinyal GPS lemah | Jelaskan kendala posisi atau jaringan dan berikan jalan untuk melanjutkan. | 04.01, 04.02, 04.04 | Kembali, 27.05 | Halaman | GPS lemah | SystemStatusView | `28:55719` |
| 27.05 | Status / Mencari lokasi | Jelaskan kendala posisi atau jaringan dan berikan jalan untuk melanjutkan. | 01.02, 03.02, 07.04, 07.06, 07.08, 04.07 (+3) | Kembali, 02.01 | Halaman | GPS searching | SystemStatusView | `28:55804` |
| 27.08 | Status / Satelit | Jelaskan kendala posisi atau jaringan dan berikan jalan untuk melanjutkan. | 02.08 | Kembali, 27.02 | Halaman | Tile error | SystemStatusView | `28:55823` |
| 27.01 | Status / Izin lokasi | Contoh terpisah ketika izin perangkat ditolak. Gunakan untuk menguji pemulihan. | - | Kembali | Halaman | Permission denied, lokasi | SystemStatusView | `28:55617` |
| 27.04 | Status / Izin kamera | Contoh terpisah ketika izin perangkat ditolak. Gunakan untuk menguji pemulihan. | - | Kembali, 18.01 | Halaman | Permission denied, kamera | SystemStatusView | `28:55770` |

## Catatan

- **27.01 dan 27.04 tidak punya jalur masuk** dari layar lain. Keduanya titik mulai demonstrasi. Dalam aplikasi, pemicunya adalah hasil permintaan izin.
- Istilah baku: **Gambar Manual** (bukan digitasi atau polygon), **Estimasi objek** (bukan offset), **Titik foto**, dan **Peta dasar**. Tombol kecil di peta tetap berlabel "Layer".
- Kombinasi 09.xx dan 10.xx adalah seluruh pilihan dari empat pin contoh. Aplikasi harus menerima jumlah pin berapa pun.
