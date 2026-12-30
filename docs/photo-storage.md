# Penyimpanan foto

Dokumen ini menjelaskan letak berkas foto dan cara menjaganya tetap cocok dengan database. Alur layarnya ada di [Foto Geotag](direct-geotagging.md).

**Phase 07, 29 Desember 2026**

> Sejak Phase 11, foto [Estimasi Objek](offset-geotagging.md) memakai jalur penyimpanan yang sama. Tidak ada tempat simpan kedua.

## Letak

```text
folder pribadi aplikasi/
├── geometric.sqlite
└── photos/
    ├── <id>.jpg            foto yang sudah tersimpan
    ├── staging/<id>.jpg    sedang ditulis
    └── trash/<id>.jpg      sedang dihapus
```

Nama berkas selalu 32 huruf heksadesimal dan `.jpg`. Nama lain ditolak sebelum menyentuh disk, sehingga tidak bisa menunjuk ke luar folder.

Hanya satu JPEG disimpan per foto, yaitu yang sudah bertulisan. Foto asli tanpa tulisan tidak disimpan, dan galeri HP tidak disentuh.

## Menyimpan dan menghapus

```mermaid
flowchart LR
  A["Tulis di staging"] --> B["Pindah ke photos"]
  B --> C["INSERT photo_points"]
  C --> D["Baca ulang keduanya"]
  D --> E["Hitungan naik"]
```

```mermaid
flowchart LR
  A["Pindah ke trash"] --> B["DELETE photo_points"]
  B --> C["Hapus dari trash"]
  B -- gagal --> D["Kembalikan ke photos"]
```

Langkah `DELETE` juga mengosongkan rujukan di sudut bidang yang memakai foto itu, dan melepasnya dari dokumentasi semua bidang. Koordinat, luas, dan keliling bidang tidak berubah.

SQLite tidak bisa membatalkan perubahan berkas. Urutan ini memastikan data tidak pernah menunjuk berkas yang belum selesai ditulis.

| Gagal di | Akibat |
|---|---|
| Menulis atau memindah berkas | Potongan dihapus, tidak ada data |
| Menulis data | Berkas dihapus, setelah dipastikan datanya memang tidak ada |
| Memindah ke `trash` | Tidak ada yang berubah |
| Menghapus data | Berkas, tautan dokumentasi, dan rujukan sudut kembali seperti semula |
| Membuang dari `trash` | Titik sudah terhapus, berkas dirapikan nanti |

## Setelah aplikasi berhenti mendadak

Pemeriksaan berjalan saat penyimpanan foto pertama kali dipakai. Database dibaca lebih dulu. Jika gagal, tidak ada berkas yang disentuh.

| Keadaan | Tindakan |
|---|---|
| Berkas dan data ada | Dibiarkan |
| Data ada, berkas hilang | Dibiarkan. Layar menampilkan "Berkas foto tidak ditemukan" |
| Berkas ada, data tidak ada | Dihapus setelah berumur 1 hari |
| Berkas di `staging` | Dihapus setelah berumur 1 hari |
| Berkas di `trash`, data ada | Dikembalikan |
| Berkas di `trash`, data tidak ada | Dihapus |

Jika database tidak berisi foto sama sekali, berkas di `photos` **tidak** dihapus. Database yang kosong bisa berarti database berganti, bukan foto yang memang sisa.

Contoh: aplikasi mati tepat setelah foto dipindah ke `trash`. Saat dibuka lagi, datanya masih ada, jadi foto dikembalikan dan pengguna tidak kehilangan apa pun.

Berkas sementara milik kamera dihapus setelah setiap foto. Jika aplikasi mati sebelum itu, berkasnya tertinggal di folder cache dan dibersihkan sistem.

## Privasi dan cadangan

- Foto dan koordinat **tidak dienkripsi** oleh aplikasi dan tidak ditulis ke log.
- JPEG tidak membawa EXIF, tetapi koordinatnya **terlihat di gambar**. Membagikan foto berarti membagikan lokasi.
- Menghapus aplikasi atau datanya menghapus foto dan database sekaligus.

Pengaturan cadangan **tidak diubah** dan masih menunggu keputusan:

| | Android | iOS |
|---|---|---|
| Keadaan sekarang | `allowBackup` bawaan, jadi aktif | Application Support ikut cadangan |
| Batas | Auto Backup dibatasi 25 MB per aplikasi | Mengikuti ruang iCloud |
| Risiko | Lewat batas itu, cadangan berhenti diperbarui | Foto lokasi ikut keluar dari HP |

Database dan foto harus diputuskan sebagai **satu kesatuan**. Mencadangkan database tanpa foto menghasilkan titik dengan "Berkas foto tidak ditemukan".

| Pilihan | Akibat |
|---|---|
| Keduanya tidak dicadangkan | Paling tertutup. HP hilang berarti data hilang |
| Hanya pindah langsung antar-HP | Data tidak masuk cloud, tetapi bisa pindah ke HP baru |
| Tetap seperti sekarang | Cadangan Android bisa berhenti setelah foto bertambah |

Lihat [Keamanan](16-security-and-reliability.md#yang-belum-terjawab).
