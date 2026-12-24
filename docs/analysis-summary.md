# GeoMetric: pintu masuk dokumentasi belajar

27 Desember 2026. Dokumentasi ini untuk **memahami** GeoMetric: masalahnya, ilmu GIS di baliknya, dan alasan setiap rancangan. Acuan layar dan alur adalah Figma **New Flow**. Tidak ada kode atau dependensi yang diubah, dan belum ada ADR yang disetujui. Atas permintaan Anda, empat hal di Figma diubah: Pengaturan dihapus, bar navigasi menjadi pil mengambang, desain dirapikan dengan komponen global, dan enam perbaikan alur diterapkan.

## Mulai dari mana

| Tujuan Anda | Buka |
|---|---|
| Belajar berurutan, Stage 01–15 | [learning-guide.md](learning-guide.md) |
| Mencari arti istilah | [glossary.md](glossary.md) |
| Memahami desain layar | [figma/README.md](figma/README.md) |
| Memilih keputusan | [decisions/README.md](decisions/README.md) |
| Memeriksa sumber sebuah klaim | [references.md](references.md) |
| Melihat jawaban riset | [technical-research.md](technical-research.md) |

## Empat fase belajar

| Fase | Stage | Dokumen |
|---|---|---|
| A. Memahami | 01–04 | [01](01-product-concept.md), [02](02-domain-understanding.md), [03](03-coordinate-system.md), [04](04-gps-and-mobile-sensors.md) |
| B. Merumuskan | 05–07 | [05](05-software-requirements.md), [06](06-business-rules-and-flow.md), [07](07-spatial-algorithms.md) |
| C. Merancang | 08–13 | [08](08-domain-data-modeling.md), [09](09-database-design.md), [10](10-system-architecture.md), [15](15-design-patterns.md), [16](16-security-and-reliability.md), [11](11-technology-selection.md), [12](12-flutter-project-structure.md), [13](13-implementation-roadmap.md) |
| D. Cara kerja | 14–15 | [17](17-development-methodology.md), [14](14-testing-strategy.md) |

Nomor berkas 14 berisi Stage 15, karena berkas itu dibuat lebih dulu. Stage 14 dan 15 hanya membahas metodologi.

## 1. Inti yang harus dipahami

GeoMetric mengubah foto berkoordinat menjadi bidang tanah yang punya luas, keliling, dan laporan. Lima gagasan menopangnya:

1. **Derajat bukan meter.** Koordinat GPS diproyeksikan ke TM-3 dulu, baru dihitung. Bidang contoh menjadi 9.597,78 m². Rumus bola pada kode lama memberi 9.638 m².
2. **Satu bidang, satu zona.** Mencampur zona di bujur 111° mengubah 9.605 m² menjadi 26 juta m².
3. **Rumus benar tidak berarti posisi akurat.** Distorsi TM-3 di bawah 0,05%, sedangkan galat ponsel beberapa meter.
4. **Bidang menyalin koordinat.** Foto boleh dihapus tanpa merusak bidang.
5. **Hasilnya estimasi**, bukan bukti batas legal.

## 2. Sumber

Dipelajari: brief, spesifikasi, Figma, 46 dokumen terdahulu, sumber resmi, dan kode lama sebagai pembanding. Tidak tersedia: formulir analisis kebutuhan dan aplikasi referensi. Rincian: [00-project-overview.md](00-project-overview.md).

## 3. Pemahaman produk

Surveyor memotret patok, menyusun titik menjadi bidang, lalu menyerahkan laporan. Hasilnya estimasi, bukan bukti legal. Lihat [01-product-concept.md](01-product-concept.md).

## 4. Inventaris fitur

| Fitur | Isi | Pelajaran dari kode lama |
|---|---|---|
| FR-01 | Kamera beruntun, estimasi objek, detail titik | Satu foto per sesi, tanpa estimasi |
| FR-02 | Dari titik foto, gambar manual, validasi, simpan | Gambar manual saja, rumus bola |
| FR-03 | Riwayat, hapus, laporan, PDF, KMZ, QR | PDF sederhana, tanpa KMZ dan QR |

## 5. Alur bisnis

