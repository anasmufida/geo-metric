import 'package:flutter/material.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/shared/widgets/feedback/status_banner.dart';
import 'package:geo_metric/shared/widgets/map/map_footer.dart';
import 'package:geo_metric/shared/widgets/map/map_label.dart';
import 'package:geo_metric/shared/widgets/map/map_scale_label.dart';

import '../showcase_page.dart';

// Komponen yang diletakkan di atas peta.
class MapWidgetsPage extends StatefulWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const MapWidgetsPage({super.key});

  // Hubungkan widget dengan tempat penyimpanan datanya.
  @override
  State<MapWidgetsPage> createState() => _MapWidgetsPageState();
}

// Menyimpan jumlah aksi yang berjalan.
class _MapWidgetsPageState extends State<MapWidgetsPage> {
  int _count = 0;

  // Mencatat satu aksi.
  void _tap() => setState(() => _count++);

  // Menyusun satu contoh bagian bawah peta.
  Widget _footer({
    String? message,
    bool isMapEmpty = false,
    VoidCallback? onRetry,
    Widget? notice,
    Widget? trailing,
  }) => MapFooter(
    attribution: '© Contoh penyedia',
    credit: 'Penjelasan sumber data contoh.',
    creditUrl: 'example.com/lisensi',
    message: message,
    isMapEmpty: isMapEmpty,
    onRetry: onRetry,
    notice: notice,
    trailing: trailing,
  );

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) {
    return ShowcasePage(
      title: 'Peta',
      children: [
        Text('Aksi berjalan: $_count'),
        ShowcaseSection(
          title: 'MapLabel',
          children: [
            const MapLabel(child: Text('Label biasa')),
            const MapLabel(
              color: AppColors.success,
              child: Text('Label berwarna'),
            ),
            MapLabel(onTap: _tap, child: const Text('Label bisa ditekan')),
          ],
        ),
        ShowcaseSection(
          title: 'MapFooter',
          children: [
            _footer(trailing: const MapScaleLabel(width: 48, label: '50 m')),
            _footer(message: 'Memuat peta'),
            _footer(message: 'Sebagian peta gagal dimuat', onRetry: _tap),
            _footer(
              message: 'Peta gagal dimuat',
              isMapEmpty: true,
              onRetry: _tap,
              notice: const StatusBanner(
                tone: StatusTone.info,
                message: 'Pesan tambahan halaman',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
