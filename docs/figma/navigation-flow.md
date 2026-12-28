# Alur navigasi New Flow

Sumber: prototipe halaman New Flow. Penilaian alur per tugas beserta usulan perbaikannya ada di [flow-analysis.md](flow-analysis.md). Sebelum Pengaturan dihapus ada 1.070 interaksi pada 500 node, dan jumlah barunya belum dihitung ulang. Titik mulai prototipe: 01.01, 01.02, 18.01, 27.01, 27.04.

## Tiga tab

| Tab | Layar | Isi | Catatan |
|---|---|---|---|
| Beranda | 01.01 | Peta mini, jumlah titik, dua kartu aktivitas | Tanpa daftar survei gabungan |
| Peta | 01.02 | Pin, bidang, kontrol peta, dua aktivitas | Bar tab tampil di 01.02, tidak pada detail titik dan bidang |
| Riwayat | 18.01, 18.02 | Tab Titik Foto dan Bidang | Dua daftar terpisah |

### Bentuk bar navigasi

Bar navigasi berupa **pil mengambang** di tengah bawah, bukan bar hitam selebar layar. Komponennya `Navigation/Floating` dengan varian Home, Map, dan Surveys, dipakai di 13 layar.

| Bagian | Nilai |
|---|---|
| Pil | 170 × 58, `#F0F0F0`, 20 px dari bawah |
| Tab | 54 × 54, jarak 2, ikon 24 |
| Tab aktif | Lingkaran hitam, ikon putih |
| Latar | Gradasi putih setinggi 98, supaya isi memudar di belakang pil |

**Akibat untuk rancangan:** isi daftar bergulir di belakang pil. Daftar butuh ruang kosong di bawah minimal setinggi pil dan jaraknya (78 px), ditambah area aman perangkat. Tanpa itu, baris terakhir tertutup.

### Yang dulu ada di Pengaturan

| Fungsi | Jalan masuk sekarang |
|---|---|
| Peta dasar | Tombol Layer di peta, 02.08 |
| Tampilkan pin | Tombol mata di 01.02, baris "Titik foto di peta" di 18.01 |
| Panduan | Layar 09.xx, 10.xx, dan 23.12 saja |
| Tentang dan versi aplikasi | Tidak ada |
| Atribusi OpenStreetMap | Peta jalan, 02.04. Lihat temuan 6 pada [ui-ux-audit.md](ui-ux-audit.md) |

## Grafik navigasi

```mermaid
flowchart TD
  subgraph Tab
    H["01.01 Beranda"]
    P["01.02 Peta"]
    R["18.01 / 18.02 Riwayat"]
  end
  SN0["00.01 Splash native"] --> S["00.02 Splash memuat"]
  S -->|data siap| H
  H -->|Foto Geotag| M["03.01 Pilih posisi"]
  P -->|Foto Geotag| M
  H -->|Buat Bidang| B["01.03 Pilih metode"]
  P -->|Buat Bidang| B
  M -->|Posisi Saya| K["03.02 Kamera beruntun"]
  M -->|Estimasi Objek| O["04.01 Bidik objek"]
  K -->|jepret, simpan| K
  O -->|valid| OD["04.05 Titik tersimpan"]
  O -->|tidak valid| OX["04.03 Bidik ulang"]
  OX --> O
  OD -->|Foto Lagi, tombol utama| O
  K -->|Buat Bidang| F["09.01 Dari Titik Foto"]
  OD -->|Buat Bidang| F
  B -->|Dari Titik Foto| F
  B -->|Gambar Manual| G["13.01 Gambar Manual"]
  F -->|bersilangan| X["09.10 Perbaiki urutan"]
  X --> F
  F -->|Selesai| N["Panel nama 11.08 / 16.06"]
  G -->|Selesai| N2["Panel nama 14.05 / 13.09"]
  G --> V["13.06 Edit posisi"]
  G --> SN["02.10 Tempel ke foto"]
  N -->|Simpan| D["17.01 Detail bidang"]
  N2 -->|Simpan| D
  D --> L["23.02 Laporan"]
  D --> E["24.01 Ekspor"]
  L --> E
  E --> E2["24.02 Siap dibagikan"]
  E2 -->|Simpan| E3["24.05 Berkas tersimpan"]
  E3 -->|Selesai| D
  R --> D
  R --> T["06.01 Titik foto"]
  T --> Z["05.04 Foto penuh"]
  T --> Q["19.01 Hapus titik"]
  D --> Q2["18.10 Hapus bidang"]
```

