import '../../core/platform/location/location_text.dart';
import '../../core/text/measure_text.dart';
import '../geotag/domain/models/photo_method.dart';
import '../parcel/domain/models/vertex_source.dart';
import '../parcel/presentation/parcel_text.dart';
import 'domain/location_link.dart';
import 'domain/models/report_failure.dart';
import 'domain/models/report_photo.dart';
import 'domain/models/report_snapshot.dart';

// Tulisan yang sama untuk pratinjau di layar, PDF, dan KMZ.

// Peringatan utama di setiap laporan.
const disclaimerText = 'Estimasi HP · Bukan bukti legal batas tanah.';

// Penjelasan batas kemampuan laporan.
const technicalNotes = [
  (
    title: 'Koordinat dan panjang sisi',
    text:
        'Lintang dan bujur memakai WGS84. Luas, keliling, dan sisi dihitung '
        'dari koordinat TM-3 dalam meter. WGS84 dan DGN95 dianggap sama, '
        'jadi selisih keduanya tidak dikoreksi.',
  ),
  (
    title: 'Ketelitian GPS perangkat',
    text:
        'Akurasi dicatat HP saat memotret dan berlaku untuk letak HP, bukan '
        'patok tanah. Titik yang ditandai di peta tidak punya akurasi GPS.',
  ),
  (
    title: 'Estimasi objek',
    text:
        'Titik berlabel Estimasi dihitung dari posisi HP, tinggi HP, sudut, '
        'dan arah kompas dengan anggapan tanah datar. Ketelitiannya belum '
        'diuji di lapangan.',
  ),
  (
    title: 'Titik pusat dan kode QR',
    text:
        'Titik pusat adalah titik berat luas. Jika titik itu jatuh di luar '
        'bidang, kode QR memakai titik lain yang pasti di dalam bidang. '
        'Keduanya bukan petunjuk jalan masuk.',
  ),
  (
    title: 'Batas bidang di aplikasi peta lain',
    text:
        'Batas lengkap disimpan di berkas KMZ, bukan di kode QR, karena '
        'bidang dengan banyak titik tidak muat di satu kode.',
  ),
  (
    title: 'Pengukuran resmi',
    text:
        'Laporan ini tidak menggantikan pengukuran petugas atau sertifikat '
        'tanah.',
  ),
];

// Sistem koordinat bidang, misalnya "TM-3 49.1 · EPSG:23835".
String gridText(ReportSnapshot report) {
  final zone = report.measurement.zone;
  return 'TM-3 ${zone.code} · EPSG:${zone.epsg}';
}

// Meter dengan dua angka desimal, supaya kolom tabel rata.
String metersText(double meters) => numberText(meters, 2, keepsZeros: true);

// Lintang atau bujur dengan ketelitian yang sama dengan tautan peta.
String exactDegreeText(double degrees) => degrees.toStringAsFixed(linkDecimals);

// Asal letak satu sudut.
String sourceText(VertexSource source) => switch (source) {
  ManualSource() => 'Manual',
  PhotoSource(isEstimate: true, isDeleted: true) => 'Estimasi, foto dihapus',
  PhotoSource(isEstimate: true) => 'Estimasi',
  PhotoSource(isDeleted: true) => 'Foto dihapus',
  PhotoSource() => 'Foto',
};

// Akurasi yang disalin saat sudut dibuat. Tidak pernah ditulis nol
// saat tidak diketahui.
String sourceAccuracyText(VertexSource source) => switch (source) {
  ManualSource() => 'Manual',
  // Akurasi GPS milik HP, bukan milik titik objek ini.
  PhotoSource(isEstimate: true) => 'Tidak diukur',
  PhotoSource(:final accuracy?) => accuracyText(accuracy),
  PhotoSource() => 'Tidak diketahui',
};

// Ringkasan akurasi semua sudut.
String meanAccuracyText(ReportSnapshot report) {
  // Titik estimasi tidak ikut, karena akurasi GPS-nya milik HP.
  final photos = report.directSources.length;
  if (photos == 0) return 'Tanpa akurasi GPS';
  final mean = report.meanAccuracy;
  final value = mean == null
      ? 'Akurasi GPS tidak lengkap'
      : 'GPS rata-rata ${accuracyText(mean)}';
  // Rata-rata hanya mewakili sudut yang berasal dari foto.
  return photos == report.vertices.length ? value : '$value ($photos titik)';
}

// Keterangan mutu letak satu foto dokumentasi.
String photoAccuracyText(ReportPhoto photo) => switch (photo.method) {
  PhotoMethod.direct => accuracyText(photo.accuracy),
  PhotoMethod.offset => 'Estimasi objek',
};

// Nama titik yang dibuka oleh kode QR.
String navigationText(ReportSnapshot report) => report.center.isCentroidInside
    ? 'Titik pusat bidang'
    : 'Titik di dalam bidang';

// Banyaknya foto dokumentasi.
String photoCountText(ReportSnapshot report) => report.photos.isEmpty
    ? 'Tanpa foto dokumentasi'
    : '${report.photos.length} foto dokumentasi';

// Keterangan foto yang gambarnya tidak bisa ditampilkan. Null jika bisa.
String? photoProblemText(ReportPhotoState state) => switch (state) {
  ReportPhotoState.available => null,
  ReportPhotoState.missing => 'Berkas foto tidak ada',
  ReportPhotoState.unreadable => 'Berkas foto tidak bisa dibaca',
};

// Hal yang perlu diketahui pembaca laporan.
String warningText(ReportWarning warning) => switch (warning) {
  ReportWarning.centroidOutside =>
    'Titik pusat berada di luar batas bidang. '
        'Kode QR membuka titik lain di dalam bidang.',
  ReportWarning.sourceDeleted =>
    'Ada foto asal titik yang sudah dihapus. Letak titiknya tidak berubah.',
  ReportWarning.accuracyUnknown =>
    'Akurasi sebagian titik foto tidak diketahui.',
  ReportWarning.estimateUsed =>
    'Ada titik batas yang letaknya estimasi objek, bukan hasil GPS.',
  ReportWarning.photoUnavailable =>
    'Ada foto dokumentasi yang gambarnya tidak bisa ditampilkan.',
};

// Cara bidang dibuat.
String reportMethodText(ReportSnapshot report) => methodText(report.method);

// Pesan kegagalan beserta langkah berikutnya.
String reportFailureText(ReportFailure failure) => switch (failure) {
  ReportFailure.notFound => 'Bidang ini sudah tidak ada.',
  ReportFailure.invalidGeometry => 'Batas bidang ini tidak bisa diukur.',
  ReportFailure.unsupportedVersion =>
    'Bidang ini diukur dengan versi rumus lain, '
        'jadi laporannya belum bisa dibuat.',
  ReportFailure.measurementMismatch =>
    'Ukuran tersimpan tidak cocok dengan batasnya. Data tidak diubah.',
  ReportFailure.unreadable =>
    'Penyimpanan aplikasi tidak bisa dibuka. Coba lagi.',
  ReportFailure.generationFailed => 'Berkas laporan gagal disusun. Coba lagi.',
  ReportFailure.storageFull =>
    'Penyimpanan HP penuh. Kosongkan ruang, lalu coba lagi.',
  ReportFailure.storageUnavailable =>
    'Berkas laporan tidak bisa ditulis. Coba lagi.',
};
