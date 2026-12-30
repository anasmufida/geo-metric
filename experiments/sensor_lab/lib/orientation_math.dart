import 'dart:math';

// Vektor tiga arah.
typedef Vec3 = ({double x, double y, double z});

// Ubahan satuan sudut.
double radians(double degrees) => degrees * pi / 180;
double degrees(double radians) => radians * 180 / pi;

// Membawa sudut ke rentang 0 sampai kurang dari 360.
double normalize(double angle) {
  final wrapped = angle % 360;
  // Angka negatif yang sangat kecil bisa membulat menjadi tepat 360.
  return wrapped == 360 ? 0 : wrapped;
}

// Selisih terpendek dari b ke a, dari -180 sampai kurang dari 180.
double angleGap(double a, double b) => normalize(a - b + 180) - 180;

// Orientasi HP: mengubah sumbu HP menjadi timur, utara, atas.
// Sumbu HP: x ke kanan layar, y ke atas layar, z keluar dari layar.
class Attitude {
  // Panjang quaternion dibuat satu supaya perputarannya murni.
  factory Attitude(double x, double y, double z, double w) {
    final length = sqrt(x * x + y * y + z * z + w * w);
    if (!length.isFinite || length < 0.5) {
      throw const FormatException('quaternion tidak sah');
    }
    return Attitude._(x / length, y / length, z / length, w / length);
  }

  // Core Motion memakai utara, barat, atas. Putar 90 derajat pada sumbu atas.
  factory Attitude.fromNorthWestUp(double x, double y, double z, double w) {
    final half = sqrt(0.5);
    return Attitude(
      half * (x - y),
      half * (x + y),
      half * (z + w),
      half * (w - z),
    );
  }

  const Attitude._(this.x, this.y, this.z, this.w);

  // Tiga komponen putar, lalu komponen nyata.
  final double x;
  final double y;
  final double z;
  final double w;

  // Matriks putar, dibaca per baris: timur, utara, atas.
  List<List<double>> get matrix => [
    [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
    [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
    [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)],
  ];

  // Arah kamera belakang, yaitu kebalikan sumbu z HP.
  Vec3 get cameraAxis {
    final m = matrix;
    return (x: -m[0][2], y: -m[1][2], z: -m[2][2]);
  }
}

// Bidikan ini dianggap terlalu tegak untuk punya arah mendatar.
const _verticalLimit = 0.02;

// Sudut ke bawah dari garis mendatar, dalam derajat.
double depressionOf(Vec3 axis) =>
    degrees(atan2(-axis.z, sqrt(axis.x * axis.x + axis.y * axis.y)));

// Arah bidik searah jarum jam dari utara. Kosong jika hampir tegak.
double? headingOf(Vec3 axis) =>
    sqrt(axis.x * axis.x + axis.y * axis.y) < _verticalLimit
    ? null
    : normalize(degrees(atan2(axis.x, axis.y)));

// Sudut ke bawah hanya dari accelerometer. Hanya berlaku saat HP diam.
// Dipakai sebagai pembanding, tanpa kompas maupun gyroscope.
double? depressionFromForce(Vec3 force) {
  final length = sqrt(
    force.x * force.x + force.y * force.y + force.z * force.z,
  );
  if (!length.isFinite || length == 0) return null;
  return degrees(asin((force.z / length).clamp(-1.0, 1.0)));
}

// Jarak mendatar di tanah datar. Kosong jika bidikan tidak menuju tanah.
double? groundDistance({required double height, required double depression}) {
  if (!(height > 0) || !(depression > 0) || !(depression < 90)) return null;
  return height / tan(radians(depression));
}

// Sudut dari utara sebenarnya ke utara grid. Positif di timur meridian tengah
// pada belahan utara. Rumus bola, cukup untuk alat uji ini.
double convergence({
  required double latitude,
  required double longitude,
  required double centralMeridian,
}) => degrees(
  atan(tan(radians(longitude - centralMeridian)) * sin(radians(latitude))),
);

// Meridian tengah zona TM-3 yang memuat bujur ini.
double centralMeridian(double longitude) =>
    93 + 3 * ((longitude - 93) / 3).floorToDouble() + 1.5;

// Rata-rata dan sebaran sudut melingkar, dalam derajat.
({double mean, double deviation}) circular(List<double> angles) {
  var east = 0.0;
  var north = 0.0;
  for (final angle in angles) {
    east += sin(radians(angle));
    north += cos(radians(angle));
  }
  final length = min(1.0, sqrt(east * east + north * north) / angles.length);
  return (
    mean: normalize(degrees(atan2(east, north))),
    deviation: degrees(sqrt(-2 * log(length))),
  );
}
