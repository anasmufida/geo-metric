import 'package:flutter/widgets.dart';

import '../buttons/app_button.dart';
import 'app_bottom_sheet.dart';

// Menawarkan pengaturan HP saat masalahnya hanya bisa diperbaiki di sana.
// Hasilnya true jika pengguna memilih membuka pengaturan.
Future<bool> showSettingsSheet(
  BuildContext context, {
  required String title,
  required String description,
  required String action,
}) async {
  final isAccepted = await AppBottomSheet.show<bool>(
    context: context,
    builder: (context) => AppBottomSheet(
      title: title,
      description: description,
      primaryAction: AppButton(
        label: action,
        onPressed: () => AppBottomSheet.close(context, true),
      ),
      secondaryAction: AppButton(
        label: 'Nanti saja',
        variant: AppButtonVariant.text,
        onPressed: () => AppBottomSheet.close(context, false),
      ),
    ),
  );
  return isAccepted ?? false;
}
