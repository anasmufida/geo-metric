import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import 'app_card.dart';

// Kartu keterangan, setiap baris punya tulisan kiri dan kanan.
class FactsCard extends StatelessWidget {
  // Isi baris wajib dikirim.
  const FactsCard({super.key, required this.rows});

  // Pasangan tulisan kiri dan kanan.
  final List<(String, String)> rows;

  // Menyusun baris dengan garis pemisah.
  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    return AppCard(
      child: Column(
        spacing: AppSpacing.s12,
        children: [
          for (final (index, (start, end)) in rows.indexed) ...[
            if (index > 0) const Divider(height: 1, color: AppColors.divider),
            Row(
              spacing: AppSpacing.s12,
              children: [
                Expanded(child: Text(start, style: style)),
                Expanded(
                  child: Text(end, textAlign: TextAlign.end, style: style),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
