// Nama berkas ekspor tanpa akhiran, misalnya "Kebun Sleman 2026-12-30".
String exportFileName(String parcelName, DateTime generatedAt) {
  final local = generatedAt.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${_safeName(parcelName)} '
      '${local.year}-${two(local.month)}-${two(local.day)}';
}

// Panjang nama terbanyak. Huruf terbesar memakai 4 bita, dan batas sistem
// berkas 255 bita, jadi masih ada ruang untuk tanggal dan akhiran.
const _maxLength = 50;

// Membuang huruf yang ditolak Android, iOS, atau Windows.
String _safeName(String name) {
  final cleaned = name
      // Pemisah folder, tanda khusus, dan huruf kendali yang tidak terlihat.
      .replaceAll(
        RegExp(r'[\\/:*?"<>|\u0000-\u001f\u007f\u200b-\u200f\u2028-\u202e]'),
        ' ',
      )
      .replaceAll(RegExp(r'\s+'), ' ');
  final short = String.fromCharCodes(cleaned.trim().runes.take(_maxLength));
  // Titik di awal menyembunyikan berkas, titik di akhir ditolak Windows.
  final trimmed = short.replaceAll(RegExp(r'^[. ]+|[. ]+$'), '');
  return trimmed.isEmpty ? 'Bidang' : trimmed;
}
