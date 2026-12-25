import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimens.dart';

// Peta di atas dan panel di bawah, dengan pembagian tinggi yang tetap.
class DraftMapSplit extends StatelessWidget {
  // Semua data wajib dikirim.
  const DraftMapSplit({
    super.key,
    required this.map,
    required this.panel,
    required this.panelShare,
  });

  // Peta.
  final Widget map;

  // Isi panel. Digulir jika tidak muat.
  final Widget panel;

  // Bagian tinggi untuk panel.
  final double panelShare;

  // Bagian panel saat menggambar dan saat meninjau.
  static const drawingShare = 0.38;
  static const reviewShare = 0.55;

  // Menyusun peta dan panel.
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.mapPage),
            child: map,
          ),
        ),
        SizedBox(
          height: constraints.maxHeight * panelShare,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: AppSpacing.s12),
            child: panel,
          ),
        ),
      ],
    ),
  );
}
