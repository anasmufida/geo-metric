# Aturan arsitektur komponen

Dokumen ini mengatur cara membuat dan mengubah komponen UI GeoMetric. Cara memakai setiap widget ada di [Komponen global](components.md), dan aturan ikon baru ada di [Ikon](icons.md).

Aturan ini hanya untuk UI. Pembagian `data`, `domain`, dan `presentation` tetap mengikuti [ADR-002](../decisions/ADR-002-arsitektur.md), dan state fitur mengikuti [ADR-003](../decisions/ADR-003-state-management.md).

## 1. Gambaran umum

1. Token menentukan nilai desain.
2. Komponen global memakai token dan hanya menerima data serta callback.
3. Fitur mengisi komponen global dengan data bisnis.

Arah import selalu `features` → `shared` → `core`.

## 2. Klasifikasi

Klasifikasi menjelaskan **tanggung jawab**. Level ditentukan dari komponen lain yang diimpor sebuah widget.

| Level | Isi | Anggota |
|---|---|---|
| 1. Design foundation | Nilai desain dan daftar ikon | `AppColors`, `AppTypography`, `AppTheme`, `AppIcons`, isi `app_dimens.dart` dan `app_effects.dart` |
| 2. UI primitive | Satu kemampuan dasar, tidak memakai widget lain di `shared` | `AppIcon`, `PressScale` |
| 3. Reusable component | Dibangun dari level 1 dan 2 saja | `AppButton`, `AppIconButton`, `AppChip`, `AppCard`, `AppTextField`, `AppCheckRow`, `AppTabBar`, `FloatingNavBar`, `MapLabel`, `MapScaleLabel` |
| 4. Composite component | Memakai komponen level 3 atau 4 | `AppTopBar`, `AppListTile`, `StatusBanner`, `StateMessage`, `AppBottomSheet`, `ConfirmSheet`, `EmptyState`, `ErrorState`, `LoadingState`, `OptionSheet`, `MapFooter` |
| 5. Feature component | Memahami konteks satu fitur | `HomeHeader`, `HomeMapPreview`, `HomeActionCards`, `MapPanel`, `PositionPanel`. Contoh nanti: `PhotoPointTile` |

- `app_dimens.dart` berisi `AppSpacing`, `AppRadius`, dan `AppSizes`. `app_effects.dart` berisi `AppShadows`, `AppGradients`, dan `AppMotion`.
- `StateMessage` berada di level 4 karena memakai `AppCard` dan `AppButton`. `StateMessage` dan `PressScale` bersifat **internal**: hanya dipakai widget di `shared`.
- Level tidak diuji dan tidak menentukan folder. Yang wajib dipatuhi adalah aturan di bagian 4.

## 3. Susunan folder

