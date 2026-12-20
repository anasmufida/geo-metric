# Model domain dan data

## Bagian A. Materi belajar

**Stage 08 Domain Data Modeling.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**Model domain** adalah gambaran benda dan aturan di dunia pengguna, ditulis sebagai tipe data. Ia belum bicara tabel atau layar.

### 2. Tujuan

Membuat kode memakai kata yang sama dengan surveyor, dan membuat keadaan yang mustahil sulit ditulis.

### 3. Permasalahan yang diselesaikan

Kode lama memakai satu model `Survey` untuk titik, garis, bidang, dan foto. Akibatnya banyak kolom kosong, dan tidak jelas apa yang harus terjadi pada bidang bila fotonya dihapus.

### 4. Cara kerja

1. Kumpulkan kata benda dari cerita: foto, posisi, bidang, sudut.
2. Tanyakan: dua objek dengan isi sama, apakah benda yang sama? Bila tidak, ia **entity**. Bila ya, ia **value object**.
3. Kelompokkan yang harus disimpan bersama menjadi **aggregate**.
4. Tentukan siapa memiliki siapa, lalu apa yang terjadi saat pemiliknya dihapus.

### 5. Hubungan dengan GeoMetric

Dua aggregate: `PhotoPoint` (bukti) dan `Parcel` (bidang beserta sudutnya). Keduanya dihubungkan dengan referensi ID, bukan dengan kepemilikan.

### 6. Contoh kasus sederhana

Dua lembar uang sepuluh ribu dapat ditukar tanpa masalah: **value object**. Dua KTP dengan nama sama tetap milik orang berbeda: **entity**. Koordinat seperti uang, titik foto seperti KTP.

### 7. Contoh teknis

```dart
final class GeoCoordinate {              // value object
  const GeoCoordinate({required this.lat, required this.lon});
  final double lat, lon;
}

sealed class VertexOrigin {}             // tiga asal, tidak ada yang keempat
final class FromGps extends VertexOrigin {
  FromGps(this.photoId, this.accuracyM);
  final String? photoId;
  final double accuracyM;
}
final class FromOffset extends VertexOrigin {
  FromOffset(this.photoId);
  final String? photoId;
}
final class Manual extends VertexOrigin {}   // tidak punya akurasi
```

Pada `Manual`, akurasi GPS bukan "kosong", melainkan **tidak dapat ditulis**. Itulah BR-10 dalam bentuk tipe.

### 8. Diagram

```mermaid
flowchart TD
  subgraph A1["Aggregate PhotoPoint"]
    P["PhotoPoint"] --> D["DevicePosition"]
    P --> O["OffsetMeasurement (opsional)"]
  end
  subgraph A2["Aggregate Parcel"]
    K["Parcel"] --> V["Vertex 1..n"]
  end
  V -.->|"ID, boleh kosong"| P
```

Class diagram lengkap: [domain-model.md](diagrams/domain-model.md).

### 9. Alternatif pendekatan

| Pendekatan | Kapan cocok |
|---|---|
| Model domain ringan (dipilih) | Aturan sedang, satu pengembang |
| Model = tabel database | CRUD sederhana tanpa aturan |
| DDD lengkap dengan event dan bounded context | Organisasi dengan banyak tim |

### 10. Kelebihan dan kekurangan

**Kelebihan:** aturan dekat dengan datanya dan mudah diuji. **Kekurangan:** perlu mengubah model menjadi baris tabel dan sebaliknya.

### 11. Risiko dan keterbatasan

Model terlalu rumit membuat proyek kecil lambat. Karena itu dua kandidat (`CoordinateReferenceSystem`, `LocationAccuracy`) digabung ke model lain. Pengeditan geometri bidang tersimpan masih menjadi keputusan terbuka.

### 12. Kesimpulan pembelajaran

Pertanyaan terpenting bukan "kolom apa yang dibutuhkan", melainkan "siapa boleh hidup tanpa siapa". Foto hidup tanpa bidang, bidang hidup tanpa foto, sudut tidak hidup tanpa bidang.

## Bagian B. Rincian

## PhotoPoint bukan Vertex

Analogi: PhotoPoint adalah kartu saksi, Vertex adalah garis pada akta. Kartu saksi boleh hilang, garis pada akta tidak berubah.

| | PhotoPoint | Vertex |
|---|---|---|
| Arti | Bukti lapangan | Sudut bidang |
| Tanpa yang lain | Bisa berdiri sendiri | Hanya ada di dalam bidang |
| Koordinat | Hasil sensor, tetap | Salinan saat bidang disimpan |
| Jumlah | Satu foto dapat menjadi sumber banyak vertex | Satu vertex punya nol atau satu sumber |
| Bila foto dihapus | Hilang | Tetap, `sourcePhotoId` menjadi kosong |

