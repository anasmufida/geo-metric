import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/offset_policy.dart';

// Batas Estimasi Objek yang berlaku. Bisa diganti di satu tempat ini.
final offsetPolicyProvider = Provider<OffsetPolicy>(
  (ref) => const OffsetPolicy(),
);

// Tinggi lensa. Diingat selama aplikasi terbuka, tidak disimpan ke berkas.
final lensHeightProvider = NotifierProvider<LensHeight, LensHeightState>(
  LensHeight.new,
);

// Tinggi lensa beserta tanda sudah diperiksa pengguna.
typedef LensHeightState = ({double meters, bool isChecked});

// Pemilik tinggi lensa dari tanah.
class LensHeight extends Notifier<LensHeightState> {
  // Nilai awal, setinggi dada orang dewasa. Wajib diperiksa pengguna.
  static const initial = 1.5;

  // Perubahan setiap tombol tambah atau kurang ditekan, dalam meter.
  static const step = 0.1;

  // Mulai dari nilai awal yang belum diperiksa.
  @override
  LensHeightState build() => (meters: initial, isChecked: false);

  // Mengganti tinggi. Nilai yang tidak masuk akal ditolak.
  bool set(double meters) {
    if (!ref.read(offsetPolicyProvider).acceptsHeight(meters)) return false;
    state = (meters: meters, isChecked: true);
    return true;
  }

  // Menambah atau mengurangi satu langkah, dibulatkan ke sentimeter.
  void adjust(double change) =>
      set(((state.meters + change) * 100).roundToDouble() / 100);

  // Menyatakan nilai yang tampil sudah benar.
  void confirm() => state = (meters: state.meters, isChecked: true);
}
