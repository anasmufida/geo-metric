import 'package:flutter/material.dart';

import 'app_bottom_sheet.dart';
import '../buttons/app_button.dart';

// Sheet yang meminta kepastian sebelum sebuah tindakan dijalankan.
class ConfirmSheet extends StatelessWidget {
  // Dibuka lewat show agar hasilnya selalu benar atau salah.
  const ConfirmSheet._({
    required this.title,
    required this.description,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.isDestructive,
    required this.child,
  });

  // Pertanyaan singkat, misalnya "Hapus titik foto?".
  final String title;

  // Akibat dari tindakan itu.
  final String description;

  // Tulisan tombol setuju. Sebutkan tindakannya, bukan "Ya".
  final String confirmLabel;

  // Tulisan tombol batal.
  final String cancelLabel;

  // Jika true, tombol setuju berwarna merah.
  final bool isDestructive;

  // Isi tambahan, misalnya baris centang.
  final Widget? child;

  // Membuka sheet. Hasilnya true hanya jika tombol setuju ditekan.
  static Future<bool> show({
    required BuildContext context,
    required String title,
    required String description,
    required String confirmLabel,
    String cancelLabel = 'Batal',
    bool isDestructive = false,
    Widget? child,
  }) async {
    // Tunggu pilihan pengguna.
    final confirmed = await AppBottomSheet.show<bool>(
      context: context,
      builder: (context) => ConfirmSheet._(
        title: title,
        description: description,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
        child: child,
      ),
    );
    // Menutup sheet tanpa memilih dianggap batal.
    return confirmed ?? false;
  }

  // Menyusun tampilan sheet.
  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: title,
      description: description,
      // Tombol setuju hanya mengirim jawaban, tidak menjalankan tindakannya.
      primaryAction: AppButton(
        label: confirmLabel,
        variant: isDestructive
            ? AppButtonVariant.danger
            : AppButtonVariant.primary,
        onPressed: () => AppBottomSheet.close(context, true),
      ),
      // Tombol batal tanpa latar agar tidak disangka tombol utama.
      secondaryAction: AppButton(
        label: cancelLabel,
        variant: AppButtonVariant.text,
        onPressed: () => AppBottomSheet.close(context, false),
      ),
      child: child,
    );
  }
}
