// Asal koordinat sebuah titik foto.
enum PhotoMethod {
  // Koordinat adalah posisi HP saat memotret, bukan posisi benda di foto.
  direct('direct'),
  // Koordinat adalah perkiraan letak benda, dihitung dari arah bidik HP.
  offset('offset');

  // Kode wajib dikirim.
  const PhotoMethod(this.code);

  // Tulisan yang disimpan. Tidak berubah walaupun nama di kode berganti.
  final String code;

  // Mencari cara dari kode yang disimpan. Null jika belum dikenal.
  static PhotoMethod? fromCode(String code) =>
      values.where((method) => method.code == code).firstOrNull;
}
