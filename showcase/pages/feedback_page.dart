import 'package:flutter/material.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/feedback/empty_state.dart';
import 'package:geo_metric/shared/widgets/feedback/error_state.dart';
import 'package:geo_metric/shared/widgets/feedback/loading_state.dart';
import 'package:geo_metric/shared/widgets/feedback/status_banner.dart';
import 'package:geo_metric/shared/widgets/navigation/app_tab_bar.dart';

import '../showcase_page.dart';

// Pesan status dan keadaan halaman.
class FeedbackPage extends StatefulWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const FeedbackPage({super.key});

  // Hubungkan widget dengan tempat penyimpanan datanya.
  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

// Menyimpan keadaan yang sedang ditampilkan.
class _FeedbackPageState extends State<FeedbackPage> {
  // Urutan keadaan: kosong, gagal, memuat.
  int _state = 0;

  // Jumlah aksi yang berjalan.
  int _count = 0;

  // Mencatat satu aksi.
  void _tap() => setState(() => _count++);

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) {
    return ShowcasePage(
      title: 'Status',
      children: [
        Text('Aksi berjalan: $_count'),
        ShowcaseSection(
          title: 'StatusBanner',
          children: [
            for (final tone in StatusTone.values)
              StatusBanner(tone: tone, message: 'Contoh ${tone.name}'),
            StatusBanner(
              tone: StatusTone.info,
              message: 'Bisa dibuka',
              onTap: _tap,
            ),
            const StatusBanner(
              tone: StatusTone.warning,
              message:
                  'Pesan panjang turun ke baris berikutnya dan tidak '
                  'pernah dipotong.',
            ),
          ],
        ),
        ShowcaseSection(
          title: 'Keadaan halaman',
          children: [
            AppTabBar(
              tabs: const ['Kosong', 'Gagal', 'Memuat'],
              selectedIndex: _state,
              onChanged: (index) => setState(() => _state = index),
            ),
            // Keadaan halaman membutuhkan tinggi yang pasti.
            SizedBox(
              height: 480,
              child: switch (_state) {
                0 => EmptyState(
                  icon: AppIcons.cameraLinear,
                  title: 'Belum ada contoh',
                  description: 'Tambahkan contoh pertama untuk mulai.',
                  image: const ColoredBox(color: AppColors.disabled),
                  primaryAction: AppButton(
                    label: 'Tambah contoh',
                    onPressed: _tap,
                  ),
                ),
                1 => ErrorState(
                  title: 'Contoh gagal dimuat',
                  description: 'Periksa koneksi, lalu coba lagi.',
                  primaryAction: AppButton(label: 'Coba lagi', onPressed: _tap),
                  secondaryAction: AppButton(
                    label: 'Jalan lain',
                    variant: AppButtonVariant.text,
                    onPressed: _tap,
                  ),
                  child: const StatusBanner(
                    tone: StatusTone.warning,
                    message: 'Isi lokal tetap bisa dibuka.',
                  ),
                ),
                _ => LoadingState(
                  title: 'Memuat contoh',
                  description: 'Biasanya hanya sebentar.',
                  primaryAction: AppButton(label: 'Batalkan', onPressed: _tap),
                ),
              },
            ),
          ],
        ),
      ],
    );
  }
}
