# Strategi pengujian

## Bagian A. Materi belajar

**Stage 15 Testing Strategy.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**Strategi pengujian** menentukan apa yang diuji, pada lapisan mana, dengan data apa, dan apa arti lulus.

### 2. Tujuan

Memberi bukti bahwa aplikasi benar pada hal yang penting, dan mengatakan dengan jujur apa yang belum terbukti.

### 3. Permasalahan yang diselesaikan

"Sudah saya coba dan jalan" hanya membuktikan satu keadaan. Luas yang salah 0,42% tidak akan terlihat dengan mencoba, tetapi langsung terlihat pada uji angka.

### 4. Cara kerja

1. Uji angka dengan jawaban yang dihitung di luar aplikasi.
2. Uji aturan pada tepinya: 2 dan 3 titik, di batas dan di luar.
3. Uji alur dengan perangkat tiruan.
4. Uji perangkat untuk hal yang tidak dapat ditiru: GPS, kompas, izin.

Makin ke bawah makin sedikit jumlahnya, makin mahal, dan makin dekat kenyataan.

### 5. Hubungan dengan GeoMetric

50 kasus uji menghubungkan ALG, BR, dan FR. Statusnya ada di kolom terakhir matriks.

### 6. Contoh kasus sederhana

Timbangan dapur diuji dengan anak timbangan 1 kg yang diketahui beratnya, bukan dengan tepung. Persegi panjang 120 × 80 adalah anak timbangan kita.

### 7. Contoh teknis

Bentuk uji Arrange-Act-Assert (contoh belajar, tidak dibuat sebagai berkas):

```dart
test('T-10 luas tidak bergantung arah', () {
  final v = [(e: 0.0, n: 0.0), (e: 120.0, n: 0.0),
             (e: 120.0, n: 80.0), (e: 0.0, n: 80.0)];       // arrange
  final maju = shoelace(v);                                  // act
  final mundur = shoelace(v.reversed.toList());
  expect(maju, closeTo(9600, 1e-6));                         // assert
  expect(mundur, closeTo(maju, 1e-6));
});
```

### 8. Diagram

```mermaid
flowchart TD
  U["Unit: 28 kasus, rumus dan aturan"] --> W["Widget: 6 kasus, tampilan state"]
  W --> I["Integrasi: 9 kasus, alur dan penyimpanan"]
  I --> P["Perangkat: 7 kasus, sensor dan izin"]
```

### 9. Alternatif pendekatan

| Pendekatan | Cocok | Catatan |
|---|---|---|
| Banyak unit, sedikit integrasi (usulan) | Aplikasi dengan rumus | Perlu rumus terpisah dari UI |
| Uji tangan saja | Prototipe | Sulit diulang |
| Uji gambar (golden) | Desain stabil | Rapuh saat font berubah |

### 10. Kelebihan dan kekurangan

**Kelebihan:** kesalahan rumus ditemukan dalam hitungan detik. **Kekurangan:** unit test tidak tahu bahwa GPS meleset 8 m.

### 11. Risiko dan keterbatasan

Nilai pembanding dihitung dengan skrip sendiri dan proj4dart. Sejak Phase 04, PROJ dan GEOS dipakai sebagai pembanding mandiri. Akurasi lapangan tidak boleh diklaim sebelum T-50 dan T-51 dijalankan.

### 12. Kesimpulan pembelajaran

Pisahkan dua kalimat ini di laporan: **"rumusnya benar"** dibuktikan unit test, dan **"posisinya akurat"** dibuktikan uji lapangan. Satu tidak menggantikan yang lain.

## Bagian B. Rincian

## Status saat ini

