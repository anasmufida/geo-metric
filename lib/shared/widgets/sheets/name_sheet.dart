import 'package:flutter/material.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_dimens.dart';
import '../buttons/app_button.dart';
import '../feedback/status_banner.dart';
import '../inputs/app_text_field.dart';
import 'app_bottom_sheet.dart';

// Alasan nama belum tersimpan. Pesan isian tampil di kolomnya.
typedef NameProblem = ({String message, bool isInput});

// Sheet isian nama untuk menyimpan dan mengubah nama.
class NameSheet extends StatefulWidget {
  // Dibuka lewat show agar hasilnya selalu benar atau salah.
  const NameSheet._({
    required this.title,
    required this.description,
    required this.fieldLabel,
    required this.submitLabel,
    required this.initialName,
    required this.onSubmit,
  });

  // Judul sheet.
  final String title;

  // Penjelasan di bawah judul.
  final String description;

  // Nama kolom isian.
  final String fieldLabel;

  // Tulisan tombol simpan.
  final String submitLabel;

  // Nama yang sudah terisi.
  final String initialName;

  // Penyimpanan yang ditunggu. Hasilnya null jika berhasil.
  final Future<NameProblem?> Function(String name) onSubmit;

  // Membuka sheet. Hasilnya true hanya jika sudah tersimpan.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String description,
    required String fieldLabel,
    required String submitLabel,
    required Future<NameProblem?> Function(String name) onSubmit,
    String initialName = '',
  }) async {
    final isSaved = await AppBottomSheet.show<bool>(
      context: context,
      // Tarikan jari tidak boleh menutup sheet saat menyimpan.
      isDismissible: false,
      builder: (_) => NameSheet._(
        title: title,
        description: description,
        fieldLabel: fieldLabel,
        submitLabel: submitLabel,
        initialName: initialName,
        onSubmit: onSubmit,
      ),
    );
    return isSaved ?? false;
  }

  // Membuat tempat menyimpan isian dan statusnya.
  @override
  State<NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<NameSheet> {
  // Isi kolom nama.
  late final _name = TextEditingController(text: widget.initialName);

  // Tanda penyimpanan sedang berjalan.
  var _isSaving = false;

  // Kegagalan terakhir. Null jika belum ada.
  NameProblem? _problem;

  // Lepaskan isi kolom.
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  // Menyimpan, lalu menutup sheet setelah berhasil.
  Future<void> _submit() async {
    // Tekanan kedua diabaikan selama penyimpanan berjalan.
    if (_isSaving) return;
    setState(() {
      _isSaving = true;
      _problem = null;
    });
    final problem = await widget.onSubmit(_name.text);
    if (!mounted) return;
    if (problem == null) {
      AppBottomSheet.close(context, true);
      return;
    }
    // Nama tetap terisi supaya bisa langsung dicoba lagi.
    setState(() {
      _isSaving = false;
      _problem = problem;
    });
  }

  // Menutup sheet, kecuali saat menyimpan.
  void _cancel() {
    if (!_isSaving) AppBottomSheet.close(context, false);
  }

  // Menghapus pesan lama saat nama diketik.
  void _clearProblem(String _) {
    if (_problem != null) setState(() => _problem = null);
  }

  // Menyusun sheet.
  @override
  Widget build(BuildContext context) {
    final problem = _problem;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: AppBottomSheet(
        title: widget.title,
        description: widget.description,
        primaryAction: AppButton(
          label: widget.submitLabel,
          isLoading: _isSaving,
          onPressed: _submit,
        ),
        secondaryAction: AppButton(
          label: 'Batal',
          variant: AppButtonVariant.text,
          onPressed: _isSaving ? null : _cancel,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s12,
          children: [
            AppTextField(
              controller: _name,
              label: widget.fieldLabel,
              icon: AppIcons.penLinear,
              readOnly: _isSaving,
              // Nama tempat sering dianggap salah ketik oleh keyboard.
              autocorrect: false,
              errorText: problem != null && problem.isInput
                  ? problem.message
                  : null,
              textInputAction: TextInputAction.done,
              onChanged: _clearProblem,
              onSubmitted: (_) => _submit(),
            ),
            if (problem != null && !problem.isInput)
              StatusBanner(tone: StatusTone.error, message: problem.message),
          ],
        ),
      ),
    );
  }
}
