# Kamera dan lokasi

Dokumen ini menjelaskan cara aplikasi memakai kamera dan GPS saat Foto Geotag. Alur lengkapnya ada di [Foto Geotag](direct-geotagging.md).

**Phase 07, 29 Desember 2026**

## Paket

| Paket | Versi | Lisensi | Tugas |
|---|---|---|---|
| `camera` | 0.12.2 | BSD-3 | CameraX di Android (minimal API 23), AVFoundation di iOS |
| `image` | 4.15.1 | MIT | Menulis JPEG. Flutter sendiri hanya bisa menulis PNG |

Delapan paket bertambah di `pubspec.lock` dan tidak ada versi lama yang berubah. Yang tidak dipakai: `image_picker` (membuka galeri atau aplikasi kamera lain), `permission_handler` (izin sudah ditangani kedua plugin), dan penulis EXIF.

## Izin

| Izin | Android | iOS |
|---|---|---|
| Kamera | `CAMERA` | `NSCameraUsageDescription` |
| Lokasi saat dipakai | `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` | `NSLocationWhenInUseUsageDescription` |
| Mikrofon, galeri, lokasi latar belakang | Tidak diminta | Tidak diminta |

Plugin kamera membawa izin mikrofon dan penyimpanan bersama. Ketiganya (`RECORD_AUDIO`, `WRITE_EXTERNAL_STORAGE`, `READ_EXTERNAL_STORAGE`) dibuang di manifest, dan hasilnya diperiksa di APK. Kamera juga ditandai tidak wajib, sehingga HP tanpa kamera tetap bisa memasang aplikasi.

Android hanya melaporkan "ditolak", tanpa membedakan penolakan permanen. Karena itu layar selalu menawarkan pengaturan.

## Lifecycle

| Kejadian | Kamera dan GPS |
|---|---|
| Layar kamera dibuka | GPS lalu kamera, supaya dialog izin bergantian |
| Aplikasi tersembunyi | Keduanya mati |
| Aplikasi kembali | Menyala lagi tanpa meminta izin ulang |
| Ditutup saat kamera masih menyala | Kamera yang baru siap langsung dimatikan |
| Kamera ditolak, tidak ada, atau direbut aplikasi lain | GPS ikut mati, layar menawarkan jalan keluar |

Kamera ditutup tanpa menunggu pemantaunya berhenti. Urutan sebaliknya bisa menahan kamera lebih lama.

## Posisi untuk foto

Sesi kamera memakai penyedia posisi sendiri. Posisi biru di Peta tidak dipakai, karena bisa jadi sudah lama.

1. Aliran posisi meminta satu posisi per detik.
2. Jika posisi terakhir berumur 3 detik, satu permintaan tambahan dikirim. HP yang diam bisa berhenti mengirim lewat aliran.
3. Lewat 5 detik, posisi menjadi "Posisi lama" dan tombol kamera terkunci.
4. Saat tombol ditekan, posisi dikunci. Posisi baru selama memotret tidak mengubahnya.

| Keadaan | Tindakan |
|---|---|
| Belum ada, terlalu lama, tanpa akurasi, atau titik 0,0 | Tidak bisa memotret |
| Lokasi perkiraan | Tidak bisa memotret, diarahkan ke pengaturan |
| Akurasi di atas 20 m | Peringatan, tetap bisa memotret |
| Baru dan sah | Bisa memotret |

Batas 5 detik dan 20 m adalah keputusan implementasi sementara. [ADR-015](decisions/ADR-015-ambang-gps.md) belum disetujui.

Posisi dari aplikasi lokasi tiruan belum ditandai.

## Pengolahan gambar

`CanvasPhotoStamper` membuka JPEG dalam ukuran akhir, menegakkannya menurut EXIF, menggambar panel 4 baris, lalu menulis JPEG baru di isolate. Tes memakai gambar buatan berwarna untuk memastikan arah, ukuran, dan tulisan benar, serta foto tidak tercermin.
