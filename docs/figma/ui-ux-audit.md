# Audit UI/UX New Flow

Perubahan Figma yang Anda minta ada empat: Pengaturan dihapus, bar navigasi menjadi pil mengambang, desain dirapikan dengan komponen global, dan alur A1–A6 diperbaiki. Butir yang diawali **Selesai** sudah diperbaiki pada tahap perapian. Butir lain tetap rekomendasi. Usulan yang mengubah alur ada di [flow-analysis.md](flow-analysis.md). Kelompok A dari usulan itu sudah diterapkan. "Prioritas tinggi" berarti dapat menyebabkan data salah atau hilang.

| # | Temuan | Bukti | Prioritas | Rekomendasi |
|---|---|---|---|---|
| 1 | Hapus dan Batal memakai tombol gelap yang sama | 18.08–18.10, 19.01–19.06, 09.06 | Tinggi | **Selesai.** Hapus memakai warna Error, Batal menjadi sekunder |
| 2 | 09.10 menyatakan "Batas bersilangan" tetapi gambar menunjukkan poligon hijau normal | 09.10 | Tinggi | Gambar garis silang sebenarnya dan tandai dua sisi terkait |
| 3 | Gambar Manual tidak punya keadaan invalid | 13.xx | Tinggi | Pakai pola 09.10 |
| 4 | Tidak ada keadaan menyimpan, mengekspor, atau gagal tulis | 03.02, 24.xx | Tinggi | Lihat matriks state |
| 5 | Panduan jarak 0,1–100 m terlalu longgar | 04.03 | Tinggi | Batasi berdasarkan sudut, lihat ALG-09 |
| 6 | Atribusi peta belum merata. "© OpenStreetMap contributors" hanya tampil di 02.04, tidak di peta kecil Beranda. Atribusi Esri belum digambar di mana pun. OSM mewajibkan atribusi yang terlihat [P-30] | 01.01, 01.02 | Tinggi | Tampilkan atribusi sesuai basemap aktif |
| 7 | "± 1.200 m²" terlihat seperti rentang resmi | 16.05 | Sedang | Tetap beri label kasar, lihat bagian ketidakpastian di dokumen 07 |
| 8 | Tab hanya ikon | 01.01, 18.01 | Sedang | Tambah label semantik, pertimbangkan label teks |
| 9 | Banyak teks 11 px dan 12 px | Audit awal | Sedang | Data penting minimal 12 px dan ikuti skala teks sistem |
| 10 | Hanya Urungkan, tanpa Ulangi | 09.xx, 13.xx, 14.xx | Rendah | Cukup untuk versi ini. Redo di kode lama tidak perlu ditampilkan |
| 11 | Pin 1 tidak terlihat saat titik 1 dipilih | 06.01 | Sedang | Tampilkan pin terpilih lebih besar |
| 12 | Bidang tersimpan 14.06 digambar kuning, lainnya hijau | 14.06, 17.01 | Sedang | **Selesai.** Kuning untuk sketsa, hijau untuk tersimpan. Isi bidang segitiga masih kosong, lihat butir 18 |
| 13 | Skala "0–30 m" tertulis tetap | 02.02, 09.01 | Sedang | Hitung dari zoom |
| 14 | Koordinat WGS84 dan TM-3 tersimpan sebagai teks biasa | 03.02, 05.04 | Rendah | Beri tombol salin bila dibutuhkan narasumber |
| 15 | Kalimat tentang file asli berbeda antar dialog | 19.01, 19.05, 18.08 | Sedang | Satu kalimat baku tentang nasib foto |
| 16 | "Hapus semua" tampil sejajar judul daftar | 18.01, 18.02 | Sedang | **Sebagian.** Tombol tidak lagi tampil di Riwayat. Belum ada jalan pengganti ke 18.08 dan 18.09 |
| 17 | Satu ukuran layar saja (390 × 844) | Semua frame | Sedang | Uji 320–430 px, landscape, dan skala teks 200% |
| 18 | Bidang tiga titik tidak punya isi walaupun pesannya "Batas terbentuk" | 10.06–10.08, 09.04, 11.10, 23.04 | Sedang | Isi bidang sejak tiga titik yang sah. Memperluas temuan 12 |
| 19 | Kalimat tentang foto yang tersimpan berbeda | 11.08 "Foto batas", 13.09 dan 14.05 "Foto di dalam batas" | Sedang | **Selesai di layar.** Kedua kalimat disembunyikan. Aturan BR-13 tetap berlaku |
| 20 | Panel batal memperlihatkan bidang hijau seolah sudah tersimpan | 13.10 | Sedang | Tetap tampilkan sketsa kuning |
| 21 | Setelah titik dihapus, keempat pin masih tampil | 19.11 | Sedang | Pin yang dihapus hilang, pin sudut bidang tetap |
| 22 | Hapus semua titik tidak menyebut nasib berkas galeri | 18.08 | Tinggi | Tulis jelas sebelum tombol Hapus |
| 23 | Izin kamera ditolak tidak punya tombol ke pengaturan | 27.04 hanya "Buka riwayat foto" | Sedang | Tambah "Buka pengaturan" seperti 27.01 |
| 24 | "Lihat posisi saya" ditawarkan saat belum ada koordinat | 27.05 | Sedang | Tampilkan peta tanpa titik biru atau ganti tujuannya |
| 25 | Ambang 5 m disebut saat akurasi 24 m, tanpa pilihan melanjutkan | 27.03 | Sedang | Putuskan lewat ADR-015 |
| 26 | Posisi Saya menulis koordinat titik 1, titik biru di tengah kebun | 02.01 | Rendah | Data contoh saja, jangan ditiru |
| 27 | Penafian dan judul kolom laporan berbeda antar halaman | 23.05, 23.11, 14.08 | Rendah | **Selesai.** Kalimat penafian sama. Kolom terakhir "Akurasi GPS" untuk foto dan "Sumber" untuk gambar manual |
| 28 | Mode geser hanya menonjolkan "Tempel ke foto" | 14.01–14.04 | Sedang | Jelaskan bahwa melepas sudut sudah menyimpan posisi sketsa |
| 29 | Panduan tidak lagi punya jalan masuk dari layar utama | 01.07 hanya dari 09.xx, 10.xx, 23.12 | Sedang | Tambah tombol bantuan di Beranda atau 01.03 |

