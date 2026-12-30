# Foto Geotag dari posisi HP

Dokumen ini menjelaskan apa yang terjadi dari tombol kamera sampai foto muncul di Peta dan Riwayat. Kamera dan GPS dibahas di [Kamera dan lokasi](camera-and-location.md), berkasnya di [Penyimpanan foto](photo-storage.md), tabelnya di [Database lokal](local-database.md).

**Phase 07, 29 Desember 2026**

| Bagian | Status |
|---|---|
| Foto geotag dari posisi HP, beberapa foto berurutan | **Completed** |
| Penanda di Peta, Riwayat Titik Foto, Detail, ubah nama, hapus | **Completed** |
| Estimasi Objek (offset) | Dibuat di Phase 11 sebagai fitur eksperimental, lihat [Estimasi Objek](offset-geotagging.md). Perilaku foto GPS langsung tidak berubah |
| Foto dokumentasi bidang | **Completed di Phase 09**, lihat [Tempel ke foto dan foto dokumentasi](photo-management-and-association.md) |
| Bidang dari titik foto | **Completed di Phase 08**, lihat [Bidang dari titik foto](photo-polygon-digitization.md) |
| Dari kamera langsung ke Buat Bidang | **Completed**. Tombolnya muncul setelah ada minimal 3 titik foto |
| Laporan, PDF, KMZ, QR | **Completed di Phase 10**, lihat [Laporan](report-generation-and-export.md) |
| Kamera di HP fisik Android dan iPhone | **Pending** |

> Diperbaiki 30 Desember 2026: foto penuh sebelumnya mengecil di pojok layar. Sekarang memenuhi layar, dan ukurannya dijaga tes.

## Apa yang dicatat

Koordinat foto adalah **posisi HP**, bukan posisi benda di dalam foto. Pohon yang difoto dari jarak 20 m tetap dicatat di tempat Anda berdiri.

## Alur

```mermaid
sequenceDiagram
  actor U as Pengguna
  participant P as PhotoCapturePage
  participant C as PhotoCapture
  participant L as GeotagLocation
  participant K as CameraSource
  participant S as PhotoStamper
  participant R as PhotoRepository
  U->>P: tekan tombol kamera
  P->>C: shoot()
  C->>L: lock()
  L-->>C: posisi berumur paling lama 5 detik
  C->>K: capture()
  K-->>C: JPEG sementara
  C->>S: stamp(foto, 4 baris)
  S-->>C: JPEG baru dengan tulisan
  C->>R: save(data, JPEG)
  R-->>C: tersimpan
  C-->>P: hitungan + 1
  C->>K: hapus JPEG sementara
```

```mermaid
stateDiagram-v2
  [*] --> idle
  idle --> capturing: tombol ditekan, posisi sah
  capturing --> idle: kamera gagal
  capturing --> processing: foto didapat
  processing --> saving: tulisan dicetak
  processing --> unsaved: gambar rusak
  saving --> idle: berkas dan data ada, hitungan naik
  saving --> unsaved: penyimpanan gagal
  unsaved --> processing: Coba lagi, foto yang sama
  unsaved --> idle: Buang foto
```

Selama `capturing`, `processing`, dan `saving`, tombol tidak menerima tekanan lain dan layar tidak bisa ditinggalkan.

## Layar dan komponen

| Figma | Layar | Kode |
|---|---|---|
| 03.01 | Pilih letak | `GeotagModeSheet` |
| 03.02, 07.04–07.08 | Kamera dan hitungan | `PhotoCapturePage`, `CaptureReadout`, `ShutterButton` |
| 27.01, 27.03–27.05 | Izin, GPS lemah, mencari | Pesan di dalam `PhotoCapturePage` |
| 02.01, 02.03 | Penanda dan sembunyikan | `PhotoPinLayer`, `MapPage`, `SurveyPanel` |
| 18.01, 18.05 | Riwayat | `HistoryPage`, `PhotoTile` |
| 06.01, 05.04 | Detail dan foto penuh | `PhotoDetailPage`, `PhotoViewPage` |
| 19.01 | Hapus | `ConfirmSheet` |

