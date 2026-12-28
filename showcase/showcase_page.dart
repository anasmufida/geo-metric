import 'package:flutter/material.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/core/theme/app_dimens.dart';
import 'package:geo_metric/core/theme/app_effects.dart';
import 'package:geo_metric/shared/widgets/navigation/app_top_bar.dart';

// Kerangka satu halaman showcase.
class ShowcasePage extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const ShowcasePage({
    super.key,
    required this.title,
    required this.children,
    this.onBack,
  });

  // Judul halaman.
  final String title;

  // Bagian-bagian halaman.
  final List<Widget> children;

  // Aksi kembali. Jika kosong, memakai halaman sebelumnya bila ada.
  final VoidCallback? onBack;

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) {
    // Tombol kembali hanya tampil jika ada halaman sebelumnya.
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    return Scaffold(
      body: DecoratedBox(
        // Latar halaman aplikasi.
        decoration: const BoxDecoration(gradient: AppGradients.screen),
        child: Column(
          children: [
            // Judul tetap di atas.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              child: AppTopBar(
                title: title,
                onBack:
                    onBack ?? (canPop ? () => Navigator.pop(context) : null),
              ),
            ),
            // Isi halaman digulir.
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s16,
                  AppSpacing.s16,
                  // Sisakan ruang untuk navigasi bawah dan tepi HP.
                  AppSpacing.s24 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s32,
                  children: children,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Satu kelompok contoh dengan judul.
class ShowcaseSection extends StatelessWidget {
  // Data yang bisa dikirim saat widget dipakai.
  const ShowcaseSection({
    super.key,
    required this.title,
    required this.children,
    this.note,
  });

  // Judul kelompok.
  final String title;

  // Keterangan singkat.
  final String? note;

  // Contoh komponen.
  final List<Widget> children;

  // Menyusun kelompok.
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        // Judul dikenali pembaca layar.
        Semantics(header: true, child: Text(title, style: text.titleMedium)),
        if (note case final note?)
          Text(note, style: text.bodySmall?.copyWith(color: AppColors.muted)),
        ...children,
      ],
    );
  }
}
