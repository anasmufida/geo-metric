# Metodologi pengembangan

**Stage 14.** Dokumen ini membahas cara kerja, bukan memulai pekerjaan. Tidak ada kode, repositori git, atau berkas uji yang dibuat.

## Bagian A. Materi belajar

Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**Metodologi pengembangan** adalah kebiasaan kerja yang disepakati: cara memecah tugas, memeriksa hasil, dan mencatat perubahan.

### 2. Tujuan

Membuat setiap baris kode nanti punya alasan, bukti, dan penjelasan yang dapat Anda sampaikan sendiri.

### 3. Permasalahan yang diselesaikan

Bekerja sendirian berarti tidak ada yang mengingatkan. Kesalahan yang paling sering: mengerjakan terlalu banyak sekaligus, lalu tidak tahu perubahan mana yang merusak.

### 4. Cara kerja

Satu putaran kecil per kebutuhan:

1. Pilih satu FR dan baca aturan serta layarnya.
2. Tulis contoh hasil yang benar.
3. Buat bagian terkecil yang menghasilkan contoh itu.
4. Periksa, rapikan, catat.

### 5. Hubungan dengan GeoMetric

Contoh memecah FR-02.2: hitung ukuran dari empat titik → tampilkan pin → pilih pin → urungkan → tolak bentuk silang → simpan. Setiap potongan dapat diperiksa sendiri.

### 6. Contoh kasus sederhana

Memasak sambil mencicipi. Mencicipi sekali setelah semua bumbu masuk membuat Anda tidak tahu bumbu mana yang salah.

### 7. Contoh teknis

Kartu kerja yang memadai:

```text
Judul      : Tolak bidang bersilangan
Kebutuhan  : FR-02.5, BR-07
Layar      : 09.10
Selesai bila:
  [ ] A-B-D-C ditolak dan menyebut dua sisi yang berpotongan
  [ ] A-B-C-D tetap diterima, dua arah putaran
  [ ] tidak ada baris baru di database saat ditolak
Bukan bagian: Gambar Manual
```

### 8. Diagram

```mermaid
flowchart LR
  P["Pahami"] --> C["Contoh hasil"] --> B["Bangun kecil"] --> U["Uji"] --> R["Rapikan"] --> N["Catat"] --> P
  U -->|gagal| B
```

### 9. Alternatif pendekatan

| Metode | Inti | Untuk proyek satu orang |
|---|---|---|
| Iteratif kecil (usulan) | Potongan yang selalu dapat dicoba | Cocok |
| Kanban | Batasi pekerjaan berjalan | Cocok digabung, batas satu |
| Scrum | Peran, sprint, rapat | Terlalu banyak peran |
| Waterfall | Tahap berurutan | Dokumen kuat, umpan balik terlambat |
| Test-driven | Uji ditulis lebih dulu | Sangat cocok untuk geospatial, kurang untuk tampilan |

### 10. Kelebihan dan kekurangan

**Kelebihan:** selalu ada versi yang jalan. **Kekurangan:** butuh disiplin berhenti di batas potongan.

### 11. Risiko dan keterbatasan

Bekerja sendiri tanpa peninjau membuat titik buta. Penggantinya: jelaskan potongan kode dengan lisan tanpa melihat layar, atau minta teman membaca kasus uji.

### 12. Kesimpulan pembelajaran

Definisi selesai yang jujur berisi tiga hal: **diuji, dapat dijelaskan, dan dicatat**. Kode yang jalan tetapi tidak dapat Anda jelaskan belum selesai untuk tugas ini.

## Bagian B. Rincian

## Definisi siap dan selesai

| Siap dikerjakan | Selesai |
|---|---|
| FR dan BR diketahui | Kriteria penerimaan terpenuhi |
| Layar dan keadaan gagal diketahui | Uji yang relevan lulus |
| ADR terkait disetujui | Keadaan gagal ditangani |
| Contoh hasil benar tersedia | Anda dapat menjelaskannya dalam dua menit |

## Konsep version control

Materi untuk dipelajari. Repositori **tidak** dibuat pada tahap ini.

- **Commit** adalah titik simpan dengan alasan. Satu commit, satu maksud.
- **Branch** adalah jalur kerja terpisah. Untuk satu orang, branch pendek per fitur sudah cukup.
- **Diff** adalah bahan belajar sebelum sidang: apa yang berubah dan mengapa.

Temuan: proyek belum memakai version control, sehingga perubahan tidak dapat dikembalikan. Dampaknya tercatat sebagai R-08. Keputusan memulainya ada pada Anda.

## Meninjau kode sendiri

1. Apakah layar menghitung sesuatu yang seharusnya di domain?
2. Apakah ada dua `double` yang dapat tertukar?
3. Apa yang terjadi bila baris ini gagal?
4. Adakah angka tanpa nama dan alasan?
5. Dapatkah saya menjelaskan setiap paket yang diimpor?

## Memakai bantuan AI secara bertanggung jawab

- Minta penjelasan dan alternatif, bukan hanya kode.
- Cocokkan rumus dengan hitungan tangan memakai persegi panjang 120 × 80.
- Jangan memasukkan hasil uji yang tidak pernah dijalankan.
- Ikuti aturan mata kuliah tentang penggunaan AI. Aturannya belum ditemukan di sumber.

## Dari metodologi ke pengujian

Stage 15 dibahas di [14-testing-strategy.md](14-testing-strategy.md). Nomor berkas dan nomor stage berbeda karena berkas itu sudah ada lebih dulu.

## Referensi

Bagian ini memakai konsep umum rekayasa perangkat lunak dan sumber internal proyek. Belum ada buku rekayasa perangkat lunak yang dibuka, sehingga definisi metode berstatus **Pending Validation** bila akan dikutip.