Perbedaan yang disengaja dari Figma:

| Figma | Kode | Alasan |
|---|---|---|
| Hapus juga file di galeri | Tidak ada | Foto tidak pernah disalin ke galeri |
| Tautan "Tampilkan kembali titik foto" | Tombol mata yang sama | Satu tombol sudah cukup |
| Layar izin terpisah | Pesan di layar kamera | Pengguna tidak kehilangan tempatnya |

## Susunan kode

```text
lib/features/geotag/
├── domain/         PhotoPoint, NewPhoto, DeviceFix, kontrak PhotoRepository
├── data/           StoredPhotoRepository, mapper
└── presentation/   halaman, komponen, provider
lib/core/platform/
├── camera/         CameraSource, satu-satunya pemakai plugin camera
├── photo_image/    PhotoStamper, satu-satunya pemakai paket image
├── photo_storage/  PhotoStorage, berkas foto
└── location/       ditambah watchFixes()
```

Tes arsitektur menolak pemakaian plugin kamera, paket gambar, dan penyimpanan berkas di luar tempat itu. Paket galeri ditolak di mana pun.

## Aturan yang masih sementara

Angka ini adalah **keputusan implementasi sementara**, menunggu persetujuan ADR-011, 015, dan 018.

| Aturan | Nilai | Dasar |
|---|---|---|
| Umur posisi paling lama | 5 detik | Jalan kaki 1,4 m/s × 5 s ≈ 7 m. Plugin iOS juga menolak posisi yang lebih tua dari 5 detik |
| Peringatan akurasi | Di atas 20 m | Hanya peringatan, foto tetap boleh diambil |
| Sisi terpanjang foto | 2560 piksel, JPEG kualitas 90 | Cukup untuk layar dan cetak, hemat memori |
| Sisa berkas dianggap terputus | Setelah 1 hari | ADR-018 |

## Hasil pengujian

Lingkungan: emulator Android API 37 mode debug, kamera **virtual**, lokasi **tiruan**. Angka ini bukan ukuran HP sungguhan.

| Uji | Hasil |
|---|---|
| Database versi 1 berisi satu bidang buatan, lalu diperbarui | Bidang dan 4 sudut utuh, `integrity_check` ok |
| Dua foto di dua posisi | 2 baris, 2 JPEG 960 × 1280, folder sementara kosong |
| Tekan tombol dua kali cepat | Satu foto |
| Tutup paksa, buka tanpa internet | Riwayat, foto, dan penanda tetap ada |
| Hapus satu titik | Baris dan berkas hilang, titik lain tetap |
| Berkas dipindahkan dengan sengaja | "Berkas foto tidak ditemukan", koordinat tetap terbaca |
| Aplikasi ke belakang layar | Kamera ditutup sistem, lalu menyala lagi saat kembali |
| Izin kamera ditolak, lokasi dimatikan | Pesan yang sesuai, pulih saat lokasi menyala |
| Waktu tombol sampai tersimpan | 0,5–1,2 detik, 7 foto |
| Memori sebelum dan sesudah foto berurutan | 404 → 429 MB, turun ke 417 MB setelah kamera ditutup |
| HP diputar mendatar | Foto tersimpan tegak. Pratinjau baru ikut berputar setelah sensor bergerak |

Simulator iOS tidak punya kamera. Yang diuji di sana: pesan "Kamera tidak ditemukan", pembaruan database ke versi 2, serta membaca dan menghapus satu foto **fixture**.

### Yang harus dicek di HP fisik

- [ ] Izin kamera dan lokasi di Android dan iPhone, termasuk "Hanya kali ini"
- [ ] Foto tegak saat HP tegak, miring kiri, dan miring kanan
- [ ] Pratinjau mengikuti arah HP saat mendatar
- [ ] Waktu simpan dan memori dengan kamera beresolusi penuh, 10 foto berurutan
- [ ] Akurasi di tempat terbuka dan di bawah atap
- [ ] Telepon masuk saat kamera terbuka
- [ ] Penyimpanan hampir penuh
- [ ] TalkBack dan VoiceOver

