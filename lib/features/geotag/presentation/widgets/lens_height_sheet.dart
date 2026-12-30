import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/text/measure_text.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/sheets/app_bottom_sheet.dart';
import '../../domain/models/offset_assessment.dart';
import '../offset_text.dart';
import '../providers/lens_height_provider.dart';

// Sheet isian tinggi lensa dari tanah.
class LensHeightSheet extends ConsumerStatefulWidget {
  // Dibuka lewat show.
  const LensHeightSheet._();

  // Membuka sheet. Tinggi baru langsung tersimpan di sesi kamera.
  static Future<void> show(BuildContext context) => AppBottomSheet.show<void>(
    context: context,
    builder: (_) => const LensHeightSheet._(),
  );

  // Membuat tempat menyimpan isian.
  @override
  ConsumerState<LensHeightSheet> createState() => _LensHeightSheetState();
}

class _LensHeightSheetState extends ConsumerState<LensHeightSheet> {
  // Isi kolom, dimulai dari tinggi sekarang.
  late final _height = TextEditingController(
    text: numberText(ref.read(lensHeightProvider).meters, 2, keepsZeros: true),
  );

  // Tanda isian terakhir ditolak.
  var _isRejected = false;

  // Lepaskan isi kolom.
  @override
  void dispose() {
    _height.dispose();
    super.dispose();
  }

  // Memeriksa isian, lalu menutup sheet jika diterima.
  void _submit() {
    final meters = parseHeight(_height.text);
    if (meters != null && ref.read(lensHeightProvider.notifier).set(meters)) {
      AppBottomSheet.close(context);
    } else {
      setState(() => _isRejected = true);
    }
  }

  // Menyusun sheet.
  @override
  Widget build(BuildContext context) => AppBottomSheet(
    title: 'Tinggi HP',
    description:
        'Ukur tegak lurus dari tanah ke lensa kamera saat HP '
        'dipegang untuk membidik.',
    primaryAction: AppButton(label: 'Pakai tinggi ini', onPressed: _submit),
    secondaryAction: AppButton(
      label: 'Batal',
      variant: AppButtonVariant.text,
      onPressed: () => AppBottomSheet.close(context),
    ),
    child: AppTextField(
      controller: _height,
      label: 'Meter',
      icon: AppIcons.rulerAngularLinear,
      hint: '1,50',
      autocorrect: false,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.done,
      errorText: _isRejected ? offsetIssueText(OffsetIssue.badHeight) : null,
      onChanged: (_) {
        if (_isRejected) setState(() => _isRejected = false);
      },
      onSubmitted: (_) => _submit(),
    ),
  );
}
