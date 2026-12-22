import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/shared/widgets/feedback/status_banner.dart';
import 'package:geo_metric/shared/widgets/map/map_footer.dart';

import '../widget_tester_helper.dart';

void main() {
  MapFooter footer({
    String? message,
    bool isMapEmpty = false,
    VoidCallback? onRetry,
    Widget? notice,
  }) => MapFooter(
    attribution: 'Kredit',
    credit: 'Penjelasan lisensi',
    creditUrl: 'example.com/lisensi',
    message: message,
    isMapEmpty: isMapEmpty,
    onRetry: onRetry,
    notice: notice,
  );

  testWidgets('kredit tampil dan menjelaskan sumbernya', (tester) async {
    await tester.show(footer());
    expect(find.byType(StatusBanner), findsNothing);
    await tester.tap(find.text('Kredit'));
    await tester.pumpAndSettle();
    expect(find.text('Penjelasan lisensi'), findsOneWidget);
    expect(find.text('example.com/lisensi'), findsOneWidget);
  });

  testWidgets('jenis pesan mengikuti keadaan peta', (tester) async {
    void retry() {}
    for (final (isMapEmpty, onRetry, tone) in [
      (false, null, StatusTone.info),
      (false, retry, StatusTone.warning),
      (true, retry, StatusTone.error),
    ]) {
      await tester.show(
        footer(message: 'Pesan', isMapEmpty: isMapEmpty, onRetry: onRetry),
      );
      expect(tester.widget<StatusBanner>(find.byType(StatusBanner)).tone, tone);
    }
  });

  testWidgets('pesan halaman berada di atas pesan peta', (tester) async {
    await tester.show(footer(message: 'Peta', notice: const Text('Lokasi')));
    expect(
      tester.getBottomLeft(find.text('Lokasi')).dy,
      lessThan(tester.getTopLeft(find.text('Peta')).dy),
    );
  });
}
