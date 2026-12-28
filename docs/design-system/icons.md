# Ikon

Semua ikon GeoMetric berasal dari **Solar Icons** dan disimpan di dalam aplikasi, jadi tetap tampil tanpa internet.

| Hal | Keterangan |
|---|---|
| Jumlah | 31 ikon: 25 linear dan 6 bold duotone |
| Berkas | `assets/icons/<nama asli Solar>.svg` |
| Daftar di kode | `lib/core/constants/app_icons.dart` |
| Ukuran kanvas | 24 × 24, tidak diubah |
| Package koleksi ikon | Tidak dipakai |

**Linear** adalah ikon garis. **Bold duotone** adalah ikon isi dengan dua tingkat kepekatan dari satu warna.

## Daftar ikon

Nama konstanta mengikuti nama asli Solar, sehingga mudah dicari di katalog Solar. Kolom "Dipakai di" memuat contoh layar, bukan semua layar.

| Konstanta | Nama asli Solar | Variant | Kegunaan | Dipakai di | Komponen Figma |
|---|---|---|---|---|---|
| `altArrowLeftLinear` | `solar:alt-arrow-left-linear` | linear | Kembali ke halaman sebelumnya | Header semua halaman selain tiga tab | `Solar/Button/back` (`20:41168`) |
| `altArrowRightLinear` | `solar:alt-arrow-right-linear` | linear | Tanda baris bisa dibuka | Baris foto dan pilihan, 03.01, 18.01, 24.01 | `Solar/Inline/next` (`20:41189`) |
| `questionCircleLinear` | `solar:question-circle-linear` | linear | Buka panduan | 01.01, 09.01, 23.03 | `Solar/Button/help` (`20:41175`) |
| `home2Linear` | `solar:home-2-linear` | linear | Tab Beranda | Navigasi bawah | `Solar/Navigation/home` (`20:41222`) |
| `mapLinear` | `solar:map-linear` | linear | Tab Peta dan kolom koordinat | Navigasi bawah, 13.06 | `Solar/Navigation/map` (`20:41223`) |
| `clipboardListLinear` | `solar:clipboard-list-linear` | linear | Tab Riwayat | Navigasi bawah | `Solar/Navigation/survey` (`20:41224`) |
| `gpsLinear` | `solar:gps-linear` | linear | Pusatkan peta ke posisi pengguna | 01.02, 02.02, 03.02 | `Solar/Button/gps` (`20:41170`) |
| `layersLinear` | `solar:layers-linear` | linear | Pilih peta dasar | 01.02, 02.02, 04.07 | `Solar/Button/layers` (`20:41171`) |
| `eyeLinear` | `solar:eye-linear` | linear | Pin sedang terlihat | 01.02, 02.02, 04.07 | `Solar/Button/eye` (`20:41172`) |
| `eyeClosedLinear` | `solar:eye-closed-linear` | linear | Pin sedang disembunyikan | 02.03 | `Solar/Button/hide` (`20:41173`) |
| `addLinear` | `solar:add-linear` | linear | Perbesar peta | 01.02, 02.03, 04.07 | `Solar/Button/plus` (`20:41176`) |
| `minusLinear` | `solar:minus-linear` | linear | Perkecil peta | 02.02 | `Solar/Button/minus` (`20:41177`) |
| `cameraLinear` | `solar:camera-linear` | linear | Ambil foto | 01.02, 02.01, 18.05 | `Solar/Inverse/camera` (`20:41213`) |
| `galleryLinear` | `solar:gallery-linear` | linear | Buka foto | 03.02, 06.01, 07.04 | `Solar/Button/gallery` (`20:41181`) |
| `rulerAngularLinear` | `solar:ruler-angular-linear` | linear | Buat bidang | 01.02, 02.02, 04.07 | `Solar/Inline/measure` (`20:41393`) |
| `targetLinear` | `solar:target-linear` | linear | Tempelkan titik ke foto | 13.01 sampai 13.05 | `Solar/Inline/target` (`20:41408`) |
| `undoLeftRoundLinear` | `solar:undo-left-round-linear` | linear | Batalkan langkah terakhir | 09.02 sampai 10.08, 13.02 sampai 13.05 | `Solar/Inline/undo` (`20:41205`) |
| `penLinear` | `solar:pen-linear` | linear | Ubah nama atau posisi | 17.01, 17.08, 14.01 | `Solar/Inline/edit` (`20:41401`) |
| `trashBinMinimalisticLinear` | `solar:trash-bin-minimalistic-linear` | linear | Hapus data | 06.01, 13.06, 17.01 | `Solar/Inline/trash` (`20:41402`) |
| `documentTextLinear` | `solar:document-text-linear` | linear | Buka laporan | 17.01, 23.03 | `Solar/Inverse/pdf` (`20:41218`) |
| `checkCircleLinear` | `solar:check-circle-linear` | linear | Pilihan yang aktif, pesan berhasil | 02.08, `StatusBanner` | `Solar/Inline/check` (`20:41192`) |
| `infoCircleLinear` | `solar:info-circle-linear` | linear | Pesan keterangan | `StatusBanner` | Usulan, belum ada di Figma |
| `dangerTriangleLinear` | `solar:danger-triangle-linear` | linear | Pesan peringatan | `StatusBanner` | Usulan, belum ada di Figma |
| `dangerCircleLinear` | `solar:danger-circle-linear` | linear | Pesan kesalahan | `StatusBanner`, `ErrorState` | Usulan, belum ada di Figma |
| `circleLinear` | `solar:circle-linear` | linear | Pilihan yang tidak aktif | 02.08, 19.01 sampai 19.04 | `Solar/Inline/radio` (`20:41193`) |
| `cameraBoldDuotone` | `solar:camera-bold-duotone` | bold duotone | Kartu Foto Geotag | 01.01, 01.03 | `Solar/Duotone/camera` (`78:7299`) |
| `rulerAngularBoldDuotone` | `solar:ruler-angular-bold-duotone` | bold duotone | Kartu Buat Bidang | 01.01, 01.03, 24.01 | `Solar/Duotone/measure` (`78:7312`) |
| `gpsBoldDuotone` | `solar:gps-bold-duotone` | bold duotone | Pilihan posisi dari GPS | 03.01 | `Solar/Duotone/gps` (`79:7557`) |
| `targetBoldDuotone` | `solar:target-bold-duotone` | bold duotone | Pilihan estimasi objek | 03.01 | `Solar/Duotone/target` (`79:7558`) |
| `documentTextBoldDuotone` | `solar:document-text-bold-duotone` | bold duotone | Pilihan ekspor satu berkas | 24.01 | `Solar/Duotone/document` (`87:8502`) |
| `documentsBoldDuotone` | `solar:documents-bold-duotone` | bold duotone | Pilihan ekspor dua berkas | 24.01 | `Solar/Duotone/documents` (`87:8503`) |

