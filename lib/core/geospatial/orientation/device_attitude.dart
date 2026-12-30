import 'dart:math';

// Vektor tiga arah: timur, utara, atas.
typedef Vector3 = ({double east, double north, double up});

// Orientasi HP sebagai quaternion satuan.
// Mengubah sumbu HP menjadi timur, utara magnetik, dan atas.
// Sumbu HP: x ke kanan layar, y ke atas layar, z keluar dari layar.
class DeviceAttitude {
  // Dibuat lewat tryParse, supaya angkanya pasti sah.
  const DeviceAttitude._(this.x, this.y, this.z, this.w);

  // Kelonggaran panjang quaternion. Nilai yang benar selalu satu.
  static const _lengthTolerance = 0.1;

  // Memeriksa angka dari HP. Null jika bukan perputaran yang sah,
  // misalnya semua isinya nol pada HP tanpa kompas.
  static DeviceAttitude? tryParse(double x, double y, double z, double w) {
    final length = sqrt(x * x + y * y + z * z + w * w);
    // NaN dan tak terhingga juga gagal di perbandingan ini.
    if (!((length - 1).abs() <= _lengthTolerance)) return null;
    // Sisa pembulatan sensor dibuang supaya perputarannya murni.
    return DeviceAttitude._(x / length, y / length, z / length, w / length);
  }

  // Membaca orientasi iOS, yang memakai utara, barat, dan atas.
  // Kerangkanya diputar 90 derajat pada sumbu atas.
  static DeviceAttitude? tryParseNorthWestUp(
    double x,
    double y,
    double z,
    double w,
  ) {
    final half = sqrt(0.5);
    return tryParse(
      half * (x - y),
      half * (x + y),
      half * (z + w),
      half * (w - z),
    );
  }

  // Tiga komponen putar, lalu komponen nyata.
  final double x;
  final double y;
  final double z;
  final double w;

  // Arah kamera belakang, yaitu kebalikan sumbu z HP.
  // Isinya kolom ketiga matriks putar dengan tanda dibalik.
  Vector3 get cameraAxis => (
    east: -2 * (x * z + y * w),
    north: -2 * (y * z - x * w),
    up: -(1 - 2 * (x * x + y * y)),
  );
}
