import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_effects.dart';

// Alas panel di bawah peta: pegangan, judul, dan isi.
class MapPanel extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const MapPanel({
    super.key,
    required this.title,
    required this.children,
    this.onClose,
  });

  // Judul panel.
  final String title;

  // Isi panel dari atas ke bawah.
  final List<Widget> children;

  // Aksi menutup panel. Jika null, panel selalu tampil.
  final VoidCallback? onClose;

  // Menyusun panel.
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppGradients.sheet,
        borderRadius: BorderRadius.circular(AppRadius.panel),
      ),
      child: SingleChildScrollView(
        // Isi berhenti sebelum navigasi bawah.
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s16,
          0,
          AppSpacing.s16,
          MediaQuery.paddingOf(context).bottom + AppSpacing.s8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s12,
          children: [_header(context), ...children],
        ),
      ),
    );
  }

  // Menyusun pegangan dan judul, sekaligus tempat menutup panel.
  Widget _header(BuildContext context) {
    final header = Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s8, bottom: AppSpacing.s4),
      child: Column(
        spacing: AppSpacing.s16,
        children: [
          // Garis pegangan.
          const DecoratedBox(
            decoration: ShapeDecoration(
              color: AppColors.handle,
              shape: StadiumBorder(),
            ),
            child: SizedBox(width: 40, height: 4),
          ),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
    );
    if (onClose == null) return header;
    // Tekan atau tarik ke bawah untuk menutup.
    return Semantics(
      button: true,
      onTapHint: 'tutup panel',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onClose,
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) > 0) onClose!();
        },
        child: header,
      ),
    );
  }
}