## Kandidat model

VO = value object, dibandingkan dari isinya dan tidak berubah.

| Model | Jenis | Atribut utama | Aturan | Keputusan usulan |
|---|---|---|---|---|
| GeographicCoordinate | VO | `lat`, `lon`: double | −90..90, −180..180, berhingga | Pakai |
| ProjectedCoordinate | VO | `e`, `n`: double, `zone` | Zona wajib | Pakai |
| CoordinateReferenceSystem | - | - | - | **Gabung** ke ProjectionZone. Aplikasi hanya mengenal WGS84 dan TM-3 |
| ProjectionZone | VO | `epsg`: int, `label`, `centralMeridian` | 23830..23845 | Pakai, nama `Tm3Zone` |
| LocationAccuracy | - | - | - | **Gabung** ke DevicePosition sebagai `accuracyM` |
| DevicePosition | VO | `coordinate`, `accuracyM?`, `fixTime`, `isMocked` | Akurasi ≥ 0 | Pakai |
| SensorOrientation | VO | `azimuthMagnetic`, `declination`, `depression`, `roll` | 0 ≤ azimut < 360 | Pakai |
| OffsetMeasurement | VO | `cameraHeightM`, `orientation`, `distanceM`, `target` | h > 0, depresi dalam batas | Pakai |
| PhotoPoint | Entity, aggregate root | `id`, `name`, `capturedAt`, `device`, `offset?`, `files` | Offset ada bila mode estimasi | Pakai |
| Vertex | Bagian Parcel | `order`, `coordinate`, `source`, `sourcePhotoId?`, `accuracyM?` | Manual tidak punya akurasi | Pakai |
| Parcel | Entity, aggregate root | `id`, `name`, `method`, `vertices`, `zone`, `createdAt`, `updatedAt` | ≥ 3 sudut, poligon sah | Pakai |
| MeasurementResult | VO turunan | `areaM2`, `perimeterM`, `sideLengths`, `center` | Hanya dari poligon sah | Pakai |
| SpatialRelationship | Enum | `inside`, `outside`, `boundary` | - | Pakai |
| PhotoDocumentation | Relasi | `parcelId`, `photoId` | Unik per pasang | Pakai sebagai tabel penghubung |
| SurveyReport | Read model | Parcel + ukuran + foto | Tidak disimpan | Pakai |
| ExportResult | Sealed class | `success(files)`, `cancelled`, `failed(reason)` | - | Pakai |
| MapPreference | VO | `basemap`, `showPhotoPins`, `hideGuide` | - | Pakai, simpan di preferences |

Tambahan: `ParcelDraft` (sketsa di memori, boleh tidak sah) dan `CaptureSession` (hitungan jepretan). Keduanya tidak masuk database.

## Siklus hidup dan kepemilikan

| Model | Dibuat | Berubah | Berakhir |
|---|---|---|---|
| PhotoPoint | Jepretan berhasil | Hanya nama | Dihapus pengguna |
| Vertex | Bidang disimpan | Diganti seluruhnya bersama bidang | Ikut bidang |
| Parcel | Panel nama, Simpan | Nama. Geometri bila edit bidang tersimpan disetujui | Dihapus pengguna |
| MeasurementResult | Setiap geometri berubah | Tidak, dibuat baru | Bersama sketsa atau bidang |

New Flow tidak memperlihatkan pengeditan geometri bidang yang sudah disimpan. **Keputusan terbuka**, lihat ringkasan.

## Konsep DDD yang dipakai

| Konsep | Dipakai? | Untuk apa |
|---|---|---|
| Entity, value object | Ya | Tabel di atas |
| Aggregate | Ya, dua: PhotoPoint dan Parcel | Bidang disimpan utuh dalam satu transaksi |
| Domain service | Ya, sebagai fungsi murni | Geometri dan validasi |
| Repository | Ya, dua | Menyembunyikan SQL dan berkas |
| Use case | Hanya bila ada beberapa langkah | SavePhotoPoint, SaveParcel, DeletePhotoPoint, ExportParcel |
| DTO dan mapper | Minimal | `toRow` dan `fromRow` di lapisan data |
| Domain event, factory, bounded context | Tidak | Tidak ada masalah yang diselesaikannya di proyek ini |

Diagram: [domain-model.md](diagrams/domain-model.md).

## Referensi

Istilah entity, value object, dan aggregate berasal dari Domain-Driven Design karya Eric Evans. Bukunya belum dibuka pada tahap ini, sehingga rujukannya **Pending Validation**. Definisi repository memakai [P-51].
