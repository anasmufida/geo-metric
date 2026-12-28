import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Menggambar satu ikon SVG dari daftar AppIcons.
class AppIcon extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const AppIcon({
    super.key,
    required this.icon,
    this.size,
    this.color,
    this.semanticLabel,
  });

  // Lokasi berkas ikon, diambil dari AppIcons.
  final String icon;

  // Panjang sisi ikon. Jika kosong, mengikuti tema.
  final double? size;

  // Warna ikon. Jika kosong, mengikuti tema.
  final Color? color;

  // Teks untuk pembaca layar. Jika kosong, ikon dianggap hiasan.
  final String? semanticLabel;

  // Menyusun tampilan ikon.
  @override
  Widget build(BuildContext context) {
    // Ambil ukuran dan warna ikon yang berlaku di sekitar widget ini.
    final theme = IconTheme.of(context);
    // Pakai ukuran yang dikirim, atau ukuran dari tema.
    final side = size ?? theme.size;
    // Gambar SVG dari aset lokal.
    return SvgPicture.asset(
      // Berkas yang digambar.
      icon,
      // Lebar ikon.
      width: side,
      // Tinggi ikon sama dengan lebarnya.
      height: side,
      // Ganti warna tanpa mengubah bagian yang setengah transparan.
      colorFilter: ColorFilter.mode(color ?? theme.color!, BlendMode.srcIn),
      // Teks yang dibacakan pembaca layar.
      semanticsLabel: semanticLabel,
      // Lewati ikon hiasan agar tidak dibacakan.
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
