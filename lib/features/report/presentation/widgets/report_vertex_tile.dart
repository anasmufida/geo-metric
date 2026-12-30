import 'package:flutter/material.dart';

import '../../../../core/text/measure_text.dart';
import '../../../../shared/widgets/cards/app_list_tile.dart';
import '../../domain/models/report_snapshot.dart';
import '../../report_text.dart';

// Baris satu sudut: letak, meter TM-3, sisi, dan akurasinya.
class ReportVertexTile extends StatelessWidget {
  // Kedua data wajib dikirim.
  const ReportVertexTile({
    super.key,
    required this.vertex,
    required this.nextNumber,
  });

  // Sudut yang ditampilkan.
  final ReportVertex vertex;

  // Nomor sudut di ujung sisi. Sudut terakhir kembali ke nomor 1.
  final int nextNumber;

  // Menyusun baris.
  @override
  Widget build(BuildContext context) {
    final position = vertex.position;
    final projected = vertex.projected;
    final accuracy = sourceAccuracyText(vertex.source);
    final source = sourceText(vertex.source);
    return AppListTile(
      title:
          '${vertex.number}  ·  ${degreeText(position.latitude)}, '
          '${degreeText(position.longitude)}',
      subtitle:
          'T ${metersText(projected.easting)}  ·  '
          'U ${metersText(projected.northing)}',
      meta: [
        'Ke titik $nextNumber: ${lengthText(vertex.sideLength)}',
        source,
        // Sudut manual tidak perlu menyebut Manual dua kali.
        if (accuracy != source) accuracy,
      ].join('  ·  '),
    );
  }
}
