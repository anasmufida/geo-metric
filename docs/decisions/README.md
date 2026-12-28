# Keputusan arsitektur (ADR)

Belum ada yang berstatus Accepted. **Proposed** siap diputuskan. **Pending Validation** butuh uji atau sumber resmi dulu.

| ADR | Keputusan | Status |
|---|---|---|
| [001](ADR-001-lingkup-produk.md) | Lingkup produk | Proposed |
| [002](ADR-002-arsitektur.md) | Feature-first dengan tiga lapisan | Proposed |
| [003](ADR-003-state-management.md) | Riverpod untuk state dan DI | Proposed |
| [004](ADR-004-database.md) | sqflite dengan tabel relasional | Proposed |
| [005](ADR-005-koordinat-dan-zona.md) | WGS84 disimpan, satu zona TM-3 per bidang | Proposed |
| [006](ADR-006-metode-ukur.md) | Luas dan keliling pada bidang TM-3 | Proposed |
| [007](ADR-007-datum.md) | DGN95 dianggap sama dengan WGS84 | Pending Validation |
| [008](ADR-008-salinan-koordinat.md) | Vertex menyimpan salinan koordinat | Proposed |
| [009](ADR-009-aturan-batas.md) | Foto di garis batas ikut menjadi dokumentasi | Proposed |
| [010](ADR-010-titik-pusat.md) | Centroid dengan titik pengganti | Proposed |
| [011](ADR-011-penyimpanan-foto.md) | Berkas foto: folder aplikasi dan galeri | Pending Validation |
| [012](ADR-012-offset.md) | Offset trigonometri dengan batas sudut | Pending Validation |
| [013](ADR-013-peta-dasar.md) | Esri World Imagery dan OpenStreetMap | Pending Validation |
| [014](ADR-014-isi-qr.md) | Isi dua kode QR | Pending Validation |
| [015](ADR-015-ambang-gps.md) | Akurasi buruk memberi peringatan | Pending Validation |
| [016](ADR-016-simpan-hasil-ukur.md) | Luas dan keliling disimpan dengan versi rumus | Proposed |
| [017](ADR-017-kode-lama.md) | Kedudukan kode lama | Proposed |
| [018](ADR-018-urutan-simpan-foto.md) | Berkas dulu, database kemudian | Proposed |

## Cara membaca ADR

ADR (Architecture Decision Record) mencatat **satu** keputusan: masalahnya, pilihan yang ada, dan alasannya. Semua ADR di sini memakai susunan yang sama: permasalahan, konteks, alternatif, cara kerja, kelebihan dan kekurangan, trade-off, rekomendasi, alasan, risiko, dan hal yang perlu divalidasi.

| Status | Arti |
|---|---|
| Proposed | Bahan keputusan lengkap, menunggu Anda |
| Pending Validation | Ada fakta yang harus dibuktikan dulu |
| Accepted | Disetujui Anda. Belum ada satu pun |

**Latihan:** tutup bagian Rekomendasi, pilih sendiri alternatifnya, lalu bandingkan alasan Anda.

## Yang berubah setelah riset sumber resmi

| ADR | Temuan baru |
|---|---|
| 005 | Parameter dan aturan zona cocok dengan peraturan dan EPSG |
| 007 | EPSG:15912 memakai pergeseran nol dengan ketelitian 1 m. Validasi tersisa: persetujuan kalimat asumsi |
| 009 | Sumber ray casting menegaskan titik di batas tidak pasti hasilnya |
| 012 | Galat azimut ponsel 1°–90°, sehingga batas 8,5° mungkin terlalu longgar |
| 013 | Ketentuan OSM sudah jelas, perjanjian Esri belum |
| 014 | Kapasitas QR membatasi WKT. Format Kimar tetap tidak ditemukan |
| 017 | Kode lama hanya bahan belajar |
