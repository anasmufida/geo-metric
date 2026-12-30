import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_chip.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../domain/models/offset_assessment.dart';
import '../offset_text.dart';
import '../providers/aim_provider.dart';
import '../providers/lens_height_provider.dart';
import 'lens_height_sheet.dart';

// Pesan mutu bidikan yang paling mendesak.
class AimNotice extends ConsumerWidget {
  // Aksi membuka pengaturan izin lokasi.
  const AimNotice({super.key, required this.onOpenSettings});

  // Dipakai saat lokasinya hanya perkiraan.
  final VoidCallback onOpenSettings;

  // Memilih satu pesan. Bidikan yang baik juga disebutkan.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Hanya disusun ulang saat pesannya berganti, bukan setiap bacaan.
    final (issue, status) = ref.watch(
      offsetAssessmentProvider.select((now) => (now.mainIssue, now.status)),
    );
    if (issue == null) {
      return const StatusBanner(
        tone: StatusTone.success,
        message: 'Bidikan siap. Hasilnya tetap estimasi.',
      );
    }
    return StatusBanner(
      tone: switch (status) {
        OffsetStatus.valid => StatusTone.success,
        OffsetStatus.waiting => StatusTone.info,
        OffsetStatus.warning => StatusTone.warning,
        OffsetStatus.invalid => StatusTone.error,
      },
      message: offsetIssueText(issue),
      onTap: switch (issue) {
        OffsetIssue.heightUnchecked =>
          ref.read(lensHeightProvider.notifier).confirm,
        OffsetIssue.approximatePosition => onOpenSettings,
        _ => null,
      },
    );
  }
}

// Baris pengatur tinggi lensa.
class LensHeightRow extends ConsumerWidget {
  // Tanda tombolnya boleh ditekan wajib dikirim.
  const LensHeightRow({super.key, required this.isEnabled});

  // Selama foto dikerjakan, tingginya tidak boleh berubah.
  final bool isEnabled;

  // Menyusun nama, tombol kurang, nilai, dan tombol tambah.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final height = ref.watch(lensHeightProvider).meters;
    final control = ref.read(lensHeightProvider.notifier);
    return Row(
      spacing: AppSpacing.s8,
      children: [
        Expanded(
          child: Text(
            'Tinggi HP',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        AppIconButton(
          icon: AppIcons.minusLinear,
          semanticLabel: 'Kurangi tinggi HP',
          size: AppIconButtonSize.small,
          onPressed: isEnabled ? () => control.adjust(-LensHeight.step) : null,
        ),
        AppChip(
          label: heightText(height),
          semanticLabel: 'Ubah tinggi HP, sekarang ${heightText(height)}',
          onTap: isEnabled ? () => LensHeightSheet.show(context) : null,
        ),
        AppIconButton(
          icon: AppIcons.addLinear,
          semanticLabel: 'Tambah tinggi HP',
          size: AppIconButtonSize.small,
          onPressed: isEnabled ? () => control.adjust(LensHeight.step) : null,
        ),
      ],
    );
  }
}
