import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_effects.dart';
import '../buttons/app_button.dart';

// Sheet mengambang berisi judul, isi, dan tombol.
class AppBottomSheet extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const AppBottomSheet({
    super.key,
    required this.title,
    this.description,
    this.child,
    this.primaryAction,
    this.secondaryAction,
  });

  // Judul sheet.
  final String title;

  // Kalimat penjelasan di bawah judul.
  final String? description;

  // Isi sheet, misalnya kolom isian atau daftar pilihan.
  final Widget? child;

  // Tombol tindakan utama. Selalu terlihat walau isi sedang digulir.
  final AppButton? primaryAction;

  // Tombol di bawahnya, memakai AppButtonVariant.text. Misalnya Batal.
  final AppButton? secondaryAction;

  // Tinggi terkecil yang masih cukup untuk isi dan kedua tombol.
  static const _minHeight = 240.0;

  // Membuka sheet dan menunggu hasilnya. Hasilnya null jika ditutup begitu saja.
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    // Jika false, sheet hanya bisa ditutup lewat tombol di dalamnya.
    bool isDismissible = true,
  }) {
    // Pakai tumpukan halaman paling luar, supaya navigasi bawah ikut tertutup.
    final navigator = Navigator.of(context, rootNavigator: true);
    // Letakkan sheet di atas seluruh aplikasi.
    return navigator.push(
      _SheetRoute<T>(
        // Cegah tombol kembali HP saat sheet tidak boleh ditutup.
        builder: (context) =>
            PopScope(canPop: isDismissible, child: builder(context)),
        // Bawa tema halaman ke dalam sheet.
        capturedThemes: InheritedTheme.capture(
          from: context,
          to: navigator.context,
        ),
        // Teks pembaca layar untuk area gelap.
        barrierLabel: 'Tutup',
        // Warna gelap di belakang sheet.
        modalBarrierColor: AppColors.scrim,
        // Latar digambar oleh widget sheet.
        backgroundColor: Colors.transparent,
        // Tekan area gelap untuk menutup.
        isDismissible: isDismissible,
        // Tarik ke bawah untuk menutup.
        enableDrag: isDismissible,
        // Tinggi mengikuti isi, bukan dibatasi setengah layar.
        isScrollControlled: true,
        // Jangan masuk ke area status bar.
        useSafeArea: true,
        // Tanpa gerakan jika pengguna mengurangi gerakan.
        sheetAnimationStyle: AppMotion.isReduced(context)
            ? AnimationStyle.noAnimation
            : AnimationStyle(
                duration: AppMotion.sheetOpen,
                reverseDuration: AppMotion.sheetClose,
                curve: AppMotion.enter,
                // Dibalik karena gerakan menutup dibaca dari akhir ke awal.
                reverseCurve: AppMotion.exit.flipped,
              ),
      ),
    );
  }

  // Menutup sheet sambil mengirim hasil.
  static void close<T>(BuildContext context, [T? result]) {
    // Sheet sudah hilang, misalnya ditutup pengguna saat proses masih berjalan.
    if (!context.mounted) return;
    // Cari sheet pemilik context, bukan halaman yang kebetulan paling atas.
    final route = ModalRoute.of(context);
    // Abaikan halaman biasa dan sheet yang sudah mulai menutup.
    if (route is! _SheetRoute || !route.isActive) return;
    // Pakai tumpukan halaman tempat sheet ini berada.
    final navigator = route.navigator!;
    if (route.isCurrent) {
      // Sheet paling atas ditutup dengan gerakan turun.
      navigator.pop(result);
    } else {
      // Ada yang terbuka di atasnya, jadi lepas sheet ini saja.
      navigator.removeRoute(route, result);
    }
  }

  // Menyusun tampilan sheet.
  @override
  Widget build(BuildContext context) {
    // Ambil gaya tulisan dari tema.
    final text = Theme.of(context).textTheme;
    return Padding(
      // Naik mengikuti tinggi keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        // Jarak 16 dari tepi layar, atau lebih jika HP membutuhkannya.
        minimum: const EdgeInsets.all(AppSpacing.s16),
        child: Container(
          // Isi yang digulir ikut terpotong di sudut.
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: AppGradients.sheet,
            borderRadius: BorderRadius.circular(AppRadius.sheet),
          ),
          // Baca tinggi yang tersisa di atas keyboard.
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              // Gulir seluruh sheet hanya jika ruangnya terlalu pendek.
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: max(constraints.maxHeight, _minHeight),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Isi panjang digulir, tombol tetap di tempat.
                    Flexible(child: _content(text)),
                    // Tombol utama.
                    if (primaryAction != null)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.s16,
                          0,
                          AppSpacing.s16,
                          // Jarak bawah diberikan tombol kedua jika ada.
                          secondaryAction == null ? AppSpacing.s16 : 2,
                        ),
                        child: primaryAction,
                      ),
                    // Tombol kedua. Area sentuhnya sudah memberi jarak 2.
                    if (secondaryAction != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s16,
                          0,
                          AppSpacing.s16,
                          AppSpacing.s8,
                        ),
                        child: secondaryAction,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Menyusun judul, penjelasan, dan isi.
  Widget _content(TextTheme text) {
    // Jarak ada di dalam area gulir agar pantulan kartu tidak terpotong.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s20,
        AppSpacing.s16,
        AppSpacing.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        // Jarak antar isi.
        spacing: AppSpacing.s12,
        children: [
          // Judul sheet.
          Padding(
            // Jarak setelah judul menjadi 16.
            padding: EdgeInsets.only(
              bottom: description == null && child == null ? 0 : AppSpacing.s4,
            ),
            child: Semantics(
              // Pembaca layar mengenalinya sebagai judul.
              header: true,
              child: Text(title, style: text.titleLarge),
            ),
          ),
          // Kalimat penjelasan.
          if (description case final description?)
            Text(
              description,
              style: text.bodyMedium?.copyWith(color: AppColors.muted),
            ),
          // Isi dari pemakai.
          ?child,
        ],
      ),
    );
  }
}

// Sheet bawaan Flutter dengan tambahan buram di belakangnya.
class _SheetRoute<T> extends ModalBottomSheetRoute<T> {
  // Teruskan semua pengaturan ke sheet bawaan.
  _SheetRoute({
    required super.builder,
    required super.capturedThemes,
    required super.barrierLabel,
    required super.modalBarrierColor,
    required super.backgroundColor,
    required super.isDismissible,
    required super.enableDrag,
    required super.isScrollControlled,
    required super.useSafeArea,
    required super.sheetAnimationStyle,
  });

  // Menyusun area gelap di belakang sheet.
  @override
  Widget buildModalBarrier() {
    // Gambar ulang mengikuti gerakan sheet.
    return AnimatedBuilder(
      animation: animation!,
      builder: (context, barrier) {
        // Buram bertambah saat sheet naik dan berkurang saat turun.
        final sigma = AppMotion.sheetBlur * animation!.value;
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: barrier,
        );
      },
      // Warna gelap dan aksi tekannya memakai bawaan.
      child: super.buildModalBarrier(),
    );
  }
}
