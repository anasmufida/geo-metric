import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/map/basemap.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/icons/app_icon.dart';
import '../../../../shared/widgets/sheets/app_bottom_sheet.dart';

// Sheet untuk memilih peta dasar.
class HomeBasemapSheet extends StatefulWidget {
  // Daftar peta, pilihan sekarang, dan kunci wajib dikirim.
  const HomeBasemapSheet({
    super.key,
    required this.options,
    required this.selected,
    required this.esriApiKey,
  });

  // Peta dasar yang ditawarkan, berurutan dari atas.
  final List<BasemapType> options;

  // Peta dasar yang sedang tampil.
  final BasemapType selected;

  // Kunci Esri, menentukan apakah citra Esri bisa dipilih.
  final String esriApiKey;

  // Membuka sheet. Hasilnya null jika ditutup tanpa menekan Terapkan.
  static Future<BasemapType?> show(
    BuildContext context, {
    required List<BasemapType> options,
    required BasemapType selected,
    required String esriApiKey,
  }) => AppBottomSheet.show<BasemapType>(
    context: context,
    builder: (_) => HomeBasemapSheet(
      options: options,
      selected: selected,
      esriApiKey: esriApiKey,
    ),
  );

  // Membuat tempat menyimpan pilihan sementara.
  @override
  State<HomeBasemapSheet> createState() => _HomeBasemapSheetState();
}

class _HomeBasemapSheetState extends State<HomeBasemapSheet> {
  // Pilihan sementara, baru dipakai setelah Terapkan ditekan.
  late BasemapType _draft = widget.selected;

  // Menyusun isi sheet.
  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: 'Peta dasar',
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
            for (final (index, type) in widget.options.indexed) ...[
              if (index > 0) const Divider(height: 1, color: AppColors.divider),
              _BasemapRow(
                type: type,
                selected: type == _draft,
                // Peta yang belum tersedia tidak bisa dipilih.
                onTap: type.isAvailable(widget.esriApiKey)
                    ? () => setState(() => _draft = type)
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Satu baris pilihan peta dasar.
class _BasemapRow extends StatelessWidget {
  // Semua data wajib dikirim.
  const _BasemapRow({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  // Peta dasar pada baris ini.
  final BasemapType type;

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
                          // Nama peta dasar.
                          Text(
                            type.label,
                            style: text.bodyLarge?.copyWith(
                              color: onTap == null
                                  ? AppColors.muted
                                  : AppColors.ink,
                            ),
                          ),
                          // Alasan baris tidak bisa dipilih.
                          if (onTap == null)
                            Text(
                              'Belum tersedia, perlu kunci ArcGIS',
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
