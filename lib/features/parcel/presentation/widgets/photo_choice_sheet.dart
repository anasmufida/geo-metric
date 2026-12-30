import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../../../shared/widgets/sheets/app_bottom_sheet.dart';
import '../photo_choice.dart';

// Sheet untuk memilih satu dari beberapa penanda yang bertumpuk.
class PhotoChoiceSheet extends StatelessWidget {
  // Dibuka lewat show.
  const PhotoChoiceSheet._(this.choices, this.chosenHint);

  // Titik yang penandanya bertumpuk.
  final List<PhotoChoice> choices;

  // Akibat menekan titik yang sudah dipilih.
  final String chosenHint;

  // Membuka sheet. Hasilnya identitas foto, atau null jika batal.
  static Future<String?> show(
    BuildContext context,
    List<PhotoChoice> choices, {
    String chosenHint = 'Tekan untuk melepas',
  }) => AppBottomSheet.show(
    context: context,
    builder: (_) => PhotoChoiceSheet._(choices, chosenHint),
  );

  // Menyusun daftar titik.
  @override
  Widget build(BuildContext context) => AppBottomSheet(
    title: 'Pilih titik foto',
    description:
        'Ada ${choices.length} penanda yang bertumpuk. '
        'Perbesar peta untuk memisahkannya.',
    secondaryAction: AppButton(
      label: 'Batal',
      variant: AppButtonVariant.text,
      onPressed: () => AppBottomSheet.close(context),
    ),
    child: Column(
      spacing: AppSpacing.s12,
      children: [
        for (final choice in choices)
          AppListTile(
            icon: AppIcons.cameraBoldDuotone,
            title: choice.name,
            subtitle: choice.order == null
                ? choice.status
                : '${choice.status} · $chosenHint',
            onTap: () => AppBottomSheet.close(context, choice.photoId),
          ),
      ],
    ),
  );
}
