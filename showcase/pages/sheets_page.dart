import 'package:flutter/material.dart';
import 'package:geo_metric/core/constants/app_icons.dart';
import 'package:geo_metric/core/theme/app_dimens.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';
import 'package:geo_metric/shared/widgets/cards/app_list_tile.dart';
import 'package:geo_metric/shared/widgets/inputs/app_check_row.dart';
import 'package:geo_metric/shared/widgets/inputs/app_text_field.dart';
import 'package:geo_metric/shared/widgets/sheets/app_bottom_sheet.dart';
import 'package:geo_metric/shared/widgets/sheets/confirm_sheet.dart';
import 'package:geo_metric/shared/widgets/sheets/option_sheet.dart';

import '../showcase_page.dart';

// Sheet biasa dan sheet konfirmasi.
class SheetsPage extends StatefulWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const SheetsPage({super.key});

  // Hubungkan widget dengan tempat penyimpanan datanya.
  @override
  State<SheetsPage> createState() => _SheetsPageState();
}

// Menyimpan hasil sheet terakhir.
class _SheetsPageState extends State<SheetsPage> {
  // Hasil yang diterima halaman.
  String _result = 'belum ada';

  // Penyimpan isi kolom di dalam sheet.
  final _name = TextEditingController();

  // Berjalan saat halaman dibuang.
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  // Membuka sheet, lalu menampilkan hasilnya.
  Future<void> _open(WidgetBuilder builder, {bool isDismissible = true}) async {
    final result = await AppBottomSheet.show<String>(
      context: context,
      isDismissible: isDismissible,
      builder: builder,
    );
    // Halaman bisa saja sudah ditutup selama sheet terbuka.
    if (mounted) setState(() => _result = result ?? 'ditutup');
  }

  // Meminta kepastian, lalu menampilkan jawabannya.
  Future<void> _confirm({bool isDestructive = false, Widget? child}) async {
    final confirmed = await ConfirmSheet.show(
      context: context,
      title: isDestructive ? 'Hapus contoh?' : 'Lanjutkan contoh?',
      description: 'Tidak ada data yang benar-benar berubah.',
      confirmLabel: isDestructive ? 'Hapus contoh' : 'Lanjutkan',
      isDestructive: isDestructive,
      child: child,
    );
    if (mounted) setState(() => _result = confirmed ? 'setuju' : 'batal');
  }

  // Pilihan terakhir di OptionSheet.
  var _option = 'A';

  // Memilih satu nilai, lalu menampilkannya.
  Future<void> _choose() async {
    final selected = await OptionSheet.show(
      context,
      title: 'Pilih satu nilai',
      options: const [
        SheetOption(value: 'A', label: 'Nilai A'),
        SheetOption(value: 'B', label: 'Nilai B'),
        SheetOption(
          value: 'C',
          label: 'Nilai C',
          unavailableReason: 'Belum tersedia',
        ),
      ],
      selected: _option,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _option = selected;
      _result = 'nilai $selected';
    });
  }

  // Tombol batal yang sama di semua sheet.
  AppButton _cancel(BuildContext context) => AppButton(
    label: 'Batal',
    variant: AppButtonVariant.text,
    onPressed: () => AppBottomSheet.close(context),
  );

  // Sheet berisi pilihan.
  Widget _options(BuildContext context) => AppBottomSheet(
    title: 'Pilih satu',
    description: 'Hasilnya dikirim ke halaman.',
    secondaryAction: _cancel(context),
    child: Column(
      spacing: AppSpacing.s12,
      children: [
        for (final label in ['Pilihan A', 'Pilihan B'])
          AppListTile(
            title: label,
            subtitle: 'Tekan untuk memilih',
            icon: AppIcons.documentTextBoldDuotone,
            onTap: () => AppBottomSheet.close(context, label),
          ),
      ],
    ),
  );

  // Sheet berisi kolom isian.
  Widget _form(BuildContext context) => AppBottomSheet(
    title: 'Isi nama',
    primaryAction: AppButton(
      label: 'Simpan',
      onPressed: () => AppBottomSheet.close(context, _name.text),
    ),
    secondaryAction: _cancel(context),
    child: AppTextField(
      controller: _name,
      label: 'Nama bidang',
      hint: 'Contoh: Kebun',
      icon: AppIcons.penLinear,
    ),
  );

  // Sheet dengan isi lebih tinggi dari layar.
  Widget _long(BuildContext context) => AppBottomSheet(
    title: 'Isi panjang',
    description: 'Isi digulir, tombol tetap terlihat.',
    primaryAction: AppButton(
      label: 'Selesai',
      onPressed: () => AppBottomSheet.close(context, 'selesai'),
    ),
    secondaryAction: _cancel(context),
    child: Column(
      spacing: AppSpacing.s12,
      children: [
        for (var i = 1; i <= 20; i++) AppListTile(title: 'Baris $i dari 20'),
      ],
    ),
  );

  // Sheet yang menutup sendiri setelah proses tiga detik.
  Widget _async(BuildContext context) => AppBottomSheet(
    title: 'Proses async',
    description: 'Tekan Mulai, lalu coba tutup sheet sebelum tiga detik.',
    primaryAction: AppButton(
      label: 'Mulai',
      onPressed: () async {
        await Future<void>.delayed(const Duration(seconds: 3));
        if (!context.mounted) return;
        AppBottomSheet.close(context, 'proses selesai');
      },
    ),
    secondaryAction: _cancel(context),
  );

  // Menyusun halaman.
  @override
  Widget build(BuildContext context) {
    return ShowcasePage(
      title: 'Sheet',
      children: [
        Text('Hasil terakhir: $_result'),
        ShowcaseSection(
          title: 'AppBottomSheet',
          children: [
            AppListTile(title: 'Pilihan', onTap: () => _open(_options)),
            AppListTile(title: 'Kolom isian', onTap: () => _open(_form)),
            AppListTile(title: 'Isi panjang', onTap: () => _open(_long)),
            AppListTile(
              title: 'Hanya tertutup lewat tombol',
              onTap: () => _open(_options, isDismissible: false),
            ),
            AppListTile(title: 'Proses async', onTap: () => _open(_async)),
          ],
        ),
        ShowcaseSection(
          title: 'OptionSheet',
          children: [AppListTile(title: 'Satu dari tiga', onTap: _choose)],
        ),
        ShowcaseSection(
          title: 'ConfirmSheet',
          children: [
            AppListTile(title: 'Konfirmasi biasa', onTap: _confirm),
            AppListTile(
              title: 'Konfirmasi hapus',
              onTap: () => _confirm(isDestructive: true),
            ),
            AppListTile(
              title: 'Hapus dengan centang',
              onTap: () {
                // Status centang hidup selama sheet terbuka.
                var checked = false;
                _confirm(
                  isDestructive: true,
                  child: StatefulBuilder(
                    builder: (context, setSheet) => AppCheckRow(
                      label: 'Hapus juga berkasnya',
                      value: checked,
                      onChanged: (value) => setSheet(() => checked = value),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
