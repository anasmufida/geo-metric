import 'package:flutter/widgets.dart';

import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/sheets/app_bottom_sheet.dart';

// Memberi tahu bahwa sebuah fitur belum bisa dipakai.
Future<void> showUnavailableSheet(BuildContext context, String feature) {
  // Buka sheet penjelasan.
  return AppBottomSheet.show<void>(
    context: context,
    builder: (context) => AppBottomSheet(
      title: '$feature belum tersedia',
      description: 'Fitur ini masih dikerjakan dan belum bisa dipakai.',
      primaryAction: AppButton(
        label: 'Mengerti',
        onPressed: () => AppBottomSheet.close(context),
      ),
    ),
  );
}