| Folder | Isi |
|---|---|
| `lib/core/theme/` | Token dan tema |
| `lib/core/constants/` | `app_icons.dart` |
| `lib/shared/widgets/` | Komponen global, dikelompokkan menurut fungsi. Daftarnya di [Komponen global](components.md#susunan-folder) |
| `lib/features/<fitur>/presentation/widgets/` | Komponen milik satu fitur |
| `lib/features/<fitur>/presentation/pages/` | Halaman |

## 4. Aturan dependensi

```mermaid
flowchart TD
  F["features/*/presentation"] --> C["Level 4: composite"]
  F --> R["Level 3: reusable"]
  F --> I["Level 2: AppIcon"]
  C --> R
  C --> I
  R --> I
  R --> P["Level 2: PressScale, internal"]
  F --> T["Level 1: foundation"]
  C --> T
  R --> T
  P --> T
```

`StateMessage` termasuk level 4, tetapi tidak boleh dipakai langsung oleh `features`.

| Dari ↓ ke → | `core/theme`, `core/constants` | `shared` | `features` | Database, GPS, kamera, sensor, Riverpod |
|---|:---:|:---:|:---:|:---:|
| `core/theme`, `core/constants` | Ya | Tidak | Tidak | Tidak |
| `core/map` | Ya | Tidak | Tidak | Hanya `flutter_map` dan `latlong2` |
| `core/geospatial` | Tidak | Tidak | Tidak | Tidak. Hanya `dart:math` |
| `core/database` | Tidak | Tidak | Tidak | Hanya `drift`, `sqlite3`, dan `path_provider` |
| `core/platform`, `core/providers` | Ya | Tidak | Tidak | Ya. `geolocator` hanya di adaptornya |
| `shared/widgets` | Ya | Ya, tanpa melingkar | Tidak | Tidak |
| `features/*/presentation` | Ya | Ya, kecuali yang internal | Lihat [hubungan antar fitur](../README.md#hubungan-antar-fitur) | Hanya lewat provider |
| `features/*/data` | Tidak | Tidak | Domain fiturnya | Hanya lewat `core/database` |

- `flutter_svg` hanya diimpor oleh `AppIcon`.
- Impor file yang dipakai saja. Jangan membuat satu file yang meneruskan semua widget.

## 5. Menentukan letak widget

| Pertanyaan | Jika ya |
|---|---|
| Hanya nilai warna, ukuran, gaya, atau gerakan? | `core/theme/` |
| Lokasi aset yang dipakai seluruh aplikasi? | `core/constants/` |
| Menyebut titik foto, bidang, survei, atau GPS di parameternya? | Folder fitur |
| Dipakai satu fitur saja? | Folder fitur |
| Dipakai dua fitur atau lebih, dan isinya tetap umum? | `shared/widgets/` |
| Menyusun satu layar penuh? | `pages/` milik fitur |

Dipakai dua kali belum cukup menjadi alasan pindah ke `shared`. Dua widget yang mirip sekarang bisa berubah karena alasan yang berbeda.

`AppCard` global karena tidak tahu isi datanya. `PhotoPointTile` milik fitur karena menerima titik foto, lalu mengisi `AppListTile`.

## 6. Composition

Widget dibangun dengan **memakai** widget lain, bukan mewarisinya.

| Widget | Dibangun dari |
|---|---|
| `AppButton`, `AppIconButton`, `AppChip` | `PressScale`, `AppIcon` |
| `AppCard` | `PressScale`, hanya jika `onTap` diisi |
| `AppListTile`, `StatusBanner` | `AppCard`, `AppIcon` |
| `AppTopBar` | `AppIconButton` |
| `StateMessage` | `AppCard`, `AppButton` |
| `EmptyState`, `ErrorState`, `LoadingState` | `StateMessage` |
| `ConfirmSheet` | `AppBottomSheet`, `AppButton` |

- Jangan membuat base class widget untuk menghemat beberapa baris.
- Widget bawaan Flutter hanya dibungkus jika ada manfaat nyata: tampilan, perilaku, atau aksesibilitas.
- Pewarisan hanya dipakai jika Flutter memang menyediakannya untuk itu, seperti pada route sheet di bagian 14.

## 7. Public API

- Semua parameter bernama. Yang wajib memakai `required`, sisanya punya nilai bawaan yang masuk akal.
- Field `final` dan constructor `const`.
- Callback kosong berarti tidak bisa ditekan. Nama callback mengikuti kejadiannya: `onTap`, `onPressed`, `onChanged`, `onBack`.
- Lebih dari dua tampilan yang saling meniadakan memakai enum, contohnya `AppButtonVariant`.
- Tombol tanpa tulisan mewajibkan `semanticLabel`.
- Teks datang dari pemanggil. Teks bawaan hanya untuk hal yang selalu sama, misalnya "Batal" dan "Kembali".
- Kombinasi yang pasti salah ditolak dengan `assert`, contohnya `icon` dan `leading` di `AppListTile`.
- Tambah parameter hanya jika ada layar yang membutuhkannya.

### Kontrak AppChip

| `onTap` | `isSelected` | `isDanger` | Hasil |
|---|---|---|---|
| Diisi | `false` | `false` | Chip biasa |
| Diisi | `true` | `false` | Chip aktif |
| Diisi | `false` | `true` | Chip hapus |
| Kosong | `false` | `false` | Keterangan abu |
| Kosong | `true` | Apa pun | **Tidak didukung.** `isSelected` diabaikan |
| Kosong | Apa pun | `true` | **Tidak didukung.** `isDanger` diabaikan |
| Diisi | `true` | `true` | **Tidak didukung.** Tampil sebagai chip aktif, bukan hapus |

Belum ada `assert` untuk kombinasi ini, jadi periksa saat review. `onTap` kosong berarti keterangan, bukan tombol nonaktif.

## 8. Kepemilikan state

| Jenis | Contoh | Pemilik |
|---|---|---|
| Ephemeral UI state | Sedang ditekan, posisi animasi | Widget itu sendiri |
| State tampilan halaman | Tab aktif, centang | Halaman |
| Application state | Tema, rute aktif | `app` dan `core` |
| Business state | Daftar bidang, akurasi GPS | Provider milik fitur |
| Derived state | "Akurasi rendah" dari angka akurasi | Dihitung, tidak disimpan |

- Komponen global adalah **controlled component**: nilai datang dari pemanggil, perubahan dikirim lewat callback. Contohnya `AppTabBar` dengan `selectedIndex` dan `onChanged`.
- **Uncontrolled component** menyimpan nilainya sendiri. Di `shared` ini hanya boleh untuk ephemeral UI state, seperti `PressScale`.
- Komponen global tidak memakai Riverpod dan tidak menyimpan business state.

### Mengganti `onTap` pada AppCard

`AppCard` memakai susunan widget berbeda saat `onTap` kosong dan saat diisi. Jika nilainya berganti di antara keduanya, Flutter membuat ulang isi kartu dan **state di dalamnya hilang**.

| Keadaan | Aman? |
|---|---|
| `onTap` selalu diisi, fungsinya berganti | Ya |
| `onTap` selalu kosong | Ya |
| Berganti kosong dan diisi, isi hanya teks atau ikon | Ya, efek tekannya saja yang mulai dari awal |
| Berganti kosong dan diisi, isi punya animasi, controller, atau posisi gulir | Tidak |

Untuk keadaan terakhir, simpan state itu di atas `AppCard`. `AppListTile` dan `StatusBanner` ikut berlaku karena memakai `AppCard`.

## 9. Lifecycle

| Resource | Pembuat dan pembuang |
|---|---|
| `AnimationController`, `WidgetStatesController` di `PressScale` | `PressScale` |
| `TextEditingController`, `FocusNode` untuk `AppTextField` | Halaman pemakai |
| Animasi di `AppTabBar` dan `FloatingNavBar` | Widget animasi Flutter |
| Route sheet | Navigator |

- Yang membuat, dia yang membuang. Jangan memanggil `dispose` pada resource kiriman.
- Setiap `addListener` punya pasangan `removeListener`, atau objeknya ikut dibuang.
- Setelah `await`, periksa `context.mounted` sebelum memakai `context`, dan `mounted` sebelum `setState`.
- Belum ada `Timer` di komponen global. Jika nanti ada, batalkan di `dispose`.

## 10. Design token

| Jenis nilai | Contoh | Tempat |
|---|---|---|
| Token | Warna, jarak, radius, lama gerakan | `core/theme` |
| Konstanta komponen | Tinggi gambar 168 di `StateMessage`, skala tekan 0,95 di `AppChip` | Di dalam widget, diberi komentar |
| Batasan Flutter | `kMinInteractiveDimension` 48 | Konstanta Flutter |
| Perhitungan layout | Lebar tab dari lebar layar | Di dalam `build` |
| Magic number | Angka tanpa nama dan tanpa penjelasan | Tidak boleh ada |

- Sebuah angka menjadi token jika dipakai beberapa komponen **dan** harus berubah bersama.
- Jangan menulis `Color(0x…)`, `fontSize`, atau `BoxShadow` di `shared` dan `features`.
- Gaya tulisan diambil dari `Theme.of(context).textTheme`.

## 11. Ikon

- Semua ikon berasal dari Solar dan disimpan di `assets/icons/`. Tidak ada package koleksi ikon atau unduhan saat aplikasi berjalan.
- Lokasi file hanya ditulis di `AppIcons`. Gambarnya hanya lewat `AppIcon`.
- Warna diganti dengan `BlendMode.srcIn`, supaya dua tingkat kepekatan ikon duotone tetap ada.

### Lisensi

Solar Icon Set dibuat oleh 480 Design dengan lisensi [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/legalcode). Bagian 3(a) lisensi itu meminta hal berikut saat ikon dibagikan, termasuk di dalam aplikasi:

1. Mencantumkan pembuat, serta pemberitahuan hak cipta dan tautan sumber jika disediakan.
2. Menyebutkan jika ikonnya diubah.
3. Menyebutkan lisensinya dan menyertakan teks atau tautannya.

Caranya boleh menyesuaikan media. Saat ini keterangannya ada di `assets/icons/LICENSE.txt` dan ikut di dalam aplikasi, tetapi belum terlihat oleh pengguna. Letak atribusi yang terlihat belum diputuskan. Jika bentuk ikon diubah, catat di file itu.

## 12. Gerakan

| Gerakan | Nilai | Tujuan |
|---|---|---|
| Tekan | 100 ms, skala 0,90 sampai 0,98 | Tanda sentuhan diterima |
| Lepas | Pegas `AppMotion.release` | Kembali dengan sedikit pantulan |
| Pindah tab | 260 ms, `AppMotion.enter` | Menunjukkan tab tujuan |
| Sheet naik dan turun | 340 dan 240 ms | Menunjukkan asal sheet |
| Loading | Lingkaran berputar | Tanda proses berjalan |

- Ambil nilainya dari `AppMotion`. Gerakan tidak boleh menunda aksi atau menjalankannya dua kali.
- Saat pengguna mengurangi gerakan: tekan tidak mengecil, tab dan sheet langsung berpindah, lingkaran loading diam. Gunakan `AppMotion.isReduced` atau `AppMotion.moveOf`.
- Tambah gerakan hanya jika membantu pengguna memahami perubahan.
- Animasi daftar yang muncul bergantian dipertimbangkan saat halaman daftar dibuat, bukan dipasang di semua daftar.

## 13. Aksesibilitas

| Hal | Standar |
|---|---|
| Area sentuh | Minimal 48, walau bentuk yang terlihat lebih kecil |
| Kontras tulisan | Minimal 4,5 banding 1, kecuali kontrol nonaktif |
| Kontras ikon yang membawa arti | Minimal 3 banding 1 |
| Tombol tanpa tulisan | Wajib punya label |
| Terpilih, nonaktif, loading | Dibacakan, tidak hanya lewat warna |
| Judul halaman dan sheet | Dikenali sebagai heading |
| Urutan baca | Sama dengan urutan di layar. Jenis status dibaca sebelum pesannya |
| Huruf besar | Tidak meluber pada skala 2. Hanya tulisan tab yang boleh dipotong |
| Fokus dan keyboard | Memakai tombol dan input bawaan Flutter, bukan `GestureDetector` |

Penyesuaian terhadap Figma: tulisan chip keterangan memakai Ink, bukan Muted. Kontrasnya di atas `#E5E6EC` naik dari 4,40 menjadi 13,08.

TalkBack baru dicoba sebagian di emulator. VoiceOver dan keyboard fisik belum. Rinciannya ada di [hasil uji perangkat](README.md#hasil-uji-perangkat-28-desember-2026).

## 14. Modal dan navigasi

### Pemilik route sheet

- `AppBottomSheet.show` membuka sheet di **root Navigator**. Sheet dan area gelapnya menutupi navigasi bawah, walau dibuka dari Navigator milik tab.
- `AppBottomSheet.close` mencari route pemilik `context`, lalu menutupnya di Navigator tempat route itu berada.

| Keadaan saat `close` dipanggil | Hasil |
|---|---|
| Sheet paling atas | Tertutup dengan gerakan turun, hasilnya terkirim |
| Ada dialog di atas sheet | Hanya sheet yang dilepas, dialog tetap terbuka |
| Pengguna sudah menutup sheet | Diabaikan |
| Dipanggil dua kali | Panggilan kedua diabaikan |
| `context` milik halaman biasa | Diabaikan |

Kirim `context` dari `builder` sheet, bukan `context` halaman. Jangan membuat Navigator lain di dalam sheet, karena `close` tidak akan menemukan route sheetnya.

### Turunan ModalBottomSheetRoute

`showModalBottomSheet` tidak punya pilihan untuk memburamkan halaman di belakang sheet. Karena itu sheet memakai turunan kecil `ModalBottomSheetRoute` yang mengganti `buildModalBarrier()`. Method ini publik, dan dokumentasi Flutter mengizinkan turunan menggantinya.

| Risiko | Penanganan |
|---|---|
| Constructor atau barrier berubah di Flutter baru | Jalankan `fvm flutter analyze` dan tes sheet sebelum menaikkan versi |
| Buram berat di HP lama | Ukur di atas peta interaktif. Jika lambat, buang buramnya dan sisakan warna gelap |

### Navigasi

- `FloatingNavBar` dipasang di `Scaffold.bottomNavigationBar` dengan `extendBody: true`. Daftar memakai `MediaQuery.paddingOf(context).bottom` sebagai jarak bawah agar isi terakhir tidak tertutup.
- `AppTopBar`, `AppTabBar`, dan `FloatingNavBar` tidak pernah berpindah halaman sendiri.

## 15. Tes

- Setiap komponen publik punya satu file tes di folder yang sama susunannya.
- Tes memeriksa perilaku yang terlihat: ukuran, callback, keadaan, huruf besar, gerakan, dan pembaca layar.
- Perbaikan bug disertai tes yang gagal sebelum diperbaiki.
- Komponen internal diuji lewat komponen yang memakainya.
- Line coverage hanya menunjukkan baris yang pernah dijalankan. Angka itu tidak menunjukkan semua percabangan sudah dicoba atau hasilnya benar.

## 16. Penegakan aturan

`test/architecture/dependency_test.dart` membaca semua file di `lib/` dan gagal jika:

1. Token memakai selain Flutter, library Dart murni, dan sesama token.
2. `shared` memakai selain Flutter, library Dart murni, token, dan sesama `shared`. Ini menutup fitur, repository, database, GPS, kamera, sensor, dan Riverpod.
3. `flutter_svg` dipakai di luar `AppIcon`, atau diteruskan lewat export.
4. Lokasi `assets/icons/` ditulis di luar `AppIcons`.
5. File saling mengimpor secara melingkar.
6. `features` atau `app` memakai `PressScale` atau `StateMessage`, termasuk lewat export.
7. Kode di `lib/` mengimpor file di luar `lib/`, misalnya showcase.
8. `core` selain token mengimpor `shared`, `features`, atau `app`.
9. Satu fitur mengimpor fitur lain di luar [tabel hubungan](../README.md#hubungan-antar-fitur).
10. `geolocator` dipakai di luar `GeolocatorLocationSource`, atau diteruskan lewat export.
11. `core/geospatial` memakai apa pun selain `dart:math` dan isinya sendiri.
12. `features/*/domain` memakai apa pun selain Dart murni, `core/geospatial`, dan domain.

Yang dibaca adalah `import`, `export`, dan `part` di awal file, baik relatif, package, maupun bersyarat. Tes yang sama membuat pelanggaran contoh di folder sementara untuk memastikan pemeriksanya bekerja.

**Yang tidak bisa ditangkap:**
- Akses perangkat lewat `MethodChannel` dari `package:flutter/services.dart`.
- Ketergantungan tanpa import, misalnya callback yang isinya mengakses database.
- Lokasi ikon yang disusun dari beberapa potongan teks.
- Tanggung jawab widget yang terlalu banyak dan angka tanpa penjelasan.

Hal di atas diperiksa lewat checklist berikut.

### Checklist review

- [ ] Widget punya satu tanggung jawab dan berada di folder yang tepat
- [ ] Tidak ada istilah bisnis di `shared`
- [ ] Tidak ada widget lain yang sudah bisa memenuhi kebutuhan ini
- [ ] Nilai desain berasal dari token, konstanta khusus punya komentar
- [ ] State bisnis tetap di fitur
- [ ] Resource dibuang oleh pembuatnya, `context` aman setelah `await`
- [ ] Kombinasi `AppChip` didukung, `onTap` pada `AppCard` tidak menghilangkan state
- [ ] Label, area sentuh, kontras, huruf besar, dan pengurangan gerak diperiksa
- [ ] Tampilan yang belum ada di Figma dicatat sebagai usulan
- [ ] Semua variant tampil di showcase
- [ ] `components.md` diperbarui, `analyze` dan semua tes lulus

## 17. Temuan yang ditunda

| Temuan | Dikerjakan saat |
|---|---|
| Uji VoiceOver, TalkBack di input dan sheet, keyboard fisik, dan perangkat fisik | Perangkat tersedia |
| Pengukuran performa komponen, SVG, dan sheet | Bersama T12 |
| T10. `splash` mengimpor `app/startup.dart`, sedangkan `app` mengimpor `splash`. Filenya tidak melingkar | Router dibuat |
| T12. Kinerja buram sheet | Peta sudah ada dan tampilannya benar. Kelancaran perlu diukur dengan build profile di perangkat fisik |

T4 dan T6 selesai di Phase 01.9. Label `AppTextField` pindah ke atas kolom jika ruangnya tidak cukup, dan `ReducedMotionScope` mengikuti perubahan Reduce Motion iOS selama aplikasi terbuka.

## 18. Contoh yang benar

```dart
// Widget fitur mengubah data bisnis menjadi tulisan.
class PhotoPointTile extends StatelessWidget {
  const PhotoPointTile({super.key, required this.point, required this.onTap});

  final PhotoPoint point;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      AppListTile(title: point.name, subtitle: point.coordinateText, onTap: onTap);
}
```

```dart
// Sheet ditutup setelah proses selesai. Aman walau pengguna sudah menutupnya.
onPressed: () async {
  final file = await exportReport();
  if (!context.mounted) return;
  AppBottomSheet.close(context, file);
}
```

## 19. Contoh yang dihindari

```dart
// Widget global mengenal istilah bisnis.
class AppListTile {
  const AppListTile({required PhotoPoint point});
}
```

```dart
// Widget global mengambil datanya sendiri.
class StatusBanner extends ConsumerWidget {}
```

```dart
// Pewarisan untuk mengganti warna.
class DangerButton extends AppButton {}
```

```dart
// Navigator.pop menutup apa pun yang paling atas, belum tentu sheet ini.
await exportReport();
Navigator.pop(context);
```

```dart
// Isi kartu kehilangan state saat isReady berubah.
AppCard(onTap: isReady ? open : null, child: const AnimatedPreview())
```
