# Arsitektur sistem

## Bagian A. Materi belajar

**Stage 10 System Architecture.** Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**Arsitektur** adalah pembagian tanggung jawab dan aturan siapa boleh bergantung pada siapa. Ia bukan daftar folder.

### 2. Tujuan

Membuat perubahan di satu bagian tidak merusak bagian lain, dan membuat rumus dapat diuji tanpa ponsel.

### 3. Permasalahan yang diselesaikan

Bila layar menghitung luas, menulis SQL, dan membaca GPS sekaligus, maka mengganti warna tombol dapat merusak perhitungan. Berkas `editor.dart` lama sepanjang 663 baris adalah contoh gejalanya.

### 4. Cara kerja

Pisahkan berdasarkan alasan berubah:

- Tampilan berubah karena desain → **presentation**.
- Langkah kerja berubah karena alur → **application**.
- Aturan berubah karena GIS dan bisnis → **domain**.
- Cara menyimpan berubah karena teknologi → **data**.

Panah ketergantungan selalu menuju domain, yang paling jarang berubah karena teknologi.

### 5. Hubungan dengan GeoMetric

Menyimpan bidang melewati keempatnya: panel nama (16.06) → `SaveParcel` → validasi → repository SQLite.

### 6. Contoh kasus sederhana

Restoran: pelayan menerima pesanan, kepala dapur mengatur urutan, resep menentukan rasa, gudang menyimpan bahan. Mengganti pemasok gudang tidak mengubah resep. Mengganti seragam pelayan juga tidak.

### 7. Contoh teknis

```dart
// domain: kontrak, tidak tahu SQLite
abstract interface class ParcelRepository {
  Future<void> save(Parcel parcel);
}

// application: langkah kerja, tidak tahu widget
class SaveParcel {
  SaveParcel(this.repo);
  final ParcelRepository repo;

  Future<SaveResult> call(ParcelDraft draft, String name) async {
    final check = validate(draft.vertices);
    if (check is! ValidPolygon) return Rejected(check);
    await repo.save(draft.toParcel(name.trim()));
    return Saved();
  }
}
```

Saat diuji, `repo` diganti objek tiruan. Tidak perlu ponsel, database, atau layar.

### 8. Diagram

Diagram lapisan ada di Bagian B. Context, container, component, dan sequence ada di [architecture.md](diagrams/architecture.md).

### 9. Alternatif pendekatan

Tabel pilihan ada di Bagian B. Panduan resmi Flutter memakai lapisan UI dan data, dengan lapisan domain **opsional** untuk logika yang rumit [P-50]. GeoMetric memenuhi syarat itu karena geometri dan validasinya dipakai bersama oleh beberapa fitur.

### 10. Kelebihan dan kekurangan

**Kelebihan:** algoritma teruji cepat, fitur mudah ditemukan. **Kekurangan:** lebih banyak berkas, dan aturan arah impor harus dijaga sendiri.

### 11. Risiko dan keterbatasan

Lapisan yang hanya meneruskan panggilan adalah beban. Panduan Flutter juga mengingatkan bahwa use case dapat menjadi beban berlebih di kebanyakan aplikasi [P-50]. Karena itu use case hanya dibuat untuk operasi beberapa langkah.

### 12. Kesimpulan pembelajaran

Uji arsitektur Anda dengan satu pertanyaan: *dapatkah luas dihitung tanpa menyalakan ponsel?* Bila ya, pemisahannya bekerja.

## Bagian B. Rincian

## Pilihan

| Pendekatan | Cocok? | Alasan |
|---|---|---|
| Layered murni | Sebagian | Mudah, tetapi satu folder `screens/` cepat menumpuk |
| Clean Architecture penuh | Berlebihan | Tiap aksi melewati 5–6 berkas, sulit dijelaskan untuk proyek individu |
| Feature-first | Ya | Folder mengikuti FR |
| Modular (banyak package) | Tidak | Biaya konfigurasi tanpa tim terpisah |
| DDD pragmatis | Sebagian | Ambil entity, value object, dan aggregate saja |

**Rekomendasi:** feature-first dengan tiga lapisan, ditambah satu modul `geospatial` berisi Dart murni. Lihat [ADR-002](decisions/ADR-002-arsitektur.md).

## Tanggung jawab lapisan

