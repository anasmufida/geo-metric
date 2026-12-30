import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/text/measure_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/feedback/status_banner.dart';
import '../../domain/location_link.dart';
import '../../domain/models/qr_matrix.dart';
import '../../domain/models/report_snapshot.dart';
import '../../report_text.dart';
import '../providers/report_providers.dart';

// Kartu kode QR yang membuka letak bidang di Google Maps.
class LocationQrCard extends ConsumerWidget {
  // Laporan wajib dikirim.
  const LocationQrCard({super.key, required this.report});

  // Laporan yang letaknya dibuka.
  final ReportSnapshot report;

  // Sisi kode QR.
  static const _size = 112.0;

  // Menyusun kode di samping keterangannya.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final QrMatrix qr;
    try {
      qr = ref.watch(qrEncoderProvider)(mapsLink(report.center.navigation));
    } on QrTooLong {
      return const StatusBanner(
        tone: StatusTone.warning,
        message: 'Kode QR tidak bisa dibuat untuk letak ini.',
      );
    }
    final text = Theme.of(context).textTheme;
    final point = report.center.navigation;
    return AppCard(
      child: Row(
        spacing: AppSpacing.s16,
        children: [
          Semantics(
            label: 'Kode QR untuk membuka letak bidang di Google Maps',
            image: true,
            child: CustomPaint(
              size: const Size.square(_size),
              painter: _QrPainter(qr),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s4,
              children: [
                Text('Buka di Google Maps', style: text.titleMedium),
                Text(navigationText(report), style: text.bodySmall),
                Text(
                  '${degreeText(point.latitude)}, '
                  '${degreeText(point.longitude)}',
                  style: text.bodySmall?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Penggambar kotak kode QR beserta tepi putihnya.
class _QrPainter extends CustomPainter {
  _QrPainter(this.qr);

  // Kode yang digambar.
  final QrMatrix qr;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / qr.side;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final path = Path();
    for (final (x, y, length) in qr.runs) {
      path.addRect(Rect.fromLTWH(x * unit, y * unit, length * unit, unit));
    }
    // Tepi tajam lebih mudah dibaca kamera.
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.qr.data != qr.data;
}