## Penjelasan untuk presentasi

Contoh memakai data buatan.

### Kamera

**1. Bagaimana Flutter memakai kamera?** Dart tidak bisa menyentuh kamera langsung. Plugin `camera` meneruskan perintah ke CameraX di Android dan AVFoundation di iOS.

**2. Apa itu controller?** Objek yang memegang satu kamera: menyalakan, memotret, mematikan. Di sini dibungkus `CameraSession`.

**3. Apa itu preview?** Gambar bergerak dari kamera. Belum ada berkas sampai tombol ditekan.

**4. Mengapa ada lifecycle?** Kamera dipakai bergantian dengan aplikasi lain. Saat aplikasi tersembunyi, `pause()` mematikannya. Saat kembali, `resume()` menyalakannya.

**5. Mengapa izin diminta saat dipakai?** Pengguna memahami alasannya, dan orang yang hanya membuka peta tidak diganggu.

### Posisi

**6. Apa itu GPS?** Penerima yang menghitung posisi dari waktu tempuh sinyal beberapa satelit.

**7. Apa itu fix?** Satu hasil hitung posisi: koordinat, akurasi, dan waktu.

**8. Apa itu akurasi mendatar?** Jari-jari lingkaran dugaan. `± 3 m` berarti posisi sebenarnya diperkirakan dalam radius itu, menurut HP sendiri.

**9. Akurasi atau presisi?** Presisi berarti hasilnya saling berdekatan. Akurasi berarti dekat dengan yang benar. Enam angka desimal tidak membuat posisi lebih akurat.

**10. Mengapa ada dua waktu?** `fixed_at` adalah saat posisi diukur, `captured_at` saat tombol ditekan. Selisihnya ditampilkan di Detail bila terasa.

**11. Mengapa posisi lama ditolak?** Posisi dari satu menit lalu bisa berada di tempat lain. `DeviceFix.isFreshAt` memakai umur yang paling tua antara waktu ukur dan waktu terima.

```dart
DeviceFix? lock() {
  final fix = state.fix;
  final isFresh = fix?.isFreshAt(ref.read(geotagClockProvider)()) ?? false;
  return isFresh && !state.isApproximate ? fix : null;
}
```

**12. Apa itu geotagging langsung?** Foto diberi koordinat HP saat memotret, tanpa perhitungan jarak ke benda.

**13. Posisi HP atau benda?** Posisi HP. Kalimat ini ditulis di layar kamera dan di Detail.

**14. Apa itu WGS84?** Sistem koordinat dunia yang dipakai GPS, dalam derajat lintang dan bujur. Itulah yang disimpan. Angka TM-3 di foto hanya turunan.

### Gambar

**15. Apa itu metadata?** Data tentang foto. Contoh:

| Kolom | Isi |
|---|---|
| `name` | Titik foto 1 |
| `latitude`, `longitude` | −7,7002992, 110,3504982 |
| `accuracy_m` | 3,0 |
| `method` | direct |

**16. Apa itu JPEG?** Format foto yang membuang detail halus supaya berkasnya kecil.

**17. Apa itu EXIF?** Data tersembunyi di dalam JPEG, misalnya arah foto dan koordinat.

**18. EXIF atau tulisan di foto?** EXIF tidak terlihat dan sering dibuang aplikasi lain. Tulisan selalu terlihat, tetapi menutup sebagian gambar. GeoMetric memakai tulisan, dan data lengkapnya ada di database. EXIF tidak ikut disimpan.

**19. Bagaimana tulisan masuk ke piksel?** Foto digambar di kanvas, panel dan huruf digambar di atasnya, lalu hasilnya menjadi gambar baru. Piksel di bawah panel tidak bisa dikembalikan.

**20. Apa itu decoding?** JPEG dibuka menjadi piksel. Foto diperkecil sejak langkah ini dan arah EXIF diterapkan.

**21. Apa itu encoding?** Piksel dimampatkan lagi menjadi JPEG.

