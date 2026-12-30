import '../geospatial/measurement/polygon_area.dart';

// Tulisan luas, misalnya "9.598 m²".
String areaText(double squareMeters) =>
    // Satu angka desimal hanya berguna untuk nilai kecil.
    '${numberText(squareMeters, squareMeters < 100 ? 1 : 0)} m²';

// Tulisan luas dalam hektare, misalnya "0,96 ha".
String hectareText(double squareMeters) {
  final hectares = toHectares(squareMeters);
  // Bidang kecil butuh empat angka supaya tidak menjadi nol.
  return '${numberText(hectares, hectares < 0.1 ? 4 : 2)} ha';
}

// Tulisan panjang, misalnya "390,6 m".
String lengthText(double meters) => '${numberText(meters, 1)} m';

// Tulisan satu sudut koordinat dengan enam angka desimal.
String degreeText(double degrees) => degrees.toStringAsFixed(6);

// Menulis angka dengan titik ribuan dan koma desimal.
// Nol di belakang koma dibuang, kecuali jumlah desimalnya harus sama.
String numberText(double value, int decimals, {bool keepsZeros = false}) {
  final parts = value.toStringAsFixed(decimals).split('.');
  final whole = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );
  // Misalnya 400,0 menjadi 400.
  final fraction = parts.length == 1
      ? ''
      : keepsZeros
      ? parts.last
      : parts.last.replaceFirst(RegExp(r'0+$'), '');
  return fraction.isEmpty ? whole : '$whole,$fraction';
}

// Tulisan garis skala, misalnya "50 m" atau "0,5 m".
String barText(double meters) => '${numberText(meters, 2)} m';