Bentuk 28 ikon pertama sudah dibandingkan dengan komponen Figma secara visual. Yang berbeda hanya dua ikon dokumen duotone di 24.01: di Figma digambar tangan, sedangkan aplikasi memakai bentuk asli Solar.

## Memakai AppIcons

`AppIcons` hanya berisi lokasi berkas. Jangan menulis `'assets/icons/...'` langsung di widget, supaya salah ketik ketahuan saat kompilasi.

```dart
AppIcons.home2Linear // 'assets/icons/home-2-linear.svg'
```

Menambah ikon baru:

1. Unduh SVG-nya dari katalog Solar dengan nama asli, simpan di `assets/icons/`.
2. Tambahkan konstanta di `AppIcons`, lalu masukkan ke `AppIcons.all`.
3. Tambahkan barisnya di tabel di atas.
4. Jalankan `fvm flutter test`. Tes gagal bila berkas hilang, belum terdaftar, atau kembar.

## Memakai AppIcon

`AppIcon` menggambar satu ikon dari `AppIcons`. Lokasinya di `lib/shared/widgets/icons/app_icon.dart`.

Flutter tidak bisa menggambar SVG sendiri, jadi `AppIcon` memakai package `flutter_svg`. Package ini hanya penggambar, bukan koleksi ikon, dan berkasnya tetap dibaca dari aset lokal. Widget lain cukup memakai `AppIcon`, tidak perlu mengimpor `flutter_svg`.

| Parameter | Isi | Bila kosong |
|---|---|---|
| `icon` | Lokasi berkas dari `AppIcons` | Wajib diisi |
| `size` | Sisi ikon | Mengikuti tema, 24 |
| `color` | Warna ikon | Mengikuti tema, Ink |
| `semanticLabel` | Teks untuk pembaca layar | Ikon dianggap hiasan dan dilewati |

`BlendMode.srcIn` mengganti warna tetapi mempertahankan tingkat transparan. Karena itu satu cara pewarnaan berlaku untuk ikon linear dan duotone.

Contoh pemakaian:

```dart
const AppIcon(icon: AppIcons.home2Linear)

const AppIcon(
  icon: AppIcons.cameraBoldDuotone,
  size: AppSizes.iconFeature,
  color: AppColors.accent,
)
```

Ikon di dalam tombol tanpa teks wajib punya label, misalnya "Kembali".

**Jangan dipakai** untuk foto, logo, atau gambar banyak warna, karena semua bagian akan diberi satu warna.

**Tes:** `test/shared/widgets/icons/app_icon_test.dart` menggambar semua ikon, lalu memeriksa ukuran, warna, dua tingkat kepekatan duotone, dan label pembaca layar.

## Lisensi

Solar Icon Set dibuat oleh [480 Design](https://www.figma.com/community/file/1166831539721848736) dengan lisensi [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Ikon boleh dipakai dan diubah, asalkan pembuatnya dicantumkan. Atribusinya ada di `assets/icons/LICENSE.txt` dan ikut dibawa aplikasi, tetapi belum ditampilkan di layar mana pun.
