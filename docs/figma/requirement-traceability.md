# Keterlacakan UI ke kebutuhan

Kode BR dijelaskan di [06-business-rules-and-flow.md](../06-business-rules-and-flow.md), kode T di [14-testing-strategy.md](../14-testing-strategy.md).

| Requirement | Fitur | Layar | Aksi pengguna | Aturan | Data | Hasil | Uji |
|---|---|---|---|---|---|---|---|
| FR-01.1 | Pilih sumber posisi | 03.01 | Pilih Posisi Saya atau Estimasi Objek | BR-01 | Mode | Kamera sesuai mode | T-30 |
| FR-01.2 | Kamera beruntun | 03.02, 07.04–07.08, 03.03 | Tekan rana berulang | BR-01, BR-02 | Foto, posisi, akurasi, waktu | Satu titik per jepretan, kamera tetap terbuka | T-40 |
| FR-01.3 | Estimasi objek | 04.01–04.06 | Atur tinggi, bidik dasar, jepret | BR-03, BR-04 | Tinggi, pitch, azimut, posisi HP | Posisi HP dan sasaran disimpan terpisah | T-28, T-51 |
| FR-01.4 | Lihat titik | 04.07, 04.08, 05.xx, 06.xx | Ketuk pin atau baris | BR-05 | Titik foto | Sumber, akurasi, foto penuh | T-32 |
| FR-02.1 | Pilih metode | 01.03 | Pilih satu dari dua cara | BR-06 | - | Sesi pengukuran | T-31 |
| FR-02.2 | Dari titik foto | 09.xx, 10.xx | Ketuk pin sesuai keliling | BR-06–BR-09 | Titik foto terurut | Sketsa, luas, keliling | T-41 |
| FR-02.3 | Gambar manual | 13.01–13.05, 14.xx | Ketuk, seret, urungkan | BR-07–BR-10 | Sudut | Sketsa diperbarui | T-42 |
| FR-02.4 | Edit dan snap | 13.06, 02.10 | Isi koordinat atau pilih foto | BR-10 | Satu sudut | Hanya sudut itu berubah | T-42 |
| FR-02.5 | Simpan bidang | 11.08, 13.09, 14.05, 16.06 | Isi nama, Simpan | BR-07, BR-11, BR-12 | Sudut, nama, zona | Bidang dan salinan koordinat | T-41, T-44 |
| FR-02.6 | Tautkan foto | 13.05, 17.04 | Otomatis | BR-13 | Foto, poligon | Foto di dalam menjadi dokumentasi | T-20, T-42 |
| FR-03.1 | Riwayat | 18.01–18.07 | Ganti tab, buka item | BR-14 | Titik, bidang | Daftar sesuai data | T-33, T-44 |
| FR-03.2 | Ganti nama | 17.08, 17.09 | Isi nama | BR-11 | Nama | Nama konsisten di ekspor | T-45 |
| FR-03.3 | Hapus | 18.08–18.10, 19.xx | Konfirmasi | BR-15, BR-16 | Titik atau bidang | Bidang tetap utuh | T-43 |
| FR-03.4 | Laporan | 23.xx, 14.07, 14.08, 16.05 | Buka laporan | BR-17, BR-18 | Bidang, foto | Isi sama dengan detail | T-46 |
| FR-03.5 | Ekspor | 24.01–24.06 | Pilih format | BR-17, BR-19 | Bidang | PDF dan/atau KMZ | T-46, T-47 |
| NFR-01 | Peta daring | 02.xx, 27.08 | Ganti basemap | BR-20 | Tile | Peta dan atribusi | T-35 |
| NFR-04 | Koneksi terbatas | 27.02 | - | BR-20 | Lokal | Data lokal terbaca | T-54 |
| NFR-05 | Izin dan privasi | 27.01, 27.04, 24.02 | Izinkan atau tolak | BR-21 | - | Jalan pemulihan | T-48 |
| Pendukung | Panduan, preferensi peta | 01.07–01.09, 02.08, 18.04 | Buka, pilih | BR-14 | Preferensi | Preferensi tersimpan | T-34 |

## Layar tanpa kebutuhan langsung

Tidak ada. Semua 116 layar terhubung ke FR, NFR, atau fungsi pendukung.

## Kebutuhan tanpa layar

Kegagalan simpan, kegagalan ekspor, penyimpanan penuh, dan sensor tidak tersedia. Lihat [ui-state-matrix.md](ui-state-matrix.md).
