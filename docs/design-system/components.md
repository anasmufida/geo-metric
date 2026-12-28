# Komponen global

Sembilan belas widget yang dipakai ulang di semua fitur. Semuanya hanya menerima data dan callback. Tidak ada yang memakai Riverpod atau mengenal bidang, foto, dan survei.

Aturan membuat dan mengubah komponen ada di [Aturan arsitektur komponen](architecture-rules.md). Semua keadaannya bisa dicoba lewat [showcase](README.md#showcase).

| Widget | File | Figma |
|---|---|---|
| `AppButton` | `lib/shared/widgets/buttons/app_button.dart` | `74:20074` |
| `AppIconButton` | `lib/shared/widgets/buttons/app_icon_button.dart` | `20:41168`, `20:41170` sampai `20:41177`, `20:41181` |
| `AppCard` | `lib/shared/widgets/cards/app_card.dart` | `78:7016`, `74:20107`, `74:20121` |
| `AppChip` | `lib/shared/widgets/buttons/app_chip.dart` | `74:20116`, `23:43771` |
| `AppTextField` | `lib/shared/widgets/inputs/app_text_field.dart` | `86:8373` |
| `AppCheckRow` | `lib/shared/widgets/inputs/app_check_row.dart` | `87:8475` |
| `AppTopBar` | `lib/shared/widgets/navigation/app_top_bar.dart` | `74:20101`, bernama `AppHeader` |
| `AppTabBar` | `lib/shared/widgets/navigation/app_tab_bar.dart` | `74:20111`, bernama `SegmentedTabs` |
| `FloatingNavBar` | `lib/shared/widgets/navigation/floating_nav_bar.dart` | `72:19758`, bernama `Navigation/Floating` |
| `AppBottomSheet` | `lib/shared/widgets/sheets/app_bottom_sheet.dart` | `28:45366`, `31:57911`, `28:54997`, bernama `AppFloatingSheet` |
| `ConfirmSheet` | `lib/shared/widgets/sheets/confirm_sheet.dart` | `28:47286`, `28:56038`, `28:53007`, `28:53242` |
| `OptionSheet` | `lib/shared/widgets/sheets/option_sheet.dart` | `28:45295` |
| `MapLabel` | `lib/shared/widgets/map/map_label.dart` | `74:20118`, `74:20117` |
| `MapScaleLabel` | `lib/shared/widgets/map/map_scale_label.dart` | Skala di 01.02 dan 13.01 |
| `MapFooter` | `lib/shared/widgets/map/map_footer.dart` | Kredit mengikuti 02.04 |
| `MapPanel` | `lib/shared/widgets/map/map_panel.dart` | `28:44862`, `28:52044` |
| `AppListTile` | `lib/shared/widgets/cards/app_list_tile.dart` | `74:20112`, `74:20108`, `74:20121` |
| `StatusBanner` | `lib/shared/widgets/feedback/status_banner.dart` | `74:20106` |
| `EmptyState` | `lib/shared/widgets/feedback/empty_state.dart` | Usulan, mengikuti `28:55617` |
| `ErrorState` | `lib/shared/widgets/feedback/error_state.dart` | `28:55617` sampai `28:55770`, `28:55823` |
| `LoadingState` | `lib/shared/widgets/feedback/loading_state.dart` | `28:55804` |

## Susunan folder

| Folder | Isi |
|---|---|
| `buttons/` | `AppButton`, `AppIconButton`, `AppChip`, `PressScale` |
| `inputs/` | `AppTextField`, `AppCheckRow` |
| `navigation/` | `AppTopBar`, `AppTabBar`, `FloatingNavBar` |
| `cards/` | `AppCard`, `AppListTile` |
| `sheets/` | `AppBottomSheet`, `ConfirmSheet`, `OptionSheet`, `showUnavailableSheet`, `showSettingsSheet` |
| `map/` | `MapLabel`, `MapScaleLabel`, `MapFooter`, `MapPanel` |
| `feedback/` | `StatusBanner`, `EmptyState`, `ErrorState`, `LoadingState`, `StateMessage` |
| `icons/` | `AppIcon` |

Folder tes di `test/shared/widgets/` memakai nama yang sama.

`PressScale` di `lib/shared/widgets/buttons/press_scale.dart` adalah efek tekan yang dipakai empat widget pertama. Halaman tidak perlu memakainya langsung.

## AppButton

```dart
AppButton(
  label: 'Ekspor & Bagikan',
  icon: AppIcons.documentTextLinear,
  onPressed: () {},
)
```

| Variant | Latar | Tulisan | Tinggi | Ikon | Pakai untuk |
|---|---|---|---:|---:|---|
| `primary` | Ink | Putih | 54 | 20 | Tindakan utama, satu per layar |
| `secondary` | `#F0F0F0` | Ink | 54 | 16 | Tindakan pendamping |
| `danger` | Error | Putih | 54 | 20 | Menghapus data |
| `text` | Tanpa latar | Ink | 44 | 16 | Batal |

- `onPressed: null` membuat tombol nonaktif: latar `#E5E6EC`, tulisan Muted.
- `isLoading: true` menahan aksi dan mengganti ikon dengan lingkaran loading. Tulisan tetap tampil, misalnya "Menyimpan". Lingkarannya diam jika gerakan dikurangi.
- Tombol selalu mengisi lebar yang tersedia. Di dalam `Row`, bungkus dengan `Expanded`.

## AppIconButton

```dart
AppIconButton(
  icon: AppIcons.altArrowLeftLinear,
  semanticLabel: 'Kembali',
  onPressed: () {},
)
```

| Ukuran | Lingkaran | Ikon | Pakai untuk |
|---|---:|---:|---|
| `small` | 40 | 22 | Tombol di atas peta |
| `medium` | 44 | 22 | Header dan kamera |
| `large` | 48 | 24 | Bantuan di Beranda |

Tidak ada tampilan terpilih. Tombol pin memakai ikon dan label yang berganti: `eyeLinear` dengan "Sembunyikan pin", lalu `eyeClosedLinear` dengan "Tampilkan pin".

## AppCard

```dart
AppCard(
  radius: AppRadius.cardSmall,
  onTap: () {},
  child: const Text('Citra satelit tidak muncul?'),
)
```

| Parameter | Bawaan | Isi |
|---|---|---|
| `child` | Wajib | Isi kartu |
| `onTap` | `null` | Tanpa aksi, kartu bukan tombol |
| `padding` | 16 di semua sisi | Jarak isi ke tepi |
| `radius` | 24 | 20 untuk kartu kecil, 28 untuk kartu Beranda |

Latar dan garis terang di tepi atas sengaja tidak bisa diganti, supaya semua kartu sama. Kartu khusus fitur dibuat dengan membungkus `AppCard`, bukan menambah parameter di sini.

## AppChip

```dart
AppChip(label: 'Hapus', icon: AppIcons.trashBinMinimalisticLinear, isDanger: true, onTap: () {})
AppChip(label: 'Gambar manual')
```

| Keadaan | Cara | Tampilan |
|---|---|---|
| Biasa | `onTap` diisi | Putih, tulisan Ink |
| Aktif | `isSelected: true` | Ink, tulisan putih |
| Hapus | `isDanger: true` | Putih, tulisan Error, ikon Ink |
| Keterangan | `onTap` kosong | `#E5E6EC`, tulisan Ink, ikon Muted, bukan tombol |

Isi `semanticLabel` jika tulisannya hanya tanda, misalnya "+" dibaca "Tambah tinggi". `isSelected` dan `isDanger` hanya berlaku saat `onTap` diisi.

## AppTextField

```dart
AppTextField(
  controller: namaController,
  label: 'Nama bidang',
  hint: 'Contoh: Kebun Sleman',
  icon: AppIcons.penLinear,
  errorText: pesanKesalahan,
  textInputAction: TextInputAction.done,
  onSubmitted: simpan,
)
```

| Parameter | Bawaan | Isi |
|---|---|---|
| `controller` | Wajib | Penyimpan isi, milik halaman |
| `label`, `icon` | Wajib | Nama dan ikon di sebelah kiri isi. Label pindah ke atas kolom jika tidak muat |
| `focusNode` | Dibuat Flutter | Isi jika halaman perlu mengatur fokus |
| `hint` | Kosong | Contoh isian |
| `errorText` | Kosong | Pesan kesalahan dari halaman |
| `enabled` | `true` | `false` untuk kolom abu |
| `readOnly` | `false` | `true` agar isi bisa disalin tetapi tidak diubah |
| `autocorrect` | `true` | `false` untuk nama tempat, agar tidak diganti keyboard |
| `keyboardType`, `textInputAction`, `inputFormatters` | Bawaan Flutter | Jenis keyboard, tombol pojok, dan penyaring huruf |
| `onChanged`, `onSubmitted` | Kosong | Callback |

| Keadaan | Tampilan |
|---|---|
| Kosong | Label Ink, contoh Muted |
| Terisi | Label Muted, isi Ink |
| Sedang diisi | Garis Ink 1,5 |
| Salah | Garis Error 1,5 dan pesan di bawah kolom |
| Nonaktif | Latar `#E5E6EC`, isi Muted |

**Letak label:** di samping isi seperti Figma selama lebarnya paling banyak 40% kolom dan contoh isian terbaca utuh. Selain itu label pindah ke atas, misalnya pada huruf besar atau layar sempit. Isi dan fokus tidak hilang saat label berpindah.

**Kepemilikan:** yang membuat `controller` dan `focusNode` juga yang membuangnya. `AppTextField` tidak pernah memanggil `dispose` pada keduanya. Isi awal ditulis lewat `TextEditingController(text: ...)`.

**Validasi** seperti "nama wajib diisi" dilakukan di fitur. Hasilnya dikirim lewat `errorText`.

**Jangan dipakai** untuk tulisan beberapa baris atau pencarian, karena belum ada rancangannya.

## AppCheckRow

```dart
AppCheckRow(
  label: 'Hapus juga file di galeri HP',
  value: hapusFile,
  onChanged: (nilai) => setState(() => hapusFile = nilai),
)
```

- Seluruh baris bisa ditekan, dan aksinya hanya berjalan sekali.
- `onChanged: null` membuat baris nonaktif.
- Dipakai di 19.01 sampai 19.04.

**Jangan dipakai** untuk memilih satu dari beberapa pilihan, misalnya peta dasar di 02.08. Pembaca layar akan salah menyebutnya sebagai centang.

## AppTopBar

```dart
AppTopBar(
  title: 'Dari Titik Foto',
  onBack: kembali,
  trailing: AppIconButton(
    icon: AppIcons.questionCircleLinear,
    semanticLabel: 'Panduan',
    onPressed: bukaPanduan,
  ),
)
```

| Bentuk di Figma | Cara |
|---|---|
| `None` | Isi `onBack` |
| `Help` | Isi `onBack` dan `trailing` |
| `TitleOnly` | Isi `title` saja, dipakai di Riwayat |

- Judul panjang turun baris dan tidak dipotong.
- Latarnya bening. Jarak kiri dan kanan 16 diberikan oleh halaman.
- Jarak dari status bar sudah termasuk. Letakkan di urutan pertama isi halaman, bukan di `Scaffold.appBar`, supaya latar halaman tetap terlihat di belakangnya.
- Tidak pernah berpindah halaman sendiri. Halaman yang menentukan lewat `onBack`.

**Jangan dipakai** di Beranda. Header di sana berisi logo dan hanya ada satu.

## AppTabBar

```dart
AppTabBar(
  tabs: const ['Titik Foto', 'Bidang'],
  selectedIndex: tabAktif,
  onChanged: (index) => setState(() => tabAktif = index),
)
```

- Semua tab sama lebar. Tulisan yang tidak muat dipotong dengan titik-titik.
- `onChanged` hanya dipanggil saat tab berganti.
- Tidak ada ikon atau tab nonaktif, karena tidak ada di Figma.

**Jangan dipakai** untuk lebih dari empat tab atau untuk berpindah halaman utama.

## FloatingNavBar

```dart
Scaffold(
  extendBody: true,
  body: isiHalaman,
  bottomNavigationBar: FloatingNavBar(
    items: const [
      FloatingNavItem(icon: AppIcons.home2Linear, label: 'Beranda'),
      FloatingNavItem(icon: AppIcons.mapLinear, label: 'Peta'),
      FloatingNavItem(icon: AppIcons.clipboardListLinear, label: 'Riwayat'),
    ],
    selectedIndex: tabAktif,
    onChanged: pindahTab,
  ),
)
```

| Bagian | Nilai |
|---|---|
| Kapsul | Tinggi 58, `#F0F0F0`, tanpa bayangan |
| Tab | 54, jarak 2, ikon 24 |
| Tab aktif | Lingkaran hitam, ikon putih |
| Jarak bawah | 20, atau ruang aman HP jika lebih besar |

- `extendBody: true` membuat isi halaman terlihat memudar di belakang kapsul. Latar yang memudar tidak menghalangi sentuhan.
- `label` tidak terlihat, tetapi dibacakan oleh pembaca layar.
- Daftar tab dan tujuannya ditentukan pemakai, bukan widget ini.

## AppBottomSheet

```dart
final format = await AppBottomSheet.show<String>(
  context: context,
  builder: (context) => AppBottomSheet(
    title: 'Ekspor & Bagikan',
    description: 'Pilih format berkas.',
    secondaryAction: AppButton(
      label: 'Batal',
      variant: AppButtonVariant.text,
      onPressed: () => AppBottomSheet.close(context),
    ),
    child: AppListTile(
      title: 'PDF saja',
      onTap: () => AppBottomSheet.close(context, 'pdf'),
    ),
  ),
);
```

| Bagian | Isi |
|---|---|
| `title` | Wajib, dikenali pembaca layar sebagai judul |
| `description`, `child` | Penjelasan dan isi bebas, ikut digulir jika panjang |
| `primaryAction` | `AppButton` utama, selalu terlihat |
| `secondaryAction` | `AppButton` dengan variant `text` |
| `show<T>(isDismissible: true)` | Membuka sheet. Hasilnya `null` jika ditutup tanpa memilih |
| `close(context, hasil)` | Menutup sheet pemilik `context`. Diabaikan jika sheet itu sudah tertutup |

- Jarak 16 dari tepi layar, radius 28, latar `AppGradients.sheet`, halaman di belakangnya gelap 28% dan buram.
- Selalu menutupi seluruh aplikasi, termasuk navigasi bawah.
- `isDismissible: false` mematikan tekan area gelap, tarikan ke bawah, dan tombol kembali Android.
- Sheet naik di atas keyboard. Jika ruangnya sangat pendek, tombolnya ikut digulir.
- Naik 340 ms dan turun 240 ms. Langsung tampil jika gerakan dikurangi.

**Jangan dipakai** untuk panel yang menempel di bawah peta (02.01, 06.xx, 17.xx). Panel itu bagian halaman peta dan tidak menutup layar di belakangnya.

## ConfirmSheet

```dart
final setuju = await ConfirmSheet.show(
  context: context,
  title: 'Hapus bidang?',
  description: 'Titik fotonya tetap ada.',
  confirmLabel: 'Hapus bidang',
  isDestructive: true,
);
if (setuju) hapusBidang();
```

| Parameter | Bawaan | Isi |
|---|---|---|
| `title`, `description`, `confirmLabel` | Wajib | Pertanyaan, akibat, dan nama tindakan |
| `cancelLabel` | `Batal` | Boleh lebih jelas, misalnya "Lanjut memilih" |
| `isDestructive` | `false` | `true` membuat tombol setuju merah |
| `child` | Kosong | Isi tambahan, misalnya `AppCheckRow` di 19.01 |

- Hasilnya `true` hanya jika tombol setuju ditekan. Cara menutup lainnya menghasilkan `false`.
- Tidak pernah menghapus data. Pemanggil yang bertindak setelah menerima `true`.

**Jangan dipakai** untuk tindakan yang mudah diurungkan.

## AppListTile

```dart
AppListTile(
  title: 'PDF dan KMZ',
  subtitle: 'Laporan dan batas untuk Google Earth',
  icon: AppIcons.documentsBoldDuotone,
  onTap: pilihKeduanya,
)
```

| Parameter | Isi |
|---|---|
| `title` | Wajib |
| `subtitle`, `meta` | Baris kedua dan ketiga, Muted |
| `icon` atau `leading` | Ikon 32 atau gambar di kotak 52. Pilih salah satu |
| `trailing` | Isi kanan. Jika kosong, panah tampil saat `onTap` diisi |
| `onTap` | Kosong berarti baris hanya menampilkan isi |

| Bentuk di Figma | Cara | Tinggi |
|---|---|---:|
| `OptionTile` | `icon`, `subtitle`, `onTap` | 68 |
| `PhotoPointTile` | `leading`, `subtitle`, `meta` | 70 |
| `InfoCard` | `title` dan `subtitle` saja | 60 |
| `Link/Row` | `title` dan `onTap` | 48 |

**Jangan dipakai** untuk pilihan radio seperti peta dasar di 02.08.

## StatusBanner

```dart
StatusBanner(tone: StatusTone.warning, message: 'Akurasi GPS masih rendah')
```

| `StatusTone` | Ikon | Tulisan | Dibacakan |
|---|---|---|---|
| `info` | `infoCircleLinear`, Accent | Ink | Informasi |
| `success` | `checkCircleLinear` | Success | Berhasil |
| `warning` | `dangerTriangleLinear` | Warning | Peringatan |
| `error` | `dangerCircleLinear` | Error | Kesalahan |

- Isi `onTap` jika pesannya bisa dibuka. Panah tampil dan tingginya menjadi 48.
- Peringatan dan kesalahan langsung dibacakan saat muncul. Info dan berhasil tidak, karena status GPS sering berubah.

**Jangan dipakai** untuk penjelasan panjang. Pakai `AppListTile` tanpa ikon.

## EmptyState, ErrorState, dan LoadingState

```dart
EmptyState(
  icon: AppIcons.cameraLinear,
  title: 'Belum ada titik foto',
  description: 'Ambil foto untuk mulai memetakan.',
  primaryAction: AppButton(label: 'Ambil foto', onPressed: bukaKamera),
)

ErrorState(
  title: 'Tidak ada koneksi',
  description: 'Peta dasar membutuhkan internet.',
  primaryAction: AppButton(label: 'Coba lagi', onPressed: muatUlang),
)

const LoadingState(title: 'Menunggu posisi GPS')
```

| Widget | Pakai saat | Tanda |
|---|---|---|
| `EmptyState` | Data berhasil dibaca, tetapi memang belum ada | Ikon pilihan pemakai, Accent |
| `ErrorState` | Data atau layanan tidak bisa dipakai | `dangerCircleLinear`, Error |
| `LoadingState` | Hasilnya belum diketahui | Lingkaran berputar |

- Ketiganya memakai susunan `StateMessage`. Halaman tidak perlu memakai `StateMessage` langsung.
- `image` menampilkan gambar setinggi 168 di atas judul.
- `ErrorState` menerima `child`, misalnya `StatusBanner` tentang apa yang masih bisa dipakai.
- Ketiganya mengisi tinggi yang tersedia. Letakkan di dalam `Expanded` atau sebagai isi halaman, bukan di dalam area gulir.
- Judul dan penjelasan ditulis halaman dalam bahasa pengguna. Jangan mengirim teks exception.
- Lingkaran loading diam jika gerakan dikurangi.

| Kebutuhan kecil di dalam halaman | Pakai |
|---|---|
| Kosong di samping peta (18.05, 18.06) | `AppListTile` dan `AppButton` |
| Gagal sebagian | `StatusBanner` dengan `onTap` |
| Menunggu tombol selesai | `AppButton(isLoading: true)` |

## Usulan yang belum ada di Figma

| Usulan | Alasan |
|---|---|
| Ikon di `StatusBanner`, menggantikan titik warna | Status terbaca tanpa bergantung pada warna |
| Tulisan `info` memakai Ink, bukan Accent | Kontras Accent di atas putih hanya 3,15 banding 1 |
| `EmptyState` satu halaman | Figma hanya punya bentuk kecil di samping peta |
| Ikon di kiri judul `EmptyState` dan `ErrorState` | Membedakan ketiga keadaan |
| Lingkaran di `LoadingState` | 27.05 hanya berisi foto dan tulisan |
| Gerakan sheet naik dan turun | Prototipe hanya memudarkan layar 160 ms |

Gagal menyimpan dan gagal mengekspor belum dirancang di Figma.

## Efek tekan

1. Saat ditekan, widget mengecil selama 100 ms: tombol 96%, chip 95%, tombol bulat 90%, kartu 98%.
2. Saat dilepas, pegas menariknya kembali dan sedikit melewati ukuran asli.
3. Ketukan yang sangat cepat tetap menyelesaikan gerakan mengecil dulu, supaya terlihat.

Gerakan mati jika pengguna mengaktifkan pengurangan gerak di Android atau iOS. Lapisan tipis saat ditekan tetap muncul sebagai tanda.

## Gerakan perpindahan

`AppTabBar` dan `FloatingNavBar` menggeser penanda aktif selama 260 ms dengan irama `AppMotion.enter`. Warna tulisan dan ikon berubah bersamaan. Keduanya tidak mengecil saat ditekan, karena gerakan penanda sudah menjadi tanda.

`AppMotion.isReduced` memeriksa pengaturan kurangi gerakan di Android dan iOS. Jika aktif, penanda langsung berpindah.

## Area sentuh

Tombol bulat dan chip terlihat 36 sampai 44, tetapi area sentuhnya minimal 48. Saat menyusun halaman, chip memakan tinggi 48, yaitu 6 lebih banyak di atas dan bawah daripada di Figma. Kurangi jarak di sekitarnya sebesar itu.

## Yang tidak dibuat

| Usulan | Alasan |
|---|---|
| Tombol outline | Tidak ada di Figma |
| Ikon di kanan tombol atau chip | Tidak dipakai di Figma |
| Pilihan ukuran `AppButton` | Tinggi sudah ditentukan variant |
| Tampilan terpilih pada tombol bulat dan kartu | Tidak ada di Figma |
| Chip nonaktif | Figma menyembunyikan chip yang belum berguna |
| Tombol hapus isi dan teks bantuan di `AppTextField` | Tidak ada di Figma |
| Keterangan kedua di `AppCheckRow` | Tidak ada di Figma |
| Subjudul di `AppTopBar` | Tidak ada di Figma |
| `InfoCard` | Tampilannya sama dengan `AppListTile` tanpa ikon |
| `AppDialog` | Figma memakai sheet untuk semua konfirmasi |
| `AppSnackBar` | Figma menampilkan hasil lewat `StatusBanner` di halaman |
| Skeleton | Tidak ada di Figma, dan data dibaca dari HP |
| Garis pegangan dan tombol tutup di `AppBottomSheet` | Tidak ada di Figma. Menutup lewat Batal, area gelap, atau tarikan |
| Ikon dan loading di `ConfirmSheet` | Tidak ada di Figma. Sheet sudah tertutup sebelum tindakan berjalan |

## Beda dari Figma

- "Urungkan" di 09.02 sampai 10.08 memakai ikon 20 dan bayangan kecil sendiri. Di aplikasi mengikuti chip lain: ikon 16 tanpa bayangan.
- Loading dan tombol bulat nonaktif belum digambar di Figma. Warnanya mengikuti `AppButton`.
- Bar navigasi di 01.01 dan 18.01 punya garis putih 1 px, sedangkan 11 layar lain dan komponennya tidak. Aplikasi mengikuti komponennya.
- Tulisan chip keterangan memakai Ink, bukan Muted. Kontrasnya naik dari 4,40 menjadi 13,08, melewati batas 4,5.
- Label `AppTextField` berada di atas kolom jika ruangnya sempit. Figma hanya punya bentuk di samping.
- `AppCheckRow` setinggi 48, bukan 44, supaya area sentuhnya sama dengan widget lain.
- Tombol di `AppTopBar` berada 2 px lebih ke dalam, karena lingkaran 44 berada di area sentuh 48.
- Prototipe memudarkan seluruh layar selama 160 ms saat tab berganti. Di aplikasi hanya penandanya yang bergeser.

## Tes

Setiap widget punya satu berkas tes dengan nama yang sama di `test/shared/widgets/`, di folder yang sama dengan widgetnya. Isinya memeriksa ukuran, warna, callback, keadaan nonaktif, huruf besar, gerakan, dan pembaca layar sesuai kebutuhan widget itu.