**Fakta:** pada analisis pertama, 5 widget test lulus dan `flutter analyze` tanpa masalah pada kode lama. Keduanya tidak dijalankan ulang di tahap dokumentasi ini. Tidak ada uji GIS, database, atau integrasi. Sejak Phase 04, kasus rumus T-01 sampai T-22 dan T-24 dijalankan di `test/core/geospatial/`. Rinciannya di [Mesin hitung spasial](spatial-engine.md#bagian-e-pengujian). Sejak Phase 05, perubahan draf dan alur Gambar Manual diuji di `test/features/parcel/`. Rinciannya di [Gambar Manual](manual-polygon-digitization.md#bagian-d-pengujian). T-42 dijalankan di Phase 09, setelah titik foto bisa ditempelkan dan ditautkan. Rinciannya di [Tempel ke foto dan foto dokumentasi](photo-management-and-association.md#bagian-c-pengujian). Sejak Phase 06, penyimpanan bidang diuji dengan SQLite sungguhan. Rinciannya di [Penyimpanan bidang](parcel-persistence.md#bagian-c-pengujian).

Kolom "Expected" untuk T-01 sampai T-28 berasal dari hitungan skrip terpisah, bukan dari hasil uji aplikasi.

## Lapisan

| Lapisan | Alat | Menjawab |
|---|---|---|
| Unit | `flutter_test` | Apakah hitungannya benar? |
| Widget | `flutter_test` | Apakah layar menampilkan state yang tepat? |
| Integrasi | `flutter_test` dengan SQLite di memori atau berkas sementara | Apakah alurnya tersambung? |
| Perangkat | HP fisik | Apakah sensor dan izin bekerja? |
| Validasi GIS | QGIS atau PROJ | Apakah cocok dengan referensi luar? |

## Matriks

| Test ID | Requirement | Scenario | Input | Expected Result | Test Type | Status |
|---|---|---|---|---|---|---|
| T-01 | ALG-01 | Titik contoh | −7,7, 110,35 | E 293767,979, N 648518,736 ± 0,01 | Unit | Lulus, Phase 04 |
| T-02 | ALG-01 | Bolak-balik | 4 titik desain | Selisih ≤ 1e-9° | Unit | Lulus, Phase 04 |
| T-03 | ALG-01 | Pilih zona | 107,99, 108, 110,99, 111 | 48.2, 49.1, 49.1, 49.2 | Unit | Lulus, Phase 04 |
| T-04 | BR-22 | Bidang di bujur 111° | 120 × 80 m | 9.604,58 m² ± 0,1 (zona 49.1) | Unit | Lulus, Phase 04 |
| T-05 | ALG-01 | Di luar cakupan | lon 92,9, NaN | Ditolak | Unit | Lulus, Phase 04 |
| T-06 | ALG-02 | Jarak | A ke C | 144,222 m | Unit | Lulus, Phase 04 |
| T-07 | ALG-02 | Beda zona | 49.1 dan 49.2 | Ditolak | Unit | Lulus, Phase 04 |
| T-08 | ALG-03 | Persegi panjang | A-B-C-D | 400 m | Unit | Lulus, Phase 04 |
| T-09 | ALG-03 | Segitiga | A-B-C | 344,222 m | Unit | Lulus, Phase 04 |
| T-10 | ALG-04 | Persegi panjang, dua arah | A-B-C-D, D-C-B-A | 9.600 m², 0,96 ha | Unit | Lulus, Phase 04 |
| T-11 | ALG-04 | Segitiga | A-B-C | 4.800 m² | Unit | Lulus, Phase 04 |
| T-12 | ALG-04 | Koordinat besar | Digeser 293768, 648519 | 9.600 m² | Unit | Lulus, Phase 04 |
| T-13 | ALG-04 | Koordinat desain | 4 titik lat/lon | 9.597,78 m² ± 0,1 | Unit | Lulus, Phase 04 |
| T-14 | ALG-05, 06 | Silang | A-B-D-C | selfIntersection | Unit | Lulus, Phase 04 |
| T-15 | ALG-06 | Segaris | (0,0)(50,0)(120,0) | collinear | Unit | Lulus, Phase 04 |
| T-16 | ALG-06 | Titik ganda | Dua sudut berjarak 5 mm | duplicate | Unit | Lulus, Phase 04 |
| T-17 | ALG-06 | Lipatan balik | (0,0)(120,0)(60,0)(60,80) | overlap | Unit | Lulus, Phase 04 |
| T-18 | ALG-06 | Titik di tengah sisi | (0,0)(60,0)(120,0)(120,80)(0,80) | Sah, 9.600 m² | Unit | Lulus, Phase 04 |
| T-19 | ALG-07 | Dalam dan luar | (60,40), (130,40) | inside, outside | Unit | Lulus, Phase 04 |
| T-20 | BR-13 | Tepat di batas | (120,40), (0,0) | boundary, ikut tertaut | Unit | Lulus. Penautan sejak Phase 09, setelah dicentang pengguna |
| T-21 | ALG-07 | Bentuk C | (60,50), (10,50) | outside, inside | Unit | Lulus, Phase 04 |
| T-22 | ALG-08 | Pusat | A-B-C-D, A-B-C | (60,40), (80,26,67) | Unit | Lulus, Phase 04 |
| T-23 | ALG-08 | Bentuk C | Centroid (40,77, 50) | Titik pengganti di dalam bidang | Unit | Lulus, Phase 10 |
| T-24 | ALG-08 | Koordinat desain | 4 titik | −7,700362, 110,350544 | Unit | Lulus, Phase 04 |
| T-25 | ALG-09 | Jarak | 1,50 m dan 26,6°, 1,60 m dan 28,1° | 2,995 m, 2,997 m | Unit | Lulus, Phase 11 |
| T-26 | ALG-09 | Posisi | 3 m ke 90° | 110,350571 | Unit | Lulus dengan acuan PROJ, Phase 11 |
| T-27 | BR-04 | Mendatar | 0°, −5° (ke atas) | invalid | Unit | Lulus, Phase 11 |
| T-28 | BR-04 | Terlalu dangkal | Di bawah batas ADR-012 | invalid | Unit | Lulus, Phase 11 |
| T-30 | FR-01.1 | Pilih mode | Ketuk dua pilihan | Layar sesuai mode | Widget | Lulus, Phase 07 |
| T-31 | FR-02.1 | Panel metode | Buka 01.03 | Dua metode | Widget | Lulus, Phase 08 |
| T-32 | FR-01.4 | Label sumber | Titik GPS dan offset | Teks sumber berbeda | Widget | Lulus, Phase 11 |
| T-33 | FR-03.1 | Riwayat kosong | 0 foto, 0 bidang | 18.05, 18.06 | Widget | Lulus, Phase 06 dan 07 |
| T-34 | BR-14 | Sembunyikan pin | Ubah visibilitas | Pin hilang, hitungan tetap | Widget | Lulus, Phase 07 |
| T-35 | NFR-01 | Atribusi | Ganti basemap | Teks mengikuti basemap | Widget | Belum dijalankan |
| T-40 | FR-01.2, BR-01 | Lima jepretan | Kamera tiruan | 5 data dan 5 berkas setelah buka ulang | Integrasi | Lulus dengan kamera tiruan, Phase 07. HP fisik belum |
| T-41 | FR-02.2, 02.5 | Bidang dari foto | 4 pin, lalu urutan silang | Tersimpan, silang ditolak | Integrasi | Lulus dengan titik foto buatan, Phase 08. HP fisik belum |
| T-42 | FR-02.3, 02.4, 02.6 | Digitasi | 2 dari 3 foto di dalam, lalu geser | Tautan dan ukuran diperbarui | Integrasi | Lulus dengan titik foto buatan, Phase 09. HP fisik belum |
| T-43 | BR-12, 15, 16 | Hapus foto lalu bidang | Bidang 4 foto | Geometri tetap, foto lain tetap | Integrasi | Lulus, Phase 08 |
| T-44 | FR-02.5, 03.1 | Persistensi | Simpan, tutup, buka | Data identik | Integrasi | Lulus untuk bidang dan titik foto |
| T-45 | FR-03.2 | Ganti nama | Nama baru | Sama di detail, PDF, KMZ | Integrasi | Lulus di Detail dan Riwayat, bidang dan titik foto. PDF dan KMZ memakai nama yang sama sejak Phase 10 |
| T-46 | BR-17 | Konsistensi ekspor | Bidang contoh | Nama, urutan, luas, keliling sama | Integrasi | Lulus, Phase 10 |
| T-47 | FR-03.5 | KMZ | Buka di Google Earth atau QGIS | Lokasi benar, urutan lon, lat | Integrasi | Sebagian, Phase 10: isi dan urutan lulus dengan pembaca terpisah. Google Earth dan QGIS belum |
| T-48 | BR-21 | Tolak izin, lalu izinkan | Kamera dan lokasi | Pulih tanpa memulai ulang aplikasi | Perangkat | Lulus di emulator Android. HP fisik belum |
| T-49 | BR-01, 19 | Gagal tulis | Penyimpanan tiruan melempar galat | Hitungan tetap, tidak ada sukses palsu | Integrasi | Lulus untuk bidang dan titik foto |
| T-50 | NFR-03 | Sebaran GPS | 30 posisi di satu titik | Dicatat, bukan lulus/gagal | Perangkat | Belum dijalankan |
| T-51 | FR-01.3 | Akurasi offset | 3, 5, 10 m dengan meteran | Selisih dicatat | Perangkat | Belum dijalankan, Phase 12 |
| T-52 | FR-01.3 | Magnet di dekat HP | Benda besi | Peringatan muncul | Perangkat | Belum dijalankan, Phase 12 |
| T-53 | FR-03.4 | QR | Pindai dari kertas | Pusat benar, WKT terbaca Kimar | Perangkat | Sebagian, Phase 10: QR terbaca dari gambar PDF. Kertas belum, WKT tidak dibuat |
| T-54 | NFR-04 | Mode pesawat | - | Riwayat terbuka, tanpa crash | Perangkat | Lulus di emulator Android. HP fisik belum |
| T-55 | NFR-06 | Penyimpanan penuh | HP uji | Pesan galat, data lama aman | Perangkat | Ekspor lulus di emulator Android, Phase 10. HP fisik belum |

## Keterkaitan dengan U01–U12 spesifikasi

U01–U02: T-40, T-48. U03–U04: T-25–T-28, T-34, T-52. U05–U06: T-14–T-18, T-41. U07–U08: T-19–T-21, T-42. U09–U10: T-43, T-45. U11–U12: T-46, T-47, T-49, T-53–T-55.

## Matematika benar, posisi belum tentu

T-10 lulus berarti rumusnya benar. T-50 dan T-51 menunjukkan seberapa jauh posisi HP dari kenyataan. Laporkan keduanya terpisah.

## Referensi

[P-10] arti akurasi, [P-12] dan [P-14] kisaran galat yang wajar ditemukan di T-50 dan T-51. Tidak ada hasil uji baru pada tahap ini.
