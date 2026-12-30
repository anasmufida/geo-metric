import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../icons/app_icon.dart';

// Kolom isian berbentuk kapsul dengan label di sebelah kiri isi.
class AppTextField extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.focusNode,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.autocorrect = true,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
  });

  // Penyimpan isi kolom. Dibuat dan dibuang oleh halaman pemakai.
  final TextEditingController controller;

  // Nama kolom, selalu terlihat walau kolom sudah diisi.
  final String label;

  // Ikon di kiri label, diambil dari AppIcons.
  final String icon;

  // Pengatur fokus. Jika kosong, Flutter membuat dan membuangnya sendiri.
  final FocusNode? focusNode;

  // Contoh isian saat kolom kosong.
  final String? hint;

  // Pesan kesalahan. Pemeriksaannya dilakukan oleh halaman pemakai.
  final String? errorText;

  // Jika false, kolom berwarna abu dan tidak bisa dipilih.
  final bool enabled;

  // Jika true, isi bisa disalin tetapi tidak bisa diubah.
  final bool readOnly;

  // Jika false, keyboard tidak mengganti kata yang diketik.
  final bool autocorrect;

  // Jenis keyboard, misalnya angka.
  final TextInputType? keyboardType;

  // Tombol di pojok keyboard, misalnya Selesai.
  final TextInputAction? textInputAction;

  // Penyaring huruf yang boleh diketik.
  final List<TextInputFormatter>? inputFormatters;

  // Dipanggil setiap isi berubah.
  final ValueChanged<String>? onChanged;

  // Dipanggil saat tombol di pojok keyboard ditekan.
  final ValueChanged<String>? onSubmitted;

  // Menyusun tampilan kolom.
  @override
  Widget build(BuildContext context) {
    // Ambil gaya tulisan isi kolom dari tema.
    final style = Theme.of(context).textTheme.bodyLarge!;
    // Gaya tulisan pudar yang lebih tipis.
    final quiet = style.copyWith(
      color: AppColors.muted,
      fontWeight: FontWeight.w400,
    );
    // Baca lebar yang tersedia untuk menentukan letak label.
    return LayoutBuilder(
      builder: (context, constraints) {
        // Ukur label dan contoh isian.
        final labelWidth = _textWidth(context, label, style);
        final hintWidth = _textWidth(context, hint ?? '', style);
        // Label di samping isi memakai paling banyak 40% lebar kolom, dan
        // contoh isian harus tetap terbaca utuh.
        final fitsInside =
            labelWidth <= constraints.maxWidth * 0.4 &&
            labelWidth + hintWidth + _spaceAround <= constraints.maxWidth;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          // Jarak label ke kolom di bawahnya.
          spacing: AppSpacing.s8,
          children: [
            // Label yang tidak muat pindah ke atas kolom.
            if (!fitsInside)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                child: ExcludeSemantics(
                  child: Text(label, style: enabled ? style : quiet),
                ),
              ),
            Semantics(
              // Kunci agar fokus tidak hilang saat label berpindah.
              key: const ValueKey('field'),
              // Nama kolom untuk pembaca layar.
              label: label,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                enabled: enabled,
                readOnly: readOnly,
                autocorrect: autocorrect,
                keyboardType: keyboardType,
                textInputAction: textInputAction,
                inputFormatters: inputFormatters,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                // Isi kolom nonaktif ikut pudar.
                style: enabled ? style : quiet,
                // Latar, garis tepi, dan gaya pesan diambil dari tema.
                decoration: InputDecoration(
                  hintText: hint,
                  errorText: errorText,
                  // Pesan panjang boleh turun baris.
                  errorMaxLines: 3,
                  // Buang ukuran terkecil bawaan untuk ikon.
                  prefixIconConstraints: const BoxConstraints(),
                  prefixIcon: Padding(
                    // Flutter menambah jarak 4 lagi sebelum isi kolom.
                    padding: const EdgeInsetsDirectional.only(
                      start: AppSpacing.s16,
                      end: AppSpacing.s4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      // Jarak ikon ke label.
                      spacing: AppSpacing.s8,
                      children: [
                        // Ikon hanya hiasan.
                        AppIcon(
                          icon: icon,
                          size: AppSizes.iconSmall,
                          color: AppColors.ink,
                        ),
                        // Label di samping isi.
                        if (fitsInside) _insideLabel(style, quiet),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Ruang selain tulisan: tepi kiri, ikon, dua jarak, tepi kanan, dan kursor.
  static const _spaceAround =
      AppSpacing.s16 + AppSizes.iconSmall + AppSpacing.s8 * 2 + AppSpacing.s16;

  // Label yang menonjol hanya saat kolom masih kosong.
  Widget _insideLabel(TextStyle style, TextStyle quiet) {
    // Perbarui label setiap isi kolom berubah.
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => ExcludeSemantics(
        child: Text(
          label,
          maxLines: 1,
          style: value.text.isEmpty && enabled ? style : quiet,
        ),
      ),
    );
  }

  // Mengukur lebar tulisan dengan pengaturan huruf dari HP.
  double _textWidth(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        // HP bisa meminta semua tulisan ditebalkan.
        style: MediaQuery.boldTextOf(context)
            ? style.copyWith(fontWeight: FontWeight.bold)
            : style,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    // Alat ukur dibuat di sini, jadi dibuang di sini.
    painter.dispose();
    return width;
  }
}
