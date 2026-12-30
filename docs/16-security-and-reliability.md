# Keamanan, privasi, dan keandalan

Materi tentang melindungi data lokasi pengguna dan menjaga data tetap utuh saat terjadi kegagalan. Tabel ancaman ringkas ada di [10-system-architecture.md](10-system-architecture.md).

## Bagian A. Materi belajar

Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**Keamanan** mencegah akses dan perubahan yang tidak diinginkan. **Privasi** mengatur siapa tahu apa tentang pengguna. **Keandalan** menjaga hasil tetap benar walaupun ada kegagalan.

### 2. Tujuan

Membuat pengguna tidak kehilangan bukti lapangan dan tidak membagikan lokasi tanpa sadar.

### 3. Permasalahan yang diselesaikan

Aplikasi tanpa server terasa aman. Padahal foto membawa lokasi, berkas ekspor berpindah ke aplikasi lain, dan ponsel dapat mati di tengah penyimpanan.

### 4. Cara kerja

Untuk setiap data, ajukan empat pertanyaan: di mana disimpan, siapa dapat membacanya, apa yang terjadi bila hilang, dan apa yang terjadi bila setengah tersimpan.

### 5. Hubungan dengan GeoMetric

| Data | Letak | Bahaya utama |
|---|---|---|
| Foto dan koordinat | Folder aplikasi dan galeri | Lokasi lahan diketahui orang lain |
| Database | Penyimpanan internal | Rusak atau ikut backup |
| PDF dan KMZ | Dibagikan | Menyebar di luar kendali |
| Permintaan tile | Server peta | Penyedia tahu area yang dilihat |

### 6. Contoh kasus sederhana

Mengirim foto rumah lewat chat tampak biasa. Bila foto itu memuat koordinat, penerima juga mendapat alamat Anda.

### 7. Contoh teknis

Membersihkan nama bidang sebelum menjadi nama berkas:

```dart
String safeFileName(String name, String id) {
  final cleaned = name
      .replaceAll(RegExp(r'[^A-Za-z0-9 _-]'), '_')
      .trim();
  if (cleaned.replaceAll('_', '').trim().isEmpty) return id;
  return cleaned.length > 60 ? cleaned.substring(0, 60) : cleaned;
}
// '../../Kebun' -> '______Kebun'
```

Nama asli tetap tampil di laporan. Yang dibersihkan hanya nama berkasnya.

### 8. Diagram

```mermaid
flowchart TD
  J["Jepret"] --> T["Tulis berkas"]
  T -->|gagal| E1["Pesan galat, hitungan tetap"]
  T -->|berhasil| D["Simpan ke database"]
  D -->|gagal| H["Hapus berkas"] --> E1
  D -->|berhasil| N["Hitungan + 1"]
  X["Aplikasi mati di antara keduanya"] -.-> Y["Berkas yatim,<br/>dibersihkan saat dibuka"]
```

### 9. Alternatif pendekatan

| Topik | Usulan | Alternatif |
|---|---|---|
| Data tersimpan | Penyimpanan internal aplikasi | Enkripsi database. Menambah pengelolaan kunci |
| EXIF lokasi | Tentukan sadar, uji hasilnya | Hapus semua EXIF dari salinan yang dibagikan |
| Backup Android | Putuskan `allowBackup` | Biarkan bawaan |
| Kegagalan tulis | Hapus sementara dan tawarkan ulang | Antrean otomatis, berlebihan untuk satu pengguna |

### 10. Kelebihan dan kekurangan

**Kelebihan data lokal:** tanpa akun, tanpa server yang dapat dibobol, dan tetap bekerja tanpa internet. **Kekurangan:** ponsel hilang berarti data hilang, kecuali sudah diekspor.

### 11. Risiko dan keterbatasan

- Ponsel yang tidak terkunci dapat dibuka siapa saja. GeoMetric tidak punya kunci aplikasi, sesuai cakupan.
- Mulai Android 10, foto milik aplikasi sendiri dapat dikelola tanpa izin penyimpanan. Menghapus foto milik aplikasi lain perlu persetujuan pengguna [P-54].
- Lokasi pada EXIF disembunyikan Android dari aplikasi lain secara bawaan, kecuali ada izin khusus [P-54]. Itu tidak berlaku untuk berkas yang Anda bagikan sendiri.
- Audit keamanan paket belum dilakukan.

### 12. Kesimpulan pembelajaran

Keandalan dimulai dari urutan. Berkas dulu, data kemudian, sukses ditampilkan terakhir. Bila gagal, sisa yang tertinggal harus berupa sampah yang tidak berbahaya.

## Bagian B. Rincian

## Ancaman dan tindakan

| # | Ancaman | Contoh | Tindakan rancangan | Uji |
|---|---|---|---|---|
| 1 | Lokasi bocor lewat ekspor | KMZ diteruskan ke grup | Peringatan pada 24.02–24.04 | Tinjau manual |
| 2 | Path traversal | Nama `../../x` | Bersihkan nama berkas | Unit |
| 3 | XML rusak | Nama `Kebun <A&B>` | Pembangun XML, bukan sambungan string | Unit |
| 4 | Izin berlebihan | Lokasi latar belakang | Hanya kamera dan lokasi saat dipakai | Periksa manifest |
| 5 | Lokasi tiruan | Aplikasi fake GPS | Tandai titik. Android menyarankan penolakan hanya bila benar-benar perlu [P-10] | Perangkat |
| 6 | Hasil dikira resmi | Laporan dipakai dalam sengketa | BR-18 di setiap keluaran | Widget |
| 7 | Rilis tidak aman | Kunci debug | Kunci rilis sendiri, bukan bagian tahap ini | - |

Nomor 7 adalah temuan pada konfigurasi kode lama. Temuan ini hanya dicatat, tidak diperbaiki.

## Menguji kegagalan

| Titik gagal | Keadaan yang harus benar sesudahnya |
|---|---|
| Sebelum berkas ditulis | Tidak ada berkas, tidak ada data |
| Setelah berkas, sebelum database | Berkas yatim, dibersihkan |
| Di tengah transaksi bidang | Tidak ada bidang, sudut, atau tautan sebagian |
| Setelah hapus data, sebelum hapus berkas | Berkas yatim, dibersihkan |
| Di tengah ekspor | Hanya berkas sementara, dihapus |

Tidak satu pun titik di atas meninggalkan **data tanpa berkas**. Itulah inti [ADR-018](decisions/ADR-018-urutan-simpan-foto.md).

## Yang belum terjawab

1. Apakah foto perlu disalin ke galeri? Sejak Phase 07 foto hanya ada di folder pribadi aplikasi, tanpa EXIF. Koordinatnya tetap terbaca di gambar.
2. Apakah data ikut backup akun Google? Sejak Phase 06 pertanyaan ini nyata: `allowBackup` masih bawaan Android, sehingga `geometric.sqlite` bisa ikut dicadangkan. Di iOS, Application Support juga ikut cadangan perangkat. Sejak Phase 07 foto ada di folder yang sama, sehingga database dan foto harus diputuskan bersama. Pilihannya ada di [Penyimpanan foto](photo-storage.md#privasi-dan-cadangan). Menunggu keputusan.
3. Berapa lama berkas ekspor sementara disimpan?

## Referensi

[P-10] lokasi tiruan, [P-53] atomic commit, [P-54] penyimpanan media Android.