22 aturan bisnis dan enam diagram aktivitas ada di [06-business-rules-and-flow.md](06-business-rules-and-flow.md). Aturan terpenting: bidang menyimpan salinan koordinat, dan foto baru dihitung tersimpan setelah berkas serta data masuk.

## 6. Figma

- **116 layar** dalam 21 kelompok dengan tiga tab, semuanya sudah dilihat sebagai gambar. Semuanya dapat diwakili 25 widget usulan dan satu share sheet Android.
- Belum digambar: menyimpan, mengekspor, gagal tulis, sensor tidak ada, dan bidang manual tidak valid.
- Bagian yang berulang sudah menjadi komponen global, dan setiap komponen dipetakan ke usulan widget Flutter.
- Analisis alur memuat 16 usulan. Enam (kelompok A) sudah diterapkan, sepuluh (B dan C) ditunda: [figma/flow-analysis.md](figma/flow-analysis.md).
- Audit memuat 29 temuan, tiga sudah selesai. Yang terpenting dan masih terbuka: 09.10 tidak memperlihatkan garis silang, atribusi Esri tidak terlihat, dan 18.08 tidak menjelaskan nasib berkas galeri.

## 7. GIS dan algoritma

Sembilan algoritma dijelaskan dari analogi sampai rumus di [07-spatial-algorithms.md](07-spatial-algorithms.md). Angka contohnya dihitung dengan skrip terpisah, bukan oleh aplikasi.

## 8. Model domain

Dua aggregate: PhotoPoint dan Parcel. Vertex bagian dari Parcel. Dari 17 kandidat, dua digabung ke model lain.

## 9. Database

Empat tabel SQLite dengan foreign key. Skema dan perilaku hapusnya sudah dicoba di database sementara, bukan di aplikasi. Usulan library: sqflite.

## 10. Arsitektur

Feature-first, tiga lapisan, dan satu modul `geospatial` yang dapat diuji tanpa Flutter.

Pola yang dipakai dijelaskan di [15-design-patterns.md](15-design-patterns.md), dan perlindungan data di [16-security-and-reliability.md](16-security-and-reliability.md).

## 11. Teknologi

Sebagian besar paket yang terpasang tetap cocok. Tambahan yang mungkin perlu: pembaca orientasi, deklinasi, galeri, dan pemilih folder. Versi terbaru `printing`, `path_provider`, dan `flutter_bloc` tidak dapat dipakai pada Flutter 3.44.1.

## 12. Hasil riset sumber resmi

| Topik | Hasil | Status |
|---|---|---|
| Parameter dan zona TM-3 | Cocok dengan PMNA/KBPN 3/1997 Pasal 3 dan EPSG | Terverifikasi |
| DGN95 dan WGS84 | EPSG memakai pergeseran nol, ketelitian 1 m | Terverifikasi |
| Acuan nasional sekarang | SRGI2013 | Terverifikasi |
| Akurasi lokasi Android | Radius dengan keyakinan 68% | Terverifikasi |
| Azimut ponsel | Galat 1°–90° pada satu penelitian | Terverifikasi, HP Anda belum diuji |
| Ketentuan OSM | Boleh dengan syarat | Terverifikasi |
| Perjanjian Esri, cetak citra di PDF | Belum dibaca | Pending Validation |
| Format QR Kimar | Dokumentasi tidak ditemukan | Pending Validation |

Risiko dan keterbatasan: [risks/risk-register.md](risks/risk-register.md). Belum ada pengujian di perangkat, sehingga tidak ada klaim akurasi.

## 13. Keputusan terbuka

| # | Pertanyaan | Usulan | Dibahas di |
|---|---|---|---|
| 1 | Bagaimana kedudukan kode lama? | Bahan belajar saja, tidak membatasi rancangan | ADR-017 |
| 2 | sqflite atau Drift? | sqflite | ADR-004 |
| 3 | Batas jarak estimasi objek? | Depresi minimal 8,5°, diuji dulu | ADR-012 |
| 4 | Foto di galeri, folder aplikasi, atau keduanya? | Keduanya | ADR-011 |
| 5 | GPS lebih buruk dari 5 m diblokir? | Peringatan saja | ADR-015 |
| 6 | Foto tepat di batas ikut dokumentasi? | Ya | ADR-009 |
| 7 | Geometri bidang tersimpan boleh diedit? | Tidak pada versi ini, New Flow tidak menampilkannya | Dokumen 08 |
| 8 | Data di aplikasi lama perlu dipindahkan? | Tidak, bila hanya data uji | Dokumen 09 |
| 9 | Format QR Kimar dan perjanjian Esri? | Pindai QR dari aplikasi referensi, baca perjanjiannya | ADR-013, ADR-014 |
| 10 | Kalimat asumsi datum di laporan? | Sebut pergeseran nol dan ketelitian 1 m | ADR-007 |

