# Daftar risiko

P = peluang, D = dampak. Penilaian ini adalah pertimbangan, bukan hasil ukur.

| ID | Risiko | P | D | Pencegahan | Tanda awal |
|---|---|---|---|---|---|
| R-01 | Estimasi objek meleset karena sudut dangkal, kompas, atau beda tinggi tanah. Penelitian menemukan galat azimut 1°–90° [P-14] | Tinggi | Tinggi | Batas sudut, label estimasi, T-51 | Azimut meloncat |
| R-02 | Hasil dikira ukuran resmi | Sedang | Tinggi | BR-18 di setiap keluaran | Pengguna bertanya soal sertifikat |
| R-03 | Akurasi GPS lebih buruk dari contoh ± 3 m. Kisaran wajar 4,9–8,5 m [P-12], [P-13] | Tinggi | Sedang | Tampilkan akurasi, T-50 | Pin di luar lahan |
| R-04 | Zona TM-3 salah atau bercampur | Rendah | Tinggi | Satu zona per bidang, T-04 | Luas jutaan m² |
| R-05 | Akses tile dicabut, atau perjanjian Esri tidak mengizinkan. Syarat OSM sudah jelas [P-30] | Sedang | Tinggi | ADR-013, penyedia mudah diganti | Tile ditolak |
| R-06 | QR tidak terbaca Kimar PDF Maps, atau terlalu padat untuk banyak sudut [P-41] | Sedang | Sedang | Uji berkas nyata sejak awal | - |
| R-07 | Foto dan database tidak sinkron | Sedang | Tinggi | ADR-018, T-49 | Placeholder muncul |
| R-08 | Kode hilang karena belum ada git | Sedang | Tinggi | Keputusan Anda, dibahas di dokumen 17 | - |
| R-09 | Cakupan terlalu besar untuk satu orang | Sedang | Tinggi | Offset dan QR WKT direncanakan terakhir | Rencana melebihi waktu tersedia |
| R-10 | Tidak bisa menjelaskan kode saat sidang | Sedang | Tinggi | Dokumen 07, unit test sebagai contoh | - |
| R-11 | Masalah pengguna ternyata berbeda | Sedang | Sedang | Wawancara sebelum FR-03 | - |
| R-12 | Paket baru meminta Flutter lebih tinggi | Sedang | Sedang | Kunci SDK dan lockfile | `pub get` gagal |
| R-13 | Lokasi lahan bocor lewat berkas yang dibagikan | Sedang | Sedang | Peringatan 24.02, periksa EXIF | - |
| R-14 | PDF berfoto lambat atau kehabisan memori | Sedang | Sedang | Perkecil foto, uji 20 foto | Aplikasi tertutup |
| R-15 | Citra satelit bergeser dari posisi asli | Sedang | Sedang | Label "Gambar manual", catatan di laporan | Pin GPS dan citra tidak cocok |
| R-16 | Rujukan yang belum dibuka terlanjur dikutip di laporan | Sedang | Sedang | Periksa status di [references.md](../references.md) | Penguji meminta sumber asli |

## Cara membaca risiko

Risiko adalah hal yang **mungkin** terjadi. Bila sudah terjadi, namanya masalah. Untuk setiap risiko, tanyakan tiga hal: seberapa mungkin, seberapa parah, dan apa tanda paling awalnya.

Contoh pada R-04: zona bercampur jarang terjadi, tetapi akibatnya luas jutaan meter persegi. Peluang rendah tidak berarti boleh diabaikan bila dampaknya tinggi dan pencegahannya murah.

Rujukan [P-xx] ada di [references.md](../references.md).
