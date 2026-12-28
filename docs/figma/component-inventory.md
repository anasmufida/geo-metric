# Inventaris komponen dan peta widget Flutter

Dokumen ini menghubungkan komponen Figma dengan widget Flutter yang **diusulkan**. Enam belas widget sudah dibuat; nama dan parameternya yang berlaku ada di [Komponen global](../design-system/components.md).

Pada 27 Desember 2026, bagian yang berulang di New Flow diganti menjadi komponen global. Papannya bernama **GeoMetric / Global components** (`74:19992`) di halaman Design System and Draft. Mengubah satu komponen utama akan mengubah semua layar yang memakainya.

## Komponen global

Nama Figma sengaja disamakan dengan nama widget, supaya mudah dicari.

| Komponen Figma | Varian | Dipakai | Ukuran | Widget Flutter (usulan) | Parameter utama |
|---|---|---:|---|---|---|
| `AppButton` | Primary, Secondary, Danger, Disabled, dengan atau tanpa ikon | 127 | Tinggi 54, radius 100 | `AppButton` | `label`, `type`, `icon`, `onPressed` |
| `AppHeader` | None, Help, TitleOnly | 74 | Tinggi 48 | `AppHeader` | `title`, `onBack`, `onHelp` |
| `StatusBanner` | Success, Warning, Error, Info | 66 | Padding 12/16, radius 20 | `StatusBanner` | `tone`, `message`, `onTap` |
| `MetricsCard` | Satu bentuk | 35 | Padding 16, radius 24 | `MetricsCard` | `area`, `perimeter`, `pointCount` |
| `PhotoPointTile` | Satu bentuk | 38 | Foto 52, radius 24 | `PhotoPointTile` | `photo`, `title`, `coordinate`, `meta`, `onTap` |
| `OptionTile` | Satu bentuk | 11 | Foto 52, radius 24 | `OptionTile` | `image` atau `icon`, `title`, `subtitle`, `onTap` |
| `SegmentedTabs` | Photo, Parcel | 11 | Tinggi 48, pil aktif 40, radius 100 | `SegmentedTabs` | `active`, `onChanged` |
| `AppChip` | Default, Selected, Tag | 45 | Tinggi 36 | `AppChip` | `label`, `state`, `onTap` |
| `InfoCard` | Satu bentuk | 26 | Padding 12/16, radius 20 | `InfoCard` | `title`, `body`, `onTap` |
| `MapLabel` | Default, Success, Warning | 117 | Padding 8/12, radius 20 | `MapLabel` | `label`, `tone`, `onTap` |
| `ActionChip/*` | Hapus, Ubah nama, Buka foto, dan lainnya | 38 | Tinggi 36 | `AppChip` dengan `icon` dan `isDanger` | `icon`, `label`, `onTap` |
| `Controls/Undo` | Satu bentuk | 19 | Tinggi 36 | `AppChip` dengan `icon` | `onTap` |
| `Action/FotoGeotag`, `Action/BuatBidang` | Dua kartu di Beranda | 2 | 175 × 144, radius 28 | `HomeActionCard` | `icon`, `tone`, `title`, `subtitle`, `onTap` |
| `Navigation/Floating` | Home, Map, Surveys | 13 | Pil 170 × 58 | `AppNavigationBar` | `current`, `onChanged` |

`MetricsCard`, `PhotoPointTile`, `OptionTile`, `InfoCard`, `StatusBanner`, dan `HomeActionCard` memakai alas yang sama, yaitu `SurfaceCard` (lihat Gaya kartu di [design-system.md](design-system.md)).

`Tag` adalah keterangan yang **tidak** bisa ditekan, misalnya "Gambar manual". Warnanya abu supaya tidak disangka tombol.

`SegmentedTabs` memakai jalur `#F0F0F0` dengan jarak dalam 4. Tab aktif berupa pil putih dengan bayangan `0 2 8` (`#273044` 10%) dan teks SemiBold 14 Ink. Tab lain memakai Medium 14 Muted.

Kolom "Dipakai" dihitung sebelum pengurangan teks pada 27 Desember 2026. Sebagian `StatusBanner` dan `AppChip` kini disembunyikan dan belum dihitung ulang.

### Yang tetap berupa susunan, bukan komponen

