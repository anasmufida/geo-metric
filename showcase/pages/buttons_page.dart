import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_dimens.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/buttons/app_chip.dart';
import 'package:geo_metric/shared/widgets/buttons/app_icon_button.dart';

import '../showcase_page.dart';

// Semua tombol dan keadaannya.
class ButtonsPage extends StatefulWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const ButtonsPage({super.key});

  // Hubungkan widget dengan tempat penyimpanan datanya.
  @override
  State<ButtonsPage> createState() => _ButtonsPageState();
}

// Menyimpan hasil percobaan.
class _ButtonsPageState extends State<ButtonsPage> {
  // Jumlah aksi yang berjalan, untuk melihat aksi ganda.
  int _count = 0;

  // Urutan chip yang aktif.
  int _chip = 0;

  // Pewaktu contoh loading. Null berarti tidak sedang loading.
  Timer? _loading;

  // Mencatat satu aksi.
  void _tap() => setState(() => _count++);

  // Menampilkan loading selama dua detik.
  void _load() {
    setState(() {
      _count++;
      _loading = Timer(
        const Duration(seconds: 2),
        () => setState(() => _loading = null),
      );
    });
  }

  // Berjalan saat halaman dibuang.
  @override
  void dispose() {
    // Hentikan pewaktu agar tidak memperbarui halaman yang sudah hilang.
    _loading?.cancel();
    super.dispose();
  }

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) {
    return ShowcasePage(
      title: 'Tombol',
      children: [
        Text('Aksi berjalan: $_count'),
        // Setiap variant ditampilkan dalam semua keadaan.
        for (final variant in AppButtonVariant.values)
          ShowcaseSection(
            title: 'AppButton: ${variant.name}',
            children: [
              AppButton(label: 'Biasa', variant: variant, onPressed: _tap),
              AppButton(
                label: 'Dengan ikon',
                icon: AppIcons.documentTextLinear,
                variant: variant,
                onPressed: _tap,
              ),
              AppButton(label: 'Nonaktif', variant: variant, onPressed: null),
              AppButton(
                label: 'Memuat',
                variant: variant,
                isLoading: true,
                onPressed: _tap,
              ),
            ],
          ),
        ShowcaseSection(
          title: 'Coba loading',
          note: 'Tekan berkali-kali. Aksi hanya bertambah satu.',
          children: [
            AppButton(
              label: _loading == null ? 'Simpan' : 'Menyimpan',
              isLoading: _loading != null,
              onPressed: _load,
            ),
          ],
        ),
        ShowcaseSection(
          title: 'AppIconButton',
          note: 'Kecil, sedang, besar, lalu nonaktif.',
          children: [
            Wrap(
              spacing: AppSpacing.s12,
              children: [
                for (final size in AppIconButtonSize.values)
                  AppIconButton(
                    icon: AppIcons.layersLinear,
                    semanticLabel: 'Contoh ${size.name}',
                    size: size,
                    onPressed: _tap,
                  ),
                const AppIconButton(
                  icon: AppIcons.layersLinear,
                  semanticLabel: 'Contoh nonaktif',
                  onPressed: null,
                ),
              ],
            ),
          ],
        ),
        ShowcaseSection(
          title: 'AppChip',
          note: 'Pilihan, hapus, lalu keterangan.',
          children: [
            Wrap(
              spacing: AppSpacing.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (index, label) in ['Satu', 'Dua'].indexed)
                  AppChip(
                    label: label,
                    isSelected: index == _chip,
                    onTap: () => setState(() => _chip = index),
                  ),
                AppChip(
                  label: 'Ubah nama',
                  icon: AppIcons.penLinear,
                  onTap: _tap,
                ),
                AppChip(
                  label: 'Hapus',
                  icon: AppIcons.trashBinMinimalisticLinear,
                  isDanger: true,
                  onTap: _tap,
                ),
                const AppChip(label: 'Keterangan'),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
