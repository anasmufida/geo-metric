import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_effects.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/navigation/app_top_bar.dart';

// Halaman yang menjelaskan tujuan aplikasi dan urutan pemakaiannya.
class GuidePage extends StatelessWidget {
  // Aksi mulai wajib dikirim oleh kerangka aplikasi.
  const GuidePage({super.key, required this.onStart});

  // Aksi tombol mulai, yaitu mengambil foto patok pertama.
  final VoidCallback onStart;

  // Urutan kerja dari patok sampai laporan.
  static const _steps = [
    (
      title: 'Foto setiap patok',
      text:
          'Berdiri di patok, lalu ambil Foto Geotag. Setiap foto menyimpan '
          'koordinat HP. Ulangi di semua sudut tanah, minimal 3.',
    ),
    (
      title: 'Jadikan bidang',
      text:
          'Buka Buat Bidang, pilih Dari Titik Foto, lalu ketuk titiknya '
          'berurutan mengikuti batas. Luas dan keliling dihitung otomatis.',
    ),
    (
      title: 'Kirim laporan',
      text:
          'Buka bidang yang tersimpan, lalu ekspor. PDF untuk dibaca, KMZ '
          'untuk dibuka di aplikasi peta.',
    ),
  ];

  // Penjelasan untuk keadaan yang sering ditanyakan.
  static const _topics = [
    (
      title: 'Patok tidak bisa didatangi',
      text:
          'Pakai Estimasi Objek dan bidik dasar patok dari jarak paling jauh '
          '10 m. HP harus punya kompas. Hasilnya perkiraan dan belum diuji di '
          'lapangan.',
    ),
    (
      title: 'Batas terlihat jelas di peta',
      text:
          'Pakai Gambar Manual di Buat Bidang. Ketuk setiap sudut di peta, '
          'tanpa perlu datang ke lokasi.',
    ),
    (
      title: 'Arti angka ± 3 m',
      text:
          'HP memperkirakan posisinya bisa meleset sekitar 3 m. Makin kecil '
          'angkanya makin baik. Tunggu sebentar di tempat terbuka sebelum '
          'memotret.',
    ),
    (
      title: 'Tempat data disimpan',
      text:
          'Foto dan bidang hanya ada di HP ini, dan bisa dibuka tanpa '
          'internet. Ekspor bidang jika perlu salinannya.',
    ),
    (
      title: 'Bukan ukuran resmi',
      text:
          'Luas dari HP adalah perkiraan. Hasilnya tidak menggantikan '
          'pengukuran petugas atau sertifikat tanah.',
    ),
  ];

  // Menyusun judul, urutan kerja, penjelasan, dan tombol mulai.
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.screen),
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s24,
            AppSpacing.s16,
            AppSpacing.s20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s16,
            children: [
              AppTopBar(
                title: 'Bantuan',
                onBack: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.s12,
                    children: [
                      _heading('Ukur tanah dengan HP', text.headlineMedium),
                      Text(
                        'GeoMetric mencatat letak, luas, dan foto bukti '
                        'sebidang tanah, lalu menyusunnya menjadi laporan.',
                        style: text.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                      for (final (index, step) in _steps.indexed)
                        _card(
                          text,
                          title: '${index + 1}. ${step.title}',
                          body: step.text,
                        ),
                      _heading('Keadaan lain', text.titleMedium),
                      for (final topic in _topics)
                        _card(text, title: topic.title, body: topic.text),
                    ],
                  ),
                ),
              ),
              AppButton(label: 'Mulai foto patok', onPressed: onStart),
            ],
          ),
        ),
      ),
    );
  }

  // Menyusun judul yang dikenali pembaca layar.
  Widget _heading(String value, TextStyle? style) =>
      Semantics(header: true, child: Text(value, style: style));

  // Menyusun satu kartu penjelasan.
  Widget _card(TextTheme text, {required String title, required String body}) =>
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s8,
          children: [
            _heading(title, text.titleMedium),
            Text(body, style: text.bodyMedium),
          ],
        ),
      );
}