Delapan belas ADR lengkap ada di [decisions/README.md](decisions/README.md). ADR 002 dan 003 sudah Accepted, enam berstatus Pending Validation, sisanya Proposed.

## Pemisahan bukti

| Kategori | Isi |
|---|---|
| **Fakta dari sumber** | 116 layar, 21 kelompok. Token Figma. Kode memakai bola bumi. 5 widget test lulus. Versi paket. Hasil hitung TM-3. Parameter TM-3, arti akurasi Android, dan syarat OSM dari sumber resmi |
| **Keputusan yang disetujui** | Yang tertulis di brief: Android, Flutter, satu pengguna, data lokal, tanpa backend, judul, tiga FR, New Flow sebagai acuan. **Belum ada ADR yang disetujui** |
| **Asumsi** | Masalah surveyor. DGN95 = WGS84 dalam 1 m. Galat GPS antar sudut saling bebas. Data lama hanya data uji |
| **Rekomendasi** | Semua ADR, BR-13 di batas, batas toleransi, struktur folder, urutan rencana |
| **Belum terverifikasi** | Akurasi GPS dan offset, format Kimar, perjanjian Esri, aplikasi referensi, perilaku galeri Android |

## 14. Daftar dokumen

**55 berkas**, semuanya di `docs/`: 46 yang sudah ada dan 9 yang baru.

