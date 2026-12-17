import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/shared/widgets/inputs/app_check_row.dart';
import 'package:geo_metric/shared/widgets/inputs/app_text_field.dart';

import '../showcase_page.dart';

// Kolom isian dan baris centang.
class InputsPage extends StatefulWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const InputsPage({super.key});

  // Hubungkan widget dengan tempat penyimpanan datanya.
  @override
  State<InputsPage> createState() => _InputsPageState();
}

// Menyimpan isi kolom dan status centang.
class _InputsPageState extends State<InputsPage> {
  // Penyimpan isi yang diperiksa langsung.
  final _name = TextEditingController();

  // Penyimpan isi angka.
  final _number = TextEditingController();

  // Contoh isi yang sudah ada.
  final _filled = TextEditingController(text: 'Contoh isi');

  // Pesan kesalahan dari pemeriksaan halaman ini.
  String? _error;

  // Status centang.
  bool _checked = false;

  // Berjalan saat halaman dibuang.
  @override
  void dispose() {
    // Halaman yang membuat, halaman juga yang membuang.
    _name.dispose();
    _number.dispose();
    _filled.dispose();
    super.dispose();
  }

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) {
    return ShowcasePage(
      title: 'Input',
      children: [
        ShowcaseSection(
          title: 'AppTextField: pemeriksaan isi',
          note: 'Isi lalu hapus semuanya untuk melihat pesan kesalahan.',
          children: [
            AppTextField(
              controller: _name,
              label: 'Nama',
              hint: 'Contoh: Kebun',
              icon: AppIcons.penLinear,
              errorText: _error,
              textInputAction: TextInputAction.next,
              onChanged: (value) => setState(
                () => _error = value.trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
            ),
            AppTextField(
              controller: _number,
              label: 'Tinggi',
              hint: 'Hanya angka',
              icon: AppIcons.rulerAngularLinear,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ],
        ),
        ShowcaseSection(
          title: 'AppTextField: keadaan lain',
          note: 'Terisi, salah, hanya baca, nonaktif, lalu label panjang.',
          children: [
            AppTextField(
              controller: _filled,
              label: 'Terisi',
              icon: AppIcons.penLinear,
            ),
            AppTextField(
              controller: _filled,
              label: 'Salah',
              icon: AppIcons.penLinear,
              errorText: 'Pesan kesalahan dari halaman',
            ),
            AppTextField(
              controller: _filled,
              label: 'Hanya baca',
              icon: AppIcons.mapLinear,
              readOnly: true,
            ),
            AppTextField(
              controller: _filled,
              label: 'Nonaktif',
              icon: AppIcons.mapLinear,
              enabled: false,
            ),
            AppTextField(
              controller: _filled,
              label: 'Label panjang pindah ke atas',
              icon: AppIcons.mapLinear,
            ),
          ],
        ),
        ShowcaseSection(
          title: 'AppCheckRow',
          children: [
            AppCheckRow(
              label: 'Bisa dicentang',
              value: _checked,
              onChanged: (value) => setState(() => _checked = value),
            ),
            const AppCheckRow(label: 'Nonaktif', value: false, onChanged: null),
            const AppCheckRow(
              label: 'Nonaktif dan tercentang',
              value: true,
              onChanged: null,
            ),
          ],
        ),
      ],
    );
  }
}