Temuan 11 juga berlaku untuk 06.03, 06.05, dan 06.07. Butir 18–28 berasal dari pemeriksaan gambar tahap kedua, butir 29 muncul setelah Pengaturan dihapus.

## Pengurangan informasi, 27 Desember 2026

Aturannya: satu informasi cukup tampil sekali di satu layar. Lapisan disembunyikan, tidak dihapus, jadi dapat ditampilkan lagi.

| Layar | Disembunyikan | Alasan |
|---|---|---|
| 18.01–18.07, 19.07–19.10 | Baris jumlah dan "Hapus semua" | Mengikuti perubahan Anda di 18.01, 18.03, dan 18.04 |
| 19.07–19.10 | "Koordinat bidang sudah disalin." | Bahasa teknis |
| 09.01–09.05, 09.07–09.09, 10.xx | "N titik dipilih" | Jumlah sudah ada di kolom Titik |
| 09.02–09.05, 09.07–09.09, 10.xx | Petunjuk "Ikuti keliling bidang" | Cukup di layar awal 09.01 |
| 09.04, 09.05, 10.06–10.08 | "koordinat unik" | Bahasa teknis |
| 03.01 | Penjelasan warna pin | Belum dibutuhkan saat memilih cara |
| 03.02 | Chip "GPS aktif" | Sudah ada pada label foto |
| 04.05, 04.06, 04.08 | Banner "Estimasi objek" | Sudah ada pada label foto |
| 11.10, 14.06, 17.01, 17.04, 17.09 | Keterangan "Dari titik foto" atau "Gambar manual" | Masih tercantum di laporan |
| 11.08, 13.09, 14.05, 16.06, 17.08 | Kalimat bantuan di atas tombol | Tidak memengaruhi keputusan |
| 09.06, 13.10 | "Kembali untuk melanjutkan pengukuran." | Mengulang tombol |
| 19.01–19.04 | "Secara default, file asli tetap di galeri HP." | Sudah terlihat dari pilihan yang belum dicentang |
| 16.05 | Penafian kedua | Sudah ada "Perkiraan kasar, bukan jaminan" |
| 23.03, 23.05, 23.11, 14.08 | Ajakan mengetuk ikon bantuan | Ikonnya sudah terlihat |
| 24.01, 24.05, 24.06, 27.05 | Kalimat atau banner tambahan | Mengulang judul atau isi layar |

Sengaja dipertahankan: penafian di detail bidang dan laporan, akurasi GPS, dampak penghapusan, dan peringatan bahwa berkas ekspor berisi lokasi (24.02–24.04).

**Masih terbuka:** 18.08 dan 18.09 tidak lagi punya jalan masuk. Setelah baris "Titik foto di peta" hilang, 18.04 juga tampak sama dengan daftar biasa.

## Cara membaca audit ini

Audit bukan daftar kesalahan desainer. Setiap temuan menjawab tiga hal: apa yang terlihat, apa akibatnya bagi pengguna, dan apa pilihan perbaikannya. Prioritas ditentukan akibatnya, bukan mudah atau sulitnya diperbaiki.

**Latihan:** ambil temuan 1, 5, dan 22. Untuk masing-masing, ceritakan satu kejadian lapangan yang berakhir buruk.

## Yang sudah baik dan perlu dijaga

- Dua aktivitas utama selalu memakai istilah yang sama: Foto Geotag dan Buat Bidang.
- Warna pin disertai teks sumber: GPS langsung atau Estimasi objek.
- Akurasi tampil sebelum foto diambil.
- Dialog hapus menjelaskan apa yang tetap tersimpan.
- Hasil gambar manual ditulis "Tanpa akurasi GPS", bukan angka buatan.

## Aksesibilitas

| Aspek | Keadaan | Tindakan |
|---|---|---|
| Sasaran sentuh | Token 44, 48, 60. Android menyarankan minimal 48 dp [P-55] | Bungkus tombol 44 menjadi area sentuh 48 |
| Pembaca layar | Tidak bisa dinilai dari Figma | `Semantics` untuk ikon, pin, dan rana |
| Menyeret sudut | Sulit bagi sebagian pengguna | 13.06 sudah menjadi alternatif berbasis teks |
| Safe area | Status bar palsu tidak digambar, sudah benar | `SafeArea` untuk tombol bawah |
| Bekerja di luar ruang | Watermark gelap terbaca, teks abu 11 px berisiko | Uji di bawah matahari |

## Referensi

[P-30] ketentuan tile OSM, [P-55] ukuran sasaran sentuh. Rincian di [references.md](../references.md).
