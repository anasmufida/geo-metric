import 'package:flutter/widgets.dart';

// Logo di tengah splash.
class SplashLogo extends StatelessWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const SplashLogo({super.key});

  // Berkas logo. Flutter memilih versi yang cocok dengan kerapatan layar.
  static const image = AssetImage('assets/logo/geometric-mark.png');

  // Menyusun tampilan logo.
  @override
  Widget build(BuildContext context) {
    // Ukuran 192 x 192, sama dengan logo di splash native.
    return const Image(image: image, width: 192, height: 192);
  }
}