## Jenis tampilan

| Jenis | Contoh | Perilaku kembali |
|---|---|---|
| Halaman penuh | 03.02, 04.01, 09.01, 13.01, 23.02 | Tombol kembali. Jika ada sketsa, minta konfirmasi dulu |
| Bottom sheet | 03.01, 01.03, 16.06, 17.01, 24.01 | Batal, geser turun, atau tombol kembali menutup sheet |
| Dialog konfirmasi | 09.06, 13.10, 18.08–18.10, 19.01–19.06 | Batal tidak mengubah data |
| Share sheet Android | 24.06 | Dikelola sistem. Jangan dibuat ulang sebagai halaman Flutter |

## Pembatalan

| Kejadian | Yang dibuang | Yang tetap |
|---|---|---|
| Keluar dari kamera | Tidak ada | Semua foto yang sudah tersimpan |
| 09.06 "Ya, batalkan" | Urutan pin | Titik foto |
| 13.10 | Sudut yang belum disimpan | Titik foto dan bidang lama |
| Batal pada panel nama | Nama yang diketik | Sketsa, pengguna kembali ke sesi pengukuran |
| Batal ekspor | Berkas sementara | Bidang |

## Temuan

1. **27.01 dan 27.04 tidak terhubung** dari alur utama. Tombol "Buka pengaturan" di 27.01 berarti pengaturan izin Android, jadi di prototipe tidak punya tujuan. Pemicu di aplikasi: izin ditolak saat membuka 03.02, 04.01, atau 02.01.
2. **27.02 hanya dapat dicapai lewat 27.08.** Di aplikasi, offline sebaiknya berupa banner, bukan halaman yang memblokir, karena NFR-04 meminta data lokal tetap terbaca.
3. **09.10 hanya muncul dari 10.06 dan 10.07.** Itu tepat, karena menambah pin terakhir dari urutan 1·2·4 atau 1·3·4 menghasilkan silang. Aplikasi harus memeriksanya untuk semua urutan.
4. **Selesai diperbaiki.** "Simpan" pada 24.02–24.04 membuka 24.05 "Berkas tersimpan", lalu kembali ke layar tempat ekspor dimulai. Sebelumnya langsung ke Peta (usulan A4).
5. **24.06 "Selesai" berada di dalam share sheet sistem.** Aplikasi tidak dapat mengatur isi sheet itu.

## Pemeriksaan tautan setelah perapian

Tautan 115 layar pada saat itu dibandingkan dengan data sebelum perapian. Tujuan tombol tetap sama, dengan dua jenis tautan yang tidak dipasang lagi:

- Tombol kembali yang tidak terlihat pada 19.07–19.10.
- Ketukan pada tab yang **sedang aktif** di 18.03–18.07. Dulu, menekan tab aktif pada Riwayat kosong membuka daftar yang berisi.

Setelah pemeriksaan ini, usulan A1–A6 mengubah tujuan beberapa tombol dengan sengaja. Daftarnya ada di [flow-analysis.md](flow-analysis.md).

## Pemetaan ke GoRouter (usulan)

`StatefulShellRoute` untuk tiga tab. Rute penuh di luar shell: `/capture`, `/capture/offset`, `/parcel/new/photos`, `/parcel/new/draw`, `/parcel/:id`, `/parcel/:id/report`, `/photo/:id`, `/guide`. Sheet dan dialog tidak perlu rute. Pencegahan keluar tanpa sengaja memakai `PopScope`.