| Bagian | Alasan | Widget Flutter (usulan) |
|---|---|---|
| `AppSheet` | Isinya berbeda di tiap layar, dan komponen Figma tidak punya lubang isi bebas lewat alat yang dipakai. Semua sheet memakai nama dan jarak yang sama | `AppSheet(title, children, action)` |
| Dialog konfirmasi | Gabungan `AppSheet`, `InfoCard`, dan dua `AppButton` | `ConfirmSheet(title, message, confirmLabel, isDanger)` |
| Baris dua tombol | Dua `AppButton` sama lebar, jarak 12 | `ButtonRow` atau `Row` dengan dua `Expanded` |
| Pin dan garis bidang | Digambar di atas peta | `PhotoMarker`, `ParcelLayer` |

### Aturan pemakaian

1. Satu layar hanya punya **satu** tombol Primary.
2. Danger hanya untuk menghapus data. Tombol membatalkan sketsa boleh memakai Danger karena sketsa ikut hilang.
3. Tombol dalam satu baris selalu sama lebar: 173 px pada layar 390 px, jarak 12.
4. Warna garis bidang: kuning untuk yang sedang dibuat, hijau untuk yang tersimpan.
5. Yang tidak bisa ditekan tidak memakai bentuk tombol hitam atau putih.

### Contoh membaca peta ini

Layar 17.01 dapat dibaca sebagai: `ParcelLayer` di peta, lalu `AppSheet` berisi dua chip aksi, `MetricsCard`, kartu rincian, dan `AppButton` Primary berikon. Hanya kartu rincian yang khusus untuk layar itu.

## Lokasi widget

Syarat masuk `shared/widgets/`: dipakai minimal dua fitur dan tidak tahu aturan bisnis.

| Lokasi | Widget |
|---|---|
| `shared/widgets/` | AppButton, AppHeader, AppSheet, ConfirmSheet, StatusBanner, OptionTile, AppChip, SurfaceCard, InfoCard, MetricsCard, AppNavigationBar |
| `features/map/` | GeoMap, MapLabel, PhotoMarker, ParcelLayer, MapControls, ScaleBar, UserLocationDot |
| `features/geotag/` | PhotoPointTile, CameraPreviewFrame, ShutterButton, WatermarkOverlay, OffsetReadout, HeightStepper |
| `features/parcel/` | VertexHandle, SegmentLabel, SnapTarget, SaveParcelForm |
| `features/home/` | HomeActionCard, HomeMapPreview |
| `features/history/` | SegmentedTabs, HistoryPage |
| `features/report/` | ReportPageView, VertexTable, QrBlock |

PhotoPointTile memakai istilah domain, sehingga ditempatkan di `geotag` dan diekspor lewat API publik fitur itu untuk dipakai Riwayat. MetricsCard hanya menampilkan teks yang sudah jadi, sehingga boleh di `shared/widgets/`, sama dengan rancangan pada dokumen 12.

## Component set lain di Figma

| Component set | Varian |
|---|---|
| `Map/Marker` | Default, Selected, GPS, Invalid |
| `Filter/Chip` | Idle, Selected, Disabled |
| `Input/Field` | Empty, Filled, Error |
| `Navigation/Mobile` | Versi lama, hanya dipakai layar Draft |
| `Map/GPSFollow` | Start, Moving |
| `Survey/SaveMotion` | Ready, Pressed |
| `Survey/Selection` | Available, Chosen, Invalid |
| `Gallery/Row 01` sampai `04` | Entering, Visible |
| `Controls/LayerSwitch` | On, Off |

Sebagian komponen lama milik fitur yang sudah dihapus dari New Flow, jadi keberadaannya bukan bukti kebutuhan. `Input/Field` sudah punya varian Error, padahal New Flow tidak menggambar nama kosong. Tampilannya dapat mengikuti varian itu.

**Varian** adalah bentuk yang digambar desainer. **State** adalah keadaan saat aplikasi berjalan. Satu state dapat memakai beberapa varian sekaligus.

## Yang belum ada

- `AppButton` belum punya bentuk **memuat**, padahal menyimpan foto dan mengekspor membutuhkannya.
- `Text style` Figma belum dibuat. Alat yang dipakai hanya dapat mengikat ukuran huruf ke variabel, sehingga text style harus dibuat manual.
- Pin peta memakai radius 8–17 karena foto di dalamnya harus sejajar dengan bingkainya. Nilai itu milik `PhotoMarker`, bukan token umum.

## Pelajaran dari pengulangan

Sebelum menjadi komponen, StatusBanner disalin 65 kali dan MetricsCard 35 kali. Akibatnya ukuran, warna, dan kalimatnya mulai berbeda antar layar. Hal yang sama terjadi pada kode: salinan yang tidak punya sumber tunggal hampir selalu berakhir berbeda.
