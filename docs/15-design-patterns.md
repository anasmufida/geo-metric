# Design pattern

Sembilan pola yang membantu menjelaskan rancangan GeoMetric. Semuanya usulan untuk dipelajari, tidak ada yang diterapkan. Contoh Dart hanya ilustrasi.

## Bagian A. Materi belajar

Panduan membaca dan soal latihan ada di [learning-guide.md](learning-guide.md).

### 1. Definisi

**Design pattern** adalah solusi yang sudah punya nama untuk masalah rancangan yang sering muncul. Ia bukan kode siap salin.

### 2. Tujuan

Memberi nama pada keputusan, sehingga "kelas yang menyembunyikan SQL" cukup disebut *repository*.

### 3. Permasalahan yang diselesaikan

Tanpa nama, setiap rancangan harus dijelaskan dari nol. Sebaliknya, pola yang dipakai tanpa masalah membuat kode berbelit.

### 4. Cara kerja

Mulai dari masalah, bukan dari pola:

1. Tulis kesulitan yang nyata.
2. Cari pola yang menjawab kesulitan itu.
3. Periksa biayanya: berkas dan istilah tambahan.
4. Bila kode biasa sudah cukup, berhenti.

### 5. Hubungan dengan GeoMetric

| Masalah GeoMetric | Pola |
|---|---|
| SQL tersebar | Repository |
| Plugin GPS, proj4dart, dan kamera sulit ditiru saat uji | Adapter |
| Sketsa perlu Urungkan | Memento atau Command |
| Status layar bercampur | State dengan sealed class |
| Dua cara membuat bidang | Strategy |
| Tiga layar membaca data yang sama | Observer |
| Kebutuhan kelas dibuat di dalam kelas | Dependency injection |
| Simpan bidang terdiri dari beberapa langkah | Use case |
| Angka koordinat mudah tertukar | Value object |

### 6. Contoh kasus sederhana

Colokan listrik luar negeri tidak cocok dengan stopkontak Anda. Anda tidak mengganti kabel rumah, cukup memakai adaptor. Itulah Adapter: perangkat berubah, rumah tidak.

### 7. Contoh teknis

Memento untuk Urungkan pada Gambar Manual:

```dart
class DraftHistory {
  final _past = <List<GeoCoordinate>>[];

  void remember(List<GeoCoordinate> v) => _past.add(List.unmodifiable(v));

  List<GeoCoordinate>? undo() => _past.isEmpty ? null : _past.removeLast();
}
```

Sebelum setiap perubahan, keadaan lama disimpan. Urungkan mengambil yang terakhir. Karena koordinat tidak dapat diubah, salinan lama dijamin utuh.

### 8. Diagram

```mermaid
flowchart LR
  UI["Layar"] -->|Observer| ST["State sealed"]
  UI --> UC["Use case"]
  UC -->|DI| R["Repository (kontrak)"]
  UC --> G["Fungsi geospatial"]
  R --> A1["Adapter SQLite"]
  UC -->|DI| L["LocationSource (kontrak)"]
  L --> A2["Adapter geolocator"]
```

### 9. Alternatif pendekatan

Alternatif umum untuk setiap pola adalah **fungsi atau kelas biasa**. Rumus luas, misalnya, tidak butuh pola apa pun karena ia sudah berupa fungsi murni.

### 10. Kelebihan dan kekurangan

**Kelebihan:** mudah dibicarakan dan diuji. **Kekurangan:** satu lapis tambahan pada setiap pola, dan pembaca harus mengenal istilahnya.

### 11. Risiko dan keterbatasan

Pola yang ditambahkan "supaya profesional" sulit dibela saat sidang. Penguji cenderung bertanya masalah apa yang diselesaikannya.

### 12. Kesimpulan pembelajaran

Hafalkan masalahnya, bukan diagramnya. Bila masalahnya hilang, polanya boleh ikut hilang.

## Bagian B. Rincian

## 1. Repository

- **Masalah:** layar tidak boleh tahu tabel dan nama kolom.
- **Cara kerja:** kontrak berbicara dalam objek domain, implementasinya berbicara dalam SQL. Definisi aslinya: perantara antara domain dan pemetaan data dengan antarmuka mirip koleksi [P-51].
- **Di GeoMetric:** `PhotoPointRepository`, `ParcelRepository`.
- **Kelebihan:** dapat ditiru saat uji. **Kekurangan:** perlu mengubah baris menjadi objek.
- **Jangan dipakai** untuk preferensi sederhana.

## 2. Adapter

