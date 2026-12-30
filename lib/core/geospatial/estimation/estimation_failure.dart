// Alasan letak objek tidak bisa dihitung.
enum EstimationFailure implements Exception {
  // Tinggi lensa bukan angka atau tidak lebih dari nol.
  invalidHeight,

  // Sudut atau arah bukan angka.
  invalidAngle,

  // Bidikan mendatar atau ke atas, jadi tidak pernah menyentuh tanah.
  notDownward,

  // Bidikan tegak lurus, jadi arah mendatarnya tidak berarti.
  vertical,

  // Letak HP atau objek di luar wilayah zona TM-3 Indonesia.
  outsideArea,
}
