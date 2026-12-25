// Cara membuat bidang.
enum ParcelMethod {
  // Menandai sudut langsung di peta.
  manual('manual'),
  // Memilih titik foto yang sudah tersimpan.
  photo('photo');

  // Kode wajib dikirim.
  const ParcelMethod(this.code);

  // Tulisan yang disimpan. Tidak berubah walaupun nama di kode berganti.
  final String code;

  // Mencari cara dari kode yang disimpan. Null jika belum dikenal.
  static ParcelMethod? fromCode(String code) =>
      values.where((method) => method.code == code).firstOrNull;
}