- **Masalah:** plugin punya tipe sendiri, misalnya `Position` dan urutan (lon, lat) pada proj4dart.
- **Cara kerja:** satu kelas menerjemahkan tipe plugin menjadi tipe domain.
- **Di GeoMetric:** sumber posisi, sumber orientasi, transformasi koordinat.

```dart
class Proj4Transformer implements CoordinateTransformer {
  @override
  ProjectedCoordinate project(GeoCoordinate c, Tm3Zone zone) {
    // satu-satunya tempat yang tahu urutan lon, lat milik library
    throw UnimplementedError('contoh belajar');
  }
}
```

- **Kelebihan:** kesalahan urutan hanya mungkin di satu tempat. **Kekurangan:** satu kelas tambahan per plugin.

## 3. State dengan sealed class

- **Masalah:** `isLoading`, `isSaving`, dan `isError` dapat bernilai true bersamaan.
- **Cara kerja:** satu tipe dengan pilihan tertutup. Hanya satu yang berlaku.

```mermaid
stateDiagram-v2
  [*] --> MencariPosisi
  MencariPosisi --> Siap: posisi baru
  Siap --> Menyimpan: rana ditekan
  Menyimpan --> Siap: berkas dan data tersimpan
  Menyimpan --> Gagal: galat tulis
  Gagal --> Siap: coba lagi
  Siap --> MencariPosisi: posisi usang
```

- **Kelebihan:** rana tidak dapat ditekan saat `Menyimpan`. **Kekurangan:** kelas lebih banyak.

Ini memakai gagasan mesin keadaan. Pola State versi buku memindahkan perilaku ke dalam tiap objek keadaan, dan itu tidak dibutuhkan di sini.

## 4. Strategy

- **Masalah:** bidang dapat dibuat dari titik foto atau dari gambar.
- **Cara kerja:** cara mengumpulkan sudut berbeda, cara menyimpannya sama.
- **Di GeoMetric:** keduanya menghasilkan daftar sudut, lalu memakai validasi, pengukuran, dan penyimpanan yang sama.
- **Catatan:** dua pilihan tetap cukup ditangani dengan enum `ParcelMethod`. Kelas Strategy baru layak bila perilakunya banyak berbeda.

## 5. Memento dan Command

| | Memento | Command |
|---|---|---|
| Yang disimpan | Salinan keadaan | Tindakan dan kebalikannya |
| Cocok bila | Data kecil | Data besar atau perlu catatan tindakan |
| Untuk sketsa | **Usulan**, belasan titik ringan disalin | Berlebihan |

New Flow hanya punya Urungkan. Ulangi tidak diperlukan.

## 6. Observer

- **Masalah:** hitungan foto di Beranda, Peta, dan Riwayat dapat berbeda.
- **Cara kerja:** ketiganya mendengarkan satu sumber. Riverpod menyediakan mekanismenya.
- **Risiko:** pendengar yang lupa dilepas membuat GPS tetap menyala.

## 7. Dependency injection

- **Masalah:** kelas yang membuat sendiri database-nya tidak dapat diuji.
- **Cara kerja:** kebutuhan diberikan lewat konstruktor. Provider hanya merangkainya.
- **Alternatif:** service locator. Lebih singkat, tetapi kebutuhan kelas tidak terlihat dari luar.

## 8. Use case

- **Masalah:** simpan bidang = validasi, ukur, cari foto di dalam, lalu simpan. Langkah itu tidak boleh diulang di dua layar.
- **Di GeoMetric:** `SavePhotoPoint`, `SaveParcel`, `DeletePhotoPoint`, `ExportParcel`.
- **Jangan dipakai** untuk operasi satu langkah seperti ganti nama.

## 9. Value object

- **Masalah:** `f(double, double)` menerima lat dan lon tertukar tanpa protes.
- **Cara kerja:** tipe kecil yang tidak berubah dan memeriksa rentangnya sendiri.
- **Kelebihan:** kesalahan ditolak kompilator. **Kekurangan:** sedikit lebih panjang ditulis.

## Pola yang sengaja tidak diusulkan

| Pola | Alasan |
|---|---|
| Singleton buatan sendiri | Provider sudah mengatur umur objek |
| Abstract factory | Hanya ada satu platform |
| Event sourcing, CQRS | Tidak ada kebutuhan riwayat perubahan |
| Decorator berlapis | Belum ada perilaku tambahan yang ditumpuk |

## Referensi

[P-51] Repository dan [P-50] arsitektur Flutter. Adapter, Strategy, Memento, Command, Observer, dan State dibahas dalam buku *Design Patterns* karya Gamma, Helm, Johnson, dan Vlissides. Buku itu belum dibuka pada tahap ini, sehingga rujukannya **Pending Validation**.
