import 'package:flutter/material.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_colors.dart';
import 'package:geo_metric/core/theme/app_dimens.dart';
import 'package:geo_metric/shared/widgets/cards/app_card.dart';
import 'package:geo_metric/shared/widgets/cards/app_list_tile.dart';

import '../showcase_page.dart';

// Kartu dan baris daftar.
class CardsPage extends StatefulWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const CardsPage({super.key});

  // Hubungkan widget dengan tempat penyimpanan datanya.
  @override
  State<CardsPage> createState() => _CardsPageState();
}

// Menyimpan hasil percobaan.
class _CardsPageState extends State<CardsPage> {
  // Jumlah aksi yang berjalan.
  int _count = 0;

  // Mencatat satu aksi.
  void _tap() => setState(() => _count++);

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) {
    return ShowcasePage(
      title: 'Kartu',
      children: [
        Text('Aksi berjalan: $_count'),
        ShowcaseSection(
          title: 'AppCard',
          children: [
            const AppCard(child: Text('Hanya menampilkan isi, radius 24')),
            AppCard(onTap: _tap, child: const Text('Bisa ditekan')),
            const AppCard(
              radius: AppRadius.cardSmall,
              child: Text('Kartu kecil, radius 20'),
            ),
            const AppCard(
              radius: AppRadius.sheet,
              padding: EdgeInsets.all(AppSpacing.s24),
              child: Text('Radius 28, jarak isi 24'),
            ),
          ],
        ),
        ShowcaseSection(
          title: 'AppListTile',
          children: [
            AppListTile(
              title: 'Ikon dan keterangan',
              subtitle: 'Seluruh baris bisa ditekan',
              icon: AppIcons.documentTextBoldDuotone,
              onTap: _tap,
            ),
            const AppListTile(
              title: 'Gambar dan tiga baris',
              subtitle: 'Baris kedua',
              meta: 'Baris ketiga',
              leading: ColoredBox(color: AppColors.parcelLine),
            ),
            const AppListTile(
              title: 'Tanpa kotak kiri',
              subtitle: 'Dipakai sebagai kartu informasi',
            ),
            AppListTile(title: 'Judul saja', onTap: _tap),
            AppListTile(
              title: 'Isi kanan sendiri',
              trailing: const Text('12'),
              onTap: _tap,
            ),
            AppListTile(
              title: 'Judul yang sangat panjang turun ke baris berikutnya',
              subtitle: 'Keterangan panjang juga turun baris, tidak dipotong',
              icon: AppIcons.gpsBoldDuotone,
              onTap: _tap,
            ),
          ],
        ),
      ],
    );
  }
}
