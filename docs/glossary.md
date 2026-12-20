# Glosarium

Satu istilah, satu arti, dipakai sama di semua dokumen.

## Istilah produk

| Istilah | Arti | Jangan disamakan dengan |
|---|---|---|
| Titik foto (`PhotoPoint`) | Foto tersimpan beserta posisi, akurasi, dan waktu | Sudut bidang |
| Bidang (`Parcel`) | Poligon tanah bernama yang sudah disimpan | Sketsa |
| Sketsa (`ParcelDraft`) | Bentuk yang sedang disusun, belum disimpan, boleh belum sah | Bidang |
| Sudut (`Vertex`) | Satu titik batas dalam bidang, punya nomor urut | Titik foto |
| Posisi Saya | Mode yang memakai posisi HP | Posisi patok |
| Estimasi Objek, offset | Mode yang memperkirakan posisi sasaran dari HP | Pengenalan objek oleh AI |
| Foto dokumentasi | Foto di dalam atau di batas bidang | Foto sumber sudut |
| Snap, tempel | Menyamakan sudut dengan koordinat titik foto | Pembulatan |

## Istilah GIS

| Istilah | Arti sederhana |
|---|---|
| Akurasi | Seberapa dekat hasil dengan keadaan sebenarnya |
| Presisi | Seberapa rapat hasil berulang, atau seberapa halus angka ditulis |
| Ellipsoid | Bola bumi yang sedikit dipepatkan di kutub |
| Datum | Cara menempelkan ellipsoid ke bumi nyata |
| CRS | Aturan lengkap untuk membaca pasangan koordinat |
| EPSG | Daftar kode CRS. 4326 = WGS84, 23835 = TM-3 zona 49.1 |
| Proyeksi | Rumus dari bumi lengkung ke bidang datar |
| Meridian tengah | Garis bujur di tengah zona, tempat distorsi paling terkendali |
| Faktor skala | Perbandingan jarak di peta terhadap jarak di ellipsoid |
| False easting, false northing | Angka tambahan supaya koordinat tidak negatif |
| Easting, northing | Meter ke timur dan ke utara |
| Konvergensi grid | Selisih utara peta dan utara sebenarnya |
| Deklinasi | Selisih utara magnetik dan utara sebenarnya |
| GNSS | Semua sistem satelit penentu posisi, termasuk GPS |
| Multipath | Sinyal satelit yang memantul sebelum diterima |
| Tile | Potongan gambar peta |
| Digitasi | Menggambar objek dengan menjiplak peta |
| Poligon sederhana | Poligon yang sisinya tidak saling memotong |
| Centroid | Titik berat luas |
| Point on surface | Titik yang pasti berada di dalam bidang |
| KML, KMZ | Format peta XML, dan versi ZIP-nya |
| WKT | Geometri dalam bentuk teks |

## Istilah perangkat lunak

| Istilah | Arti sederhana |
|---|---|
| Entity | Objek yang dikenali dari identitasnya |
| Value object | Objek yang dikenali dari isinya dan tidak berubah |
| Aggregate | Kelompok objek yang disimpan dan divalidasi sebagai satu kesatuan |
| Repository | Pintu untuk menyimpan dan mengambil objek domain |
| Use case | Satu tujuan pengguna yang terdiri dari beberapa langkah |
| Dependency injection | Kebutuhan sebuah kelas diberikan dari luar |
| State | Data yang menentukan tampilan layar saat ini |
| Sealed class | Tipe dengan daftar kemungkinan tertutup, sehingga kompilator dapat memeriksanya |
| Transaksi | Beberapa perubahan data yang berhasil semua atau batal semua |
| Foreign key | Kolom yang menunjuk baris di tabel lain |
| Migrasi | Mengubah bentuk database tanpa kehilangan data |
| ADR | Catatan satu keputusan beserta alasannya |
| Berkas yatim | Berkas foto tanpa data di database |

## Singkatan kode dokumen

FR = kebutuhan fungsional. NFR = nonfungsional. BR = aturan bisnis. ALG = algoritma. T = kasus uji. R = risiko. P = pustaka. ADR = keputusan arsitektur.
