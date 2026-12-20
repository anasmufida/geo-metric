# Matriks UI state

`v` ada di New Flow, `x` dibutuhkan tetapi belum digambar, `-` tidak relevan.

| Layar | Initial | Loading | Success | Empty | Error | Izin ditolak | Cari GPS | GPS lemah | Offline | Invalid | Saving |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Beranda | - | x | v 01.01 | x | x | - | x | - | x | - | - |
| Peta | - | x | v 01.02 | x | v 27.08 | v 27.01 | v 27.05 | v 27.03 | v 27.02 | - | - |
| Kamera GPS | v 03.02 | x | v 07.04 | - | x | v 27.01, 27.04 | v 27.05 | v 27.03 | - | - | x |
| Estimasi objek | v 04.01 | x | v 04.05 | - | x sensor | v 27.01, 27.04 | v 27.05 | v 27.03 | - | v 04.03 | x |
| Dari Titik Foto | v 09.01 | x | v 09.05 | x | - | - | - | - | x | v 09.10 | - |
| Gambar Manual | v 13.01 | - | v 13.05 | - | - | - | - | - | x | x | - |
| Edit posisi | v 13.06 | - | - | - | x format salah | - | - | - | - | x | - |
| Panel nama | v 16.06 | - | v 17.01 | - | x gagal simpan | - | - | - | - | x nama kosong | x |
| Riwayat | - | x | v 18.01 | v 18.05, 18.06 | x | - | - | - | - | - | x hapus |
| Laporan | - | x | v 23.02 | v tanpa foto (teks) | x | - | - | - | x citra | - | - |
| Ekspor | v 24.01 | - | v 24.02, 24.05 | - | x gagal tulis | - | - | - | - | - | x mengekspor |

## Cara membaca matriks

**State** adalah keadaan sebuah layar pada satu saat. Baca per baris untuk melihat satu layar, atau per kolom untuk melihat satu masalah di seluruh aplikasi. Kolom **Saving** paling banyak kosong: semua proses menulis belum digambar.

## State yang belum digambar

| State | Mengapa perlu | Usulan tanpa mengubah desain |
|---|---|---|
| Menyimpan foto | Tombol rana dapat tertekan dua kali | Nonaktifkan rana, hitungan naik setelah berkas dan DB selesai |
| Mengekspor | PDF berfoto butuh waktu | Progress pada tombol di 24.01 dan tombol Batal |
| Gagal simpan, penyimpanan penuh | U12 memintanya | StatusBanner galat + Coba lagi |
| Sensor arah tidak ada | Offset mustahil dihitung | StatusView: "Kompas tidak tersedia", arahkan ke Posisi Saya |
| Bidang manual tidak valid | 09.10 hanya untuk titik foto | Pakai pesan yang sama, tandai dua sisi yang berpotongan |
| Titik segaris atau ganda | Bagian dari BR-07 | StatusBanner dan tombol Selesai nonaktif |
| Kurang dari 3 titik foto | 09.01 tidak dapat diselesaikan | Tawarkan Foto Geotag atau Gambar Manual |
| Berkas foto hilang | Foto dapat dihapus lewat galeri | Placeholder + keterangan, geometri tetap tampil |

## Frame yang sama dengan satu widget

- 03.02, 07.04, 07.06, 07.08, 03.03 = `CapturePage(savedCount)`
- 09.01–09.05, 09.07–09.10, 10.01–10.08 = `ParcelFromPhotosPage(selectedIds)`
- 13.01–13.05, 14.01–14.04 = `ParcelDigitizePage(draft, dragging)`
- 11.08, 16.06, 14.05, 13.09 = `SaveParcelSheet(measurement, method)`
- 18.xx, 19.07–19.10 = `HistoryPage(tab, items, notice)`
- 18.08–18.10, 19.01–19.06 = `DeleteConfirmDialog(target, impact)`

Contoh model state: daripada `isLoading`, `isError`, dan `isSaving` yang bisa bernilai true bersamaan, pakai `sealed class CaptureState` dengan `Searching`, `Ready`, `Saving`, `Denied`, `Failed`. Kombinasi mustahil tidak dapat ditulis.
