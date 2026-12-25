import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_effects.dart';
import '../../../../shared/widgets/navigation/app_top_bar.dart';

// Kerangka halaman membuat bidang: judul, isi, dan tombol utama.
class DraftLayout extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const DraftLayout({
    super.key,
    required this.title,
    required this.onBack,
    required this.child,
    this.action,
  });

  // Judul halaman.
  final String title;

  // Aksi tombol kembali.
  final VoidCallback onBack;

  // Isi di antara judul dan tombol utama.
  final Widget child;

  // Tombol utama. Null jika isinya sudah punya tombol sendiri.
  final Widget? action;

  // Tinggi isi terkecil. Di bawah ini halaman digulir.
  static const _minHeight = 440.0;

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.screen),
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.s24,
          AppSpacing.s16,
          AppSpacing.s20,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: SizedBox(
              height: max(constraints.maxHeight, _minHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s16,
                children: [
                  AppTopBar(title: title, onBack: onBack),
                  Expanded(child: child),
                  ?action,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