**22. Mengapa memori penting?** Satu piksel butuh 4 byte. Foto 4000 × 3000 menjadi 48 MB, sedangkan 2560 × 1920 hanya sekitar 20 MB.

**23. Apa itu isolate?** Pekerja terpisah dengan memori sendiri. Encoding berjalan di sana supaya layar tidak tersendat.

### Berkas dan database

**24. Apa itu berkas sementara?** Hasil kamera sebelum diolah. Dihapus setelah foto tersimpan atau dibuang.

**25. Apa itu folder pribadi aplikasi?** Folder yang tidak bisa dibuka aplikasi lain. Foto tidak muncul di galeri dan hilang saat aplikasi dihapus.

**26. Mengapa hanya nama berkas yang disimpan?** iOS bisa mengganti lokasi folder aplikasi setelah pembaruan. Alamat penuh akan salah, nama berkas tidak.

**27. Berkas atau database?** Gambar besar cocok sebagai berkas. Data yang dicari dan diurutkan cocok di SQLite.

**28. Mengapa SQLite tidak bisa membatalkan berkas?** Transaksi hanya mencakup isi database. Berkas diatur sistem operasi.

**29. Apa itu pembersihan pengganti?** Membatalkan langkah sebelumnya dengan langkah kebalikannya. Jika data gagal ditulis, berkas yang sudah dipindah dihapus.

**30. Apa itu berkas yatim?** Berkas tanpa baris data, misalnya karena aplikasi mati di tengah penyimpanan.

**31. Apa itu rekonsiliasi?** Mencocokkan berkas dengan data. Dijalankan saat penyimpanan foto pertama kali dipakai, lihat [Penyimpanan foto](photo-storage.md#setelah-aplikasi-berhenti-mendadak).

**32. Apa itu migrasi versi 1 ke 2?** Database lama mendapat tabel `photo_points` dan indeksnya, dalam satu transaksi.

**33. Bagaimana data lama terjaga?** Tabel bidang tidak disentuh. Tes membandingkan setiap kolom sebelum dan sesudah, dan pembaruan yang gagal kembali ke versi 1.

**34. Apa itu `PhotoDao`?** Tempat perintah SQL foto, termasuk memberi nomor titik di dalam transaksi.

**35. Apa itu `PhotoRepository`?** Kontrak yang dipakai layar. Hanya ia yang tahu bahwa satu foto terdiri dari berkas dan baris data.

### Tampilan

**36. Apa tugas Riverpod?** Menyimpan keadaan kamera, dan mematikan kamera serta GPS saat layar ditutup.

**37. Bagaimana penanda muncul sendiri?** Query `watch()` mengirim daftar baru setelah penyimpanan, lalu Peta dan Riwayat disusun ulang. Letak peta tidak digeser.

**38. Mengapa thumbnail ringan?** `cacheWidth` membuka foto langsung dalam ukuran kecil, dan hanya baris yang terlihat yang disusun. Penanda peta tidak membuka foto sama sekali.

**39. Bagaimana menghapus dengan aman?** Berkas dipindah ke `trash`, data dihapus, baru berkasnya dibuang. Jika data gagal dihapus, berkas dikembalikan.

**40. Bagaimana ini membantu bidang dari foto?** Setiap titik punya identitas tetap, koordinat asli, dan akurasi. Tahap berikutnya bisa menyalin koordinat itu menjadi sudut bidang.

### Alur lengkap dan contoh pemulihan

Kamera → GPS → Metadata → Pengolahan gambar → Berkas → Repository → SQLite → Riverpod → Peta dan Riwayat.

Misalkan foto kedua gagal karena penyimpanan penuh:

1. Foto pertama sudah punya berkas dan data, jadi tidak tersentuh.
2. Penulisan berkas kedua gagal, dan potongannya dihapus.
3. Hitungan tetap 1. Layar menampilkan "Penyimpanan HP penuh".
4. Pengguna mengosongkan ruang, lalu menekan **Coba lagi**.
5. Foto, posisi, dan identitas yang sama disimpan, sehingga tidak ada titik ganda.
