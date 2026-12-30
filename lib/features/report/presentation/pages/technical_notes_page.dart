import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../parcel/presentation/widgets/draft_layout.dart';
import '../../report_text.dart';

// Halaman yang menjelaskan arti dan batas angka di laporan.
class TechnicalNotesPage extends StatelessWidget {
  const TechnicalNotesPage({super.key});

  // Menyusun daftar catatan.
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    void goBack() => Navigator.of(context).pop();
    return DraftLayout(
      title: 'Catatan teknis',
      onBack: goBack,
      action: AppButton(label: 'Kembali ke laporan', onPressed: goBack),
      child: ListView.separated(
        itemCount: technicalNotes.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s12),
        itemBuilder: (_, index) => AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s8,
            children: [
              Semantics(
                header: true,
                child: Text(
                  technicalNotes[index].title,
                  style: text.titleMedium,
                ),
              ),
              Text(technicalNotes[index].text, style: text.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
