# Belajar membaca desain

Pintu masuk folder `figma/`. Materi ini menjelaskan cara mengubah 116 gambar layar menjadi pemahaman tentang alur, keadaan, dan komponen. Empat hal di Figma diubah atas permintaan Anda: Pengaturan dihapus, navigasi menjadi pil mengambang, desain dirapikan memakai komponen global, dan enam perbaikan alur (A1–A6) diterapkan.

## Bagian A. Materi belajar

Panduan membaca dan soal latihan ada di [learning-guide.md](../learning-guide.md).

### 1. Definisi

**UX** adalah pengalaman mencapai tujuan. **UI** adalah tampilannya. **Design system** adalah kumpulan token, komponen, dan aturan yang membuat tampilan konsisten.

### 2. Tujuan

Membaca maksud di balik gambar: apa yang dapat dilakukan pengguna, apa yang terjadi sesudahnya, dan apa yang belum digambar.

### 3. Permasalahan yang diselesaikan

Menyalin 116 frame menjadi 116 halaman akan menghasilkan banyak kode kembar. Sebagian besar frame hanyalah layar yang sama dengan data berbeda.

### 4. Cara kerja

1. **Kelompokkan** frame dengan judul dan susunan yang sama.
2. **Bandingkan** apa yang berbeda. Perbedaan itulah *state*.
3. **Ikuti** prototipe untuk menemukan urutan.
4. **Cari yang hilang:** memuat, kosong, gagal, dan sedang menyimpan.
5. **Hubungkan** dengan FR dan BR.

### 5. Hubungan dengan GeoMetric

116 frame dapat diwakili 25 widget usulan ditambah satu share sheet milik Android. Kelompok terbesar adalah penyusunan bidang dari foto: 17 frame untuk satu halaman.

### 6. Contoh kasus sederhana

Lampu lalu lintas punya tiga gambar, tetapi hanya satu benda dengan tiga keadaan. Frame 09.02, 09.03, dan 09.05 juga demikian.

### 7. Contoh teknis

Membandingkan dua frame:

| | 09.03 | 09.05 |
|---|---|---|
| Judul | 2 titik dipilih | 4 titik dipilih |
| Luas | — | 9.600 m² |
| Pesan | Pilih 1 titik lagi | Batas terbentuk · 4 koordinat unik |
| Tombol Selesai | Nonaktif | Aktif |
| Garis | Kuning, terbuka | Kuning, tertutup dan terisi |

Kesimpulannya, satu halaman dengan masukan `selectedIds`. Judul, pesan, dan tombol **diturunkan** dari daftar itu, tidak disimpan sendiri.

### 8. Diagram

```mermaid
flowchart LR
  F["116 frame"] --> K["Kelompok layar"] --> S["State"] --> W["25 widget usulan"]
  T["Token"] --> C["Komponen"] --> W
  B["Aturan bisnis"] --> S
```

### 9. Alternatif pendekatan

| Cara menerjemahkan desain | Kapan |
|---|---|
| Kelompokkan menjadi state (usulan) | Desain memuat banyak variasi |
| Satu frame satu halaman | Prototipe sekali pakai |
| Kode otomatis dari Figma | Potongan tampilan kecil, bukan alur |

### 10. Kelebihan dan kekurangan

**Kelebihan:** kode sedikit dan konsisten. **Kekurangan:** perlu waktu membaca sebelum membangun, dan hasil pengelompokan harus diperiksa kembali.

### 11. Risiko dan keterbatasan

Prototipe Figma adalah ilustrasi. Foto, peta, dan angkanya contoh tetap, sehingga beberapa gambar tidak sesuai dengan teksnya. Contoh: 02.01 menulis koordinat patok barat laut, tetapi titik biru berada di tengah kebun.

### 12. Kesimpulan pembelajaran

Desain memberi tahu keadaan yang diinginkan. Tugas Anda menemukan keadaan yang **tidak** digambar, karena di sanalah aplikasi biasanya gagal.

## Bagian B. Rincian

## Isi folder

| Berkas | Menjawab |
|---|---|
| [screen-inventory.md](screen-inventory.md) | Ada layar apa saja? |
| [navigation-flow.md](navigation-flow.md) | Dari mana ke mana? |
| [flow-analysis.md](flow-analysis.md) | Alur mana yang membingungkan dan apa usulannya? |
| [ui-state-matrix.md](ui-state-matrix.md) | Keadaan apa yang ada dan yang belum? |
| [design-system.md](design-system.md) | Warna, huruf, dan ukuran apa? |
| [component-inventory.md](component-inventory.md) | Bagian mana yang dipakai ulang, dan menjadi widget Flutter apa? |
| [requirement-traceability.md](requirement-traceability.md) | Layar ini untuk kebutuhan apa? |
| [ui-ux-audit.md](ui-ux-audit.md) | Apa yang perlu diperbaiki? |

## Cakupan pemeriksaan

Semua layar sudah dilihat sebagai gambar: 117 layar pada pemeriksaan awal, lalu 9 layar lagi setelah navigasinya diubah. Sesudah perapian dan perbaikan alur, hanya sebagian layar yang dilihat ulang sebagai gambar. New Flow sekarang berisi **116 layar**. Teks, struktur, dan prototipenya dibaca lebih dulu. Gambar dilihat pada skala kecil, sehingga perbedaan beberapa piksel tidak dinilai.

## Istilah design system

| Istilah | Arti | Contoh |
|---|---|---|
| Token | Nilai bernama | Ink `#202020` |
| Komponen | Bagian yang dipakai ulang | Tombol utama |
| Varian | Bentuk lain dari komponen yang sama | Aktif, nonaktif |
| State | Keadaan saat berjalan | Mencari lokasi |
| Interaksi | Reaksi terhadap tindakan | Ketuk pin lalu buka 06.03 |

## Latihan

1. Buka 07.04, 07.06, dan 07.08. Tulis satu-satunya data yang berubah selain foto dan koordinat.
2. Cari tiga layar yang membutuhkan keadaan "sedang menyimpan".
3. Tentukan apakah 27.05 perlu menjadi halaman atau cukup pesan di kamera. Tulis alasannya.

## Referensi

Sumber: Figma New Flow (`28:44828`) dan Design System and Draft (`0:1`). Ukuran sentuh: [P-55] di [references.md](../references.md).