| Path | Tujuan |
|---|---|
| [00-project-overview.md](00-project-overview.md) | Sumber, label bukti, peta dokumen |
| [01-product-concept.md](01-product-concept.md) | Masalah, pengguna, cakupan |
| [02-domain-understanding.md](02-domain-understanding.md) | Konsep GIS |
| [03-coordinate-system.md](03-coordinate-system.md) | TM-3, zona, verifikasi angka |
| [04-gps-and-mobile-sensors.md](04-gps-and-mobile-sensors.md) | GNSS, sensor, kondisi gagal |
| [05-software-requirements.md](05-software-requirements.md) | FR, NFR, perbedaan sumber, gap kode |
| [06-business-rules-and-flow.md](06-business-rules-and-flow.md) | Aturan bisnis dan diagram alur |
| [07-spatial-algorithms.md](07-spatial-algorithms.md) | Sembilan algoritma |
| [08-domain-data-modeling.md](08-domain-data-modeling.md) | Model domain |
| [09-database-design.md](09-database-design.md) | ERD, skema, transaksi |
| [10-system-architecture.md](10-system-architecture.md) | Lapisan, galat, keamanan |
| [11-technology-selection.md](11-technology-selection.md) | Paket, versi, lisensi |
| [12-flutter-project-structure.md](12-flutter-project-structure.md) | Folder dan modul |
| [13-implementation-roadmap.md](13-implementation-roadmap.md) | Status dokumentasi dan rencana urutan |
| [14-testing-strategy.md](14-testing-strategy.md) | Matriks uji |
| [15-design-patterns.md](15-design-patterns.md) | Sembilan pola rancangan (baru) |
| [16-security-and-reliability.md](16-security-and-reliability.md) | Privasi, ancaman, kegagalan (baru) |
| [17-development-methodology.md](17-development-methodology.md) | Cara kerja, Stage 14 (baru) |
| [analysis-summary.md](analysis-summary.md) | Pintu masuk utama |
| [glossary.md](glossary.md) | Arti istilah (baru) |
| [learning-guide.md](learning-guide.md) | Urutan belajar, soal, latihan (baru) |
| [references.md](references.md) | Pustaka dan status verifikasi (baru) |
| [technical-research.md](technical-research.md) | Jawaban 12 pertanyaan riset (baru) |
| [decisions/ADR-001-lingkup-produk.md](decisions/ADR-001-lingkup-produk.md) | ADR-001: Lingkup produk |
| [decisions/ADR-002-arsitektur.md](decisions/ADR-002-arsitektur.md) | ADR-002: Feature-first dengan tiga lapisan |
| [decisions/ADR-003-state-management.md](decisions/ADR-003-state-management.md) | ADR-003: Riverpod untuk state dan DI |
| [decisions/ADR-004-database.md](decisions/ADR-004-database.md) | ADR-004: sqflite dengan tabel relasional |
| [decisions/ADR-005-koordinat-dan-zona.md](decisions/ADR-005-koordinat-dan-zona.md) | ADR-005: WGS84 disimpan, satu zona TM-3 per bidang |
| [decisions/ADR-006-metode-ukur.md](decisions/ADR-006-metode-ukur.md) | ADR-006: Luas dan keliling pada bidang TM-3 |
| [decisions/ADR-007-datum.md](decisions/ADR-007-datum.md) | ADR-007: DGN95 dianggap sama dengan WGS84 |
| [decisions/ADR-008-salinan-koordinat.md](decisions/ADR-008-salinan-koordinat.md) | ADR-008: Vertex menyimpan salinan koordinat |
| [decisions/ADR-009-aturan-batas.md](decisions/ADR-009-aturan-batas.md) | ADR-009: Foto di garis batas ikut menjadi dokumentasi |
| [decisions/ADR-010-titik-pusat.md](decisions/ADR-010-titik-pusat.md) | ADR-010: Centroid dengan titik pengganti |
| [decisions/ADR-011-penyimpanan-foto.md](decisions/ADR-011-penyimpanan-foto.md) | ADR-011: Berkas foto: folder aplikasi dan galeri |
| [decisions/ADR-012-offset.md](decisions/ADR-012-offset.md) | ADR-012: Offset trigonometri dengan batas sudut |
| [decisions/ADR-013-peta-dasar.md](decisions/ADR-013-peta-dasar.md) | ADR-013: Esri World Imagery dan OpenStreetMap |
| [decisions/ADR-014-isi-qr.md](decisions/ADR-014-isi-qr.md) | ADR-014: Isi dua kode QR |
| [decisions/ADR-015-ambang-gps.md](decisions/ADR-015-ambang-gps.md) | ADR-015: Akurasi buruk memberi peringatan |
| [decisions/ADR-016-simpan-hasil-ukur.md](decisions/ADR-016-simpan-hasil-ukur.md) | ADR-016: Luas dan keliling disimpan dengan versi rumus |
| [decisions/ADR-017-kode-lama.md](decisions/ADR-017-kode-lama.md) | ADR-017: Kedudukan kode lama |
| [decisions/ADR-018-urutan-simpan-foto.md](decisions/ADR-018-urutan-simpan-foto.md) | ADR-018: Berkas dulu, database kemudian |
| [decisions/README.md](decisions/README.md) | Indeks ADR |
| [diagrams/README.md](diagrams/README.md) | Indeks diagram |
| [diagrams/architecture.md](diagrams/architecture.md) | Context sampai sequence |
| [diagrams/domain-model.md](diagrams/domain-model.md) | Domain, class, siklus hidup |
| [figma/README.md](figma/README.md) | Materi membaca desain (baru) |
| [figma/component-inventory.md](figma/component-inventory.md) | Komponen global dan peta widget Flutter |
| [figma/flow-analysis.md](figma/flow-analysis.md) | Analisis alur dan usulan perbaikannya |
| [figma/design-system.md](figma/design-system.md) | Token dan pemetaan tema |
| [figma/navigation-flow.md](figma/navigation-flow.md) | Grafik navigasi |
| [figma/requirement-traceability.md](figma/requirement-traceability.md) | Layar ke kebutuhan |
| [figma/screen-inventory.md](figma/screen-inventory.md) | 116 layar |
| [figma/ui-state-matrix.md](figma/ui-state-matrix.md) | State per layar |
| [figma/ui-ux-audit.md](figma/ui-ux-audit.md) | Temuan UI/UX |
| [risks/risk-register.md](risks/risk-register.md) | Risiko |

## 15. Batas tahap ini

Tahap ini berhenti pada dokumentasi. Rencana dan ADR adalah bahan belajar dan diskusi, bukan instruksi kerja. Status ADR hanya berubah bila Anda yang memutuskan.
