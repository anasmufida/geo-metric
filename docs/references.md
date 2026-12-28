# Daftar pustaka

Semua rujukan dibuka pada 27 Desember 2026. Dokumen lain menyebutnya dengan kode **[P-xx]**.

## Cara membaca kolom Status

| Status | Arti |
|---|---|
| **Terbaca** | Isi halaman atau dokumennya dibaca, dan klaim yang dikutip ada di sana |
| **Sebagian** | Hanya abstrak, cuplikan, atau ringkasan mesin yang terbaca |
| **Pending Validation** | Belum dapat dibuka. Jangan dikutip sebagai bukti sebelum dibaca sendiri |

## Koordinat, datum, dan proyeksi

| Kode | Rujukan | Dipakai untuk | Status |
|---|---|---|---|
| P-01 | Peraturan Menteri Negara Agraria/Kepala BPN No. 3 Tahun 1997 tentang Ketentuan Pelaksanaan PP No. 24 Tahun 1997 tentang Pendaftaran Tanah, Pasal 3. [Halaman JDIH](https://jdih.atrbpn.go.id/peraturan/detail/94/peraturan-menteri-negara-agraria-kepala-badan-pertanahan-nasional-nomor-3-tahun-1997), [salinan yang dibaca](https://hukumexpert.com/wp-content/uploads/2021/04/peraturan-menteri-negara-agraria-kepala-bpn-nomor-3-tahun-1997-ttg-ketentuan-pelaksanaan-peraturan-pemerintah-nomor-24-tahun-1997-ttg-pendaftaran-tanah.pdf) | Definisi resmi TM-3 | Terbaca. Teks pasal dari salinan non-JDIH. JDIH mencatat peraturan berlaku dan sudah beberapa kali diubah. Isi perubahan terhadap Pasal 3 belum diperiksa |
| P-02 | EPSG:23835, DGN95 / Indonesia TM-3 zone 49.1. [epsg.io](https://epsg.io/23835) | Parameter zona contoh | Terbaca |
| P-03 | EPSG:23830 dan EPSG:23845. [46.2](https://epsg.io/23830), [54.1](https://epsg.io/23845) | Zona ujung barat dan timur | Terbaca |
| P-04 | EPSG:15912, DGN95 to WGS 84 (1). [epsg.io](https://epsg.io/15912) | Transformasi nol, ketelitian 1 m | Terbaca |
| P-05 | EPSG:9470, SRGI2013. [epsg.io](https://epsg.io/9470) | SRGI2013 menggantikan DGN95 | Terbaca |
| P-06 | Peraturan BIG No. 13 Tahun 2021 tentang Sistem Referensi Geospasial Indonesia, Pasal 1 dan 2. [PDF](https://peraturan.bpk.go.id/Download/211445/Peraturan%20BIG%20Nomor%2013%20Tahun%202021.pdf) | Definisi dan kewajiban SRGI2013 | Terbaca. Status perubahan setelah 2021 belum diperiksa |
| P-07 | PROJ, Transverse Mercator. [Dokumentasi](https://proj.org/en/stable/operations/projections/tmerc.html) | Algoritma proyeksi dan ketelitiannya | Terbaca |
| P-08 | Karney, C. F. F. (2011). Transverse Mercator with an accuracy of a few nanometers. *Journal of Geodesy* 85(8), 475–485. [arXiv:1002.1417](https://arxiv.org/abs/1002.1417) | Ketelitian deret Krüger | Sebagian, abstrak. Koefisien di kode diperiksa lewat hasilnya terhadap PROJ, bukan dengan membaca ulang makalah |
| P-68 | IOGP, EPSG Geodetic Parameter Dataset v12.029, 2 Oktober 2025. Dibaca dari basis data yang dibawa PROJ 9.8.1 pada 29 Desember 2026. [epsg.org](https://epsg.org) | Ke-16 zona TM-3, wilayah pakai, ketelitian transformasi datum | Terbaca lewat pyproj 3.8.0. Halaman epsg.org menolak akses otomatis |
| P-69 | Peraturan Menteri ATR/Kepala BPN No. 16 Tahun 2021, perubahan ketiga PMNA/KBPN 3/1997. [JDIH](https://jdih.atrbpn.go.id/peraturan/detail/1022/peraturan-menteri-agraria-dan-tata-ruang-kepala-badan-pertanahan-nasional-nomor-16-tahun-2021-tentang-perubahan-ketiga-atas-peraturan-menteri-negara-agraria-kepala) | Pasal 3 tentang TM-3 tidak termasuk yang diubah | Terbaca 29 Desember 2026, teks PDF resmi. Perubahan pertama dan kedua belum diperiksa |
| P-09 | Snyder, J. P. (1987). *Map Projections: A Working Manual*. USGS Professional Paper 1395. doi:10.3133/pp1395 | Buku dasar proyeksi | Pending Validation, situs USGS menolak akses otomatis |

## GPS dan sensor

| Kode | Rujukan | Dipakai untuk | Status |
|---|---|---|---|
| P-10 | Android Developers, `Location`. [Referensi](https://developer.android.com/reference/android/location/Location) | Arti `accuracy` 68%, waktu, lokasi tiruan | Terbaca |
| P-11 | Android Developers, izin lokasi. [Panduan](https://developer.android.com/develop/sensors-and-location/location/permissions) | Lokasi presisi dan perkiraan | Terbaca |
| P-12 | GPS.gov, GPS Accuracy. [Arsip](https://archive.gps.gov/systems/gps/performance/accuracy/) | Ponsel sekitar 4,9 m di langit terbuka | Terbaca. Halaman arsip, tidak diperbarui lagi |
| P-13 | Zandbergen, P. A., & Barbeau, S. J. (2011). Positional Accuracy of Assisted GPS Data from High-Sensitivity GPS-enabled Mobile Phones. *The Journal of Navigation* 64(3), 381–399. [doi:10.1017/S0373463311000051](https://doi.org/10.1017/S0373463311000051) | Median galat horizontal 5,0–8,5 m | Sebagian, abstrak. Ponsel generasi 2011 |
| P-14 | Elias, M., & Maas, H.-G. (2020). Investigation on multi-sensor fusion strategies for improved orientation determination in mobile phone imaging applications. *ISPRS Annals* V-1-2020, 181. [PDF](https://isprs-annals.copernicus.org/articles/V-1-2020/181/2020/isprs-annals-V-1-2020-181-2020.pdf) | Ketelitian azimut, pitch, dan roll ponsel | Terbaca: abstrak, pendahuluan, kesimpulan |
| P-15 | Android Open Source Project, Sensor types. [Dokumentasi](https://source.android.com/docs/core/interaction/sensors/sensor-types) | Rotation vector dan kerangka timur-utara-atas | Terbaca |
| P-16 | Android Developers, `GeomagneticField`. [Referensi](https://developer.android.com/reference/android/hardware/GeomagneticField) | Deklinasi magnetik, WMM-2025 | Terbaca |
| P-17 | Android Developers, Position sensors. [Panduan](https://developer.android.com/develop/sensors-and-location/sensors/sensors_position) | Azimut terhadap utara magnetik | Terbaca |
| P-18 | Novakova, L., & Pavlis, T. (2017). Assessment of the precision of smart phones and tablets for measurement of planar orientations: A case study. *Journal of Structural Geology* 97, 93–103 | Pembanding kompas ponsel | Pending Validation, hanya data bibliografi |

## Geometri komputasi

| Kode | Rujukan | Dipakai untuk | Status |
|---|---|---|---|
| P-20 | Braden, B. (1986). The Surveyor's Area Formula. *The College Mathematics Journal* 17(4), 326–337. doi:10.2307/2686282 | Rumus Shoelace | Sebagian, dirujuk oleh P-21 |
| P-21 | Wikipedia, [Shoelace formula](https://en.wikipedia.org/wiki/Shoelace_formula) dan [Centroid](https://en.wikipedia.org/wiki/Centroid#Of_a_polygon) | Rumus luas dan pusat | Terbaca. Sumber sekunder |
| P-22 | Franklin, W. R. PNPOLY, Point Inclusion in Polygon Test. [Halaman](https://wrfranklin.org/Research/Short_Notes/pnpoly.html) | Ray casting dan perilaku di batas | Terbaca |
| P-23 | Shewchuk, J. R. Fast Robust Predicates for Computational Geometry. [Halaman](https://www.cs.cmu.edu/~quake/robust.html) | Uji orientasi dan galat pembulatan | Terbaca |
| P-24 | PostGIS, [ST_Centroid](https://postgis.net/docs/ST_Centroid.html), [ST_PointOnSurface](https://postgis.net/docs/ST_PointOnSurface.html), [ST_IsValid](https://postgis.net/docs/ST_IsValid.html) | Pembanding istilah dan definisi | Terbaca |

## Peta dasar dan format berkas

| Kode | Rujukan | Dipakai untuk | Status |
|---|---|---|---|
| P-30 | OSM Foundation, [Tile Usage Policy](https://operations.osmfoundation.org/policies/tiles/) | Syarat tile publik OSM | Terbaca |
| P-31 | OSM Foundation, [Attribution Guidelines](https://osmfoundation.org/wiki/Licence/Attribution_Guidelines) | Atribusi di layar dan cetak | Terbaca |
| P-60 | Esri, [Security and authentication](https://developers.arcgis.com/documentation/security-and-authentication/) | Kewajiban akun ArcGIS | Terbaca |
| P-61 | Esri, [Esri Leaflet](https://github.com/Esri/esri-leaflet) | Kewajiban kunci dan atribusi, pola alamat World Imagery | Terbaca |
| P-62 | Esri, [Web Site and Service Terms of Use](https://www.esri.com/en-us/legal/terms/web-site-service) | Pemakaian nonkomersial dan batasan akses | Terbaca |
| P-63 | Esri, [ArcGIS Location Platform Agreement](https://www.esri.com/content/dam/esrisites/en-us/media/legal/platform/platform-legal.pdf), revisi 21 November 2025 | Hak pakai, atribusi, cache, hasil statis | Terbaca |
| P-64 | Esri, [Harga ArcGIS Location Platform](https://location.arcgis.com/pricing/) | Kuota dan biaya tile | Terbaca. Periode kuota tidak tertulis jelas |
| P-65 | Esri, [Basemap Styles service](https://developers.arcgis.com/documentation/mapping-and-location-services/mapping/basemaps/introduction-basemap-styles-service/) | Layanan peta dasar yang dianjurkan dan hak kunci | Terbaca |
| P-66 | Esri, [Create an API key](https://developers.arcgis.com/documentation/security-and-authentication/api-key-authentication/tutorials/create-an-api-key/online/) | Langkah membuat kunci | Terbaca |
| P-67 | Baseflow, [geolocator](https://pub.dev/packages/geolocator) 14.2.0 dan `geolocator_android` 5.3.1 | Izin, layanan lokasi, `forceLocationManager`, `hasAccuracy` | Terbaca, termasuk kode sumbernya |
| P-32 | Esri, World Imagery. [Data item](https://www.arcgis.com/sharing/rest/content/items/10df2279f9684e4a9f6a7f08febac2a9?f=json) | Lisensi dan teks atribusi | Terbaca. Dokumen perjanjiannya belum |
| P-33 | Esri, [World Imagery, Data Appliance](https://doc.arcgis.com/en/data-appliance/latest/imagery-elevation/world-imagery.htm) | Resolusi citra | Terbaca. Membahas produk Data Appliance |
| P-34 | Esri, [Esri and data attribution](https://developers.arcgis.com/documentation/esri-and-data-attribution/) | Teks "Powered by Esri" | Sebagian, cuplikan pencarian. Halaman kosong saat dibuka |
| P-35 | Google, [KMZ Files](https://developers.google.com/kml/documentation/kmzarchives) | Struktur KMZ | Terbaca |
| P-36 | Google, [KML Reference](https://developers.google.com/kml/documentation/kmlreference) | Urutan koordinat dan LinearRing | Sebagian, ringkasan mesin |
| P-37 | OGC 12-007r2, [KML 2.3](https://docs.ogc.org/is/12-007r2/12-007r2.html) | Standar resmi KML | Pending Validation, situs tidak menjawab. Hanya cuplikan pencarian yang terbaca |
| P-38 | [RFC 7946](https://www.rfc-editor.org/rfc/rfc7946), The GeoJSON Format | Cincin tertutup dan makna jumlah desimal | Terbaca |
| P-39 | Wikipedia, [Well-known text](https://en.wikipedia.org/wiki/Well-known_text_representation_of_geometry) | Sintaks WKT | Terbaca. Sumber sekunder |
| P-40 | Google, [Maps URLs](https://developers.google.com/maps/documentation/urls/get-started) | Isi QR pertama | Terbaca |
| P-41 | Thonky, [QR character capacities](https://www.thonky.com/qr-code-tutorial/character-capacities) | Kapasitas QR | Sebagian, cuplikan. ISO/IEC 18004 tidak dibaca |
| P-42 | AppBrain, [Geotag and Measure (TM3)](https://www.appbrain.com/app/geotag-and-measure-tm3/com.rizamulyadi.geotagandmeasuretm3) | Kaitan QR dengan Kimar PDF Maps | Sebagian, cuplikan pencarian. Halaman menolak akses |

## Perangkat lunak

| Kode | Rujukan | Dipakai untuk | Status |
|---|---|---|---|
| P-50 | Flutter, [Guide to app architecture](https://docs.flutter.dev/app-architecture/guide) dan [Recommendations](https://docs.flutter.dev/app-architecture/recommendations) | Lapisan, view model, repository | Sebagian, ringkasan mesin |
| P-51 | Fowler, M. (ed.), [Repository](https://martinfowler.com/eaaCatalog/repository.html), oleh Hieatt dan Mee. *Patterns of Enterprise Application Architecture* | Definisi repository | Terbaca, halaman katalog |
| P-52 | SQLite, [Foreign Key Support](https://www.sqlite.org/foreignkeys.html) | `PRAGMA foreign_keys`, SET NULL | Terbaca |
| P-53 | SQLite, [Atomic Commit](https://www.sqlite.org/atomiccommit.html) | Makna transaksi | Terbaca |
| P-68 | Drift, [dokumentasi](https://drift.simonbinder.eu/) | Berkas `.drift`, transaksi, query reaktif, tes, migrasi | Sebagian, halaman yang dipakai saja |
| P-54 | Android Developers, [Shared media](https://developer.android.com/training/data-storage/shared/media) | Galeri, penghapusan, EXIF lokasi | Terbaca |
| P-55 | Google, [Ukuran target sentuh](https://support.google.com/accessibility/android/answer/7101858) | Minimal 48 dp | Terbaca |
| P-56 | [pub.dev](https://pub.dev) | Versi, lisensi, syarat SDK paket | Terbaca saat analisis pertama |

## Aturan mengutip di laporan tugas

1. Kutip sumber primer. Wikipedia dan Thonky berguna untuk belajar, tetapi cari buku atau makalahnya untuk daftar pustaka akhir.
2. Buka sendiri rujukan **Sebagian** dan **Pending Validation** sebelum mengutipnya.
3. Tulis tanggal akses untuk halaman web.