| Lapisan | Isi | Tidak boleh |
|---|---|---|
| Presentation | Halaman, widget, controller Riverpod, state | Menghitung luas, menulis SQL |
| Application | Use case multi langkah, sesi kamera, sketsa, ekspor | Mengenal widget |
| Domain | Entity, value object, geometri, validasi, kontrak repository | Mengimpor Flutter atau plugin |
| Data dan infrastruktur | SQLite, berkas, GPS, sensor, kamera, proj4dart, PDF, KMZ | Menentukan aturan bisnis |

Aturan ketergantungan: semua panah mengarah ke domain. Domain tidak mengenal siapa pun.

```mermaid
flowchart TD
  UI["Presentation"] --> APP["Application"]
  APP --> DOM["Domain dan geospatial<br/>Dart murni"]
  UI --> DOM
  INF["Data dan infrastruktur"] --> DOM
  APP -.->|"lewat kontrak"| INF
```

## Dependency inversion, contoh nyata

`SaveParcel` butuh menyimpan bidang. Ia bergantung pada `ParcelRepository` (kontrak di domain), bukan sqflite. Riverpod memasang `SqliteParcelRepository` saat aplikasi berjalan dan versi tiruan saat diuji.

Kontrak dibuat hanya untuk hal yang benar-benar diganti saat uji: repository, sumber posisi, sumber orientasi, penyimpanan foto, dan transformasi koordinat. Selain itu, pakai kelas langsung.

## Menguji perhitungan tanpa Flutter

`geospatial` menerima angka dan mengembalikan angka:

```dart
final m = measure(vertices);   // List<ProjectedCoordinate> -> MeasurementResult
```

Tidak ada `BuildContext`, `Position`, atau `Database`. Uji cukup dengan `dart test`, selesai dalam hitungan detik.

## State management

- Satu controller per alur: `CaptureController`, `ParcelDraftController`, `ExportController`.
- State berupa `sealed class`.
- Riwayat, Peta, dan Beranda membaca provider yang sama, sehingga hitungannya tidak dapat berbeda.

## Error handling

Infrastruktur melempar galat teknis. Application mengubahnya menjadi `Failure` yang dikenal: `PermissionDenied`, `LocationUnavailable`, `SensorUnavailable`, `StorageFull`, `WriteFailed`, `InvalidPolygon`, `InvalidOffset`. UI memetakan setiap jenis ke satu pesan. Karena `sealed`, kompilator mengingatkan bila ada jenis yang belum ditangani.

## Keamanan, privasi, dan keandalan

| Topik | Risiko | Tindakan |
|---|---|---|
| Lokasi | PDF, KMZ, dan foto mengungkap lokasi lahan | Peringatan sebelum berbagi (sudah ada di 24.02) |
| EXIF | GPS dan model HP dapat ikut di foto | Tentukan isi EXIF secara sadar, uji berkas hasil |
| Izin | Meminta terlalu banyak | Kamera dan lokasi saat dipakai saja, tanpa lokasi latar belakang |
| Nama berkas | Nama bidang `../../x` atau `a/b` | Ganti semua selain huruf, angka, spasi, `-`, `_`; batasi panjang; ID sebagai cadangan |
| XML di KMZ | Nama berisi `<` atau `&` | Buat XML dengan pembangun, bukan sambungan string |
| Hapus berkas | Menghapus di luar folder aplikasi | Hanya hapus nama berkas yang tercatat di folder foto |
| Backup Android | Data ikut backup cloud | Tentukan `allowBackup` secara sadar |
| Rilis | Kode saat ini menandatangani rilis dengan kunci debug dan memakai `com.example.geo_metric` | Ganti sebelum dibagikan |
| Dependensi | Paket usang | Kunci `pubspec.lock`, periksa sebelum menaikkan versi |

| Kejadian | Perilaku |
|---|---|
| Internet putus | Peta tanpa tile, pin dan bidang tetap tampil |
| Kamera gagal | Pesan dan tombol ulang, sesi tidak hilang |
| Ditutup saat menyimpan | Berkas yatim dibersihkan saat dibuka lagi |
| Masuk background | Kamera, GPS, dan sensor dihentikan, dipasang lagi saat kembali |
| Ekspor dibatalkan | Berkas sementara dihapus |

Diagram konteks, container, komponen, dan sequence: [architecture.md](diagrams/architecture.md).

## Referensi

[P-50] arsitektur Flutter, [P-51] repository. Pola yang dipakai dijelaskan di [15-design-patterns.md](15-design-patterns.md), keamanan di [16-security-and-reliability.md](16-security-and-reliability.md).
