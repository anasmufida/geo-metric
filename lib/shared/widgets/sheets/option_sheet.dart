import 'package:flutter/material.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../buttons/app_button.dart';
import '../cards/app_card.dart';
import '../icons/app_icon.dart';
import 'app_bottom_sheet.dart';

// Satu pilihan di dalam sheet.
class SheetOption<T> {
  // Nilai dan nama wajib dikirim.
  const SheetOption({
    required this.value,
    required this.label,
    this.unavailableReason,
  });

  // Nilai yang dikembalikan jika dipilih.
  final T value;

  // Nama yang tampil.
  final String label;

  // Alasan pilihan terkunci. Null jika bisa dipilih.
  final String? unavailableReason;
}

// Sheet untuk memilih satu dari beberapa pilihan.
class OptionSheet<T> extends StatefulWidget {
  // Semua data wajib dikirim.
  const OptionSheet({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
  });

  // Judul sheet.
  final String title;

  // Daftar pilihan, berurutan dari atas.
  final List<SheetOption<T>> options;

  // Nilai yang sedang dipakai.
  final T selected;

  // Membuka sheet. Hasilnya null jika ditutup tanpa menekan Terapkan.
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<SheetOption<T>> options,
    required T selected,
  }) => AppBottomSheet.show<T>(
    context: context,
    builder: (_) =>
        OptionSheet<T>(title: title, options: options, selected: selected),
  );

  // Membuat tempat menyimpan pilihan sementara.
  @override
  State<OptionSheet<T>> createState() => _OptionSheetState<T>();
}

class _OptionSheetState<T> extends State<OptionSheet<T>> {
  // Pilihan sementara, baru dipakai setelah Terapkan ditekan.
  late T _draft = widget.selected;

  // Menyusun isi sheet.
  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: widget.title,
      primaryAction: AppButton(
        label: 'Terapkan',
        // Kirim pilihan ke halaman pembuka.
        onPressed: () => AppBottomSheet.close(context, _draft),
      ),
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s4,
        ),
        child: Column(
          children: [
            // Garis pemisah hanya di antara pilihan.
            for (final (index, option) in widget.options.indexed) ...[
              if (index > 0) const Divider(height: 1, color: AppColors.divider),
              _OptionRow(
                option: option,
                selected: option.value == _draft,
                // Pilihan yang terkunci tidak bisa dipilih.
                onTap: option.unavailableReason == null
                    ? () => setState(() => _draft = option.value)
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Satu baris pilihan.
class _OptionRow extends StatelessWidget {
  // Semua data wajib dikirim.
  const _OptionRow({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  // Pilihan pada baris ini.
  final SheetOption<Object?> option;

  // Status pilihan.
  final bool selected;

  // Aksi saat ditekan. Jika null, baris tidak bisa dipilih.
  final VoidCallback? onTap;

  // Menyusun satu baris.
  @override
  Widget build(BuildContext context) {
    // Ambil gaya teks dari tema.
    final text = Theme.of(context).textTheme;
    // Satukan nama, status, dan aksi menjadi satu bacaan.
    return MergeSemantics(
      child: Semantics(
        // Beri tahu pembaca layar bahwa hanya satu yang bisa dipilih.
        inMutuallyExclusiveGroup: true,
        checked: selected,
        enabled: onTap != null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.thumbnail),
            child: ConstrainedBox(
              // Tinggi terkecil agar mudah ditekan.
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
                child: Row(
                  spacing: AppSpacing.s12,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Nama pilihan.
                          Text(
                            option.label,
                            style: text.bodyLarge?.copyWith(
                              color: onTap == null
                                  ? AppColors.muted
                                  : AppColors.ink,
                            ),
                          ),
                          // Alasan baris tidak bisa dipilih.
                          if (option.unavailableReason case final reason?)
                            Text(
                              reason,
                              style: text.bodySmall?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Tanda pilihan. Baris yang tidak tersedia tanpa tanda.
                    if (onTap != null)
                      AppIcon(
                        icon: selected
                            ? AppIcons.checkCircleLinear
                            : AppIcons.circleLinear,
                        size: AppSizes.iconMedium,
                        color: AppColors.ink,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
