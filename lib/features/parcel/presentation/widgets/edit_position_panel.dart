import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_chip.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../domain/models/polygon_draft.dart';
import '../draft_text.dart';

// Isi di bawah peta saat mengubah koordinat satu sudut.
class EditPositionPanel extends StatelessWidget {
  // Semua data wajib dikirim oleh halaman.
  const EditPositionPanel({
    super.key,
    required this.draft,
    required this.latitude,
    required this.longitude,
    required this.isLatitudeValid,
    required this.isLongitudeValid,
    required this.onChanged,
    required this.onSnap,
    required this.onRemove,
  });

  // Draf dengan pratinjau posisi.
  final PolygonDraft draft;

  // Isi kolom lintang dan bujur.
  final TextEditingController latitude;
  final TextEditingController longitude;

  // Tanda isi kolom berupa derajat yang sah.
  final bool isLatitudeValid;
  final bool isLongitudeValid;

  // Dipanggil setiap salah satu kolom diketik.
  final VoidCallback onChanged;

  // Aksi tombol Tempel ke foto.
  final VoidCallback onSnap;

  // Aksi tombol Hapus titik.
  final VoidCallback onRemove;

  // Menyusun kedua kolom dan kedua tombol.
  @override
  Widget build(BuildContext context) {
    final problem = problemText(draft.check);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        _field(
          'Lintang',
          latitude,
          isLatitudeValid ? null : 'Isi angka dari -90 sampai 90.',
          TextInputAction.next,
        ),
        _field(
          'Bujur',
          longitude,
          isLongitudeValid ? null : 'Isi angka dari -180 sampai 180.',
          TextInputAction.done,
        ),
        // Di bawah kolom, supaya kolom tidak bergeser saat diketik.
        if (problem != null)
          StatusBanner(tone: StatusTone.error, message: problem),
        AppChip(
          label: 'Tempel ke foto',
          icon: AppIcons.targetLinear,
          onTap: onSnap,
        ),
        AppChip(
          label: 'Hapus titik',
          icon: AppIcons.trashBinMinimalisticLinear,
          isDanger: true,
          onTap: onRemove,
        ),
      ],
    );
  }

  // Menyusun satu kolom derajat.
  Widget _field(
    String label,
    TextEditingController controller,
    String? error,
    TextInputAction action,
  ) => AppTextField(
    controller: controller,
    label: label,
    icon: AppIcons.mapLinear,
    errorText: error,
    keyboardType: const TextInputType.numberWithOptions(
      signed: true,
      decimal: true,
    ),
    textInputAction: action,
    // Hanya angka, tanda minus, titik, dan koma.
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[-0-9.,]'))],
    onChanged: (_) => onChanged(),
  );
}
