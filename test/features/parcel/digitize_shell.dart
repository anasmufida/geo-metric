import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/geospatial/models/geographic_coordinate.dart';
import 'package:geo_metric/features/parcel/domain/models/polygon_draft.dart';
import 'package:geo_metric/features/parcel/presentation/pages/parcel_digitize_page.dart';
import 'package:geo_metric/features/parcel/presentation/providers/parcel_draft_provider.dart';
import 'package:geo_metric/shared/widgets/buttons/app_button.dart';

import '../geotag/photo_shell.dart';
import '../geotag/sample_photos.dart';
import 'grid_fixture.dart';

// Aplikasi utuh dengan titik foto di petak contoh, dibuka di Gambar Manual.
class DigitizeShell {
  DigitizeShell(this.tester) : shell = PhotoShell(tester);

  final WidgetTester tester;
  final PhotoShell shell;

  // Menyimpan foto di letak yang diminta, lalu membuka aplikasi.
  Future<void> open(
    List<GeographicCoordinate> photos, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    for (final (index, position) in photos.indexed) {
      await shell.repository.save(photoAt(index + 1, position), sampleImage);
    }
    await shell.open(size: size, textScale: textScale);
  }

  // Menggambar persegi panjang contoh di Gambar Manual.
  Future<void> draw() async {
    await shell.tapText('Buat Bidang');
    await shell.tapText('Gambar Manual');
    gridParcel.forEach(drafts.add);
    await tester.pumpAndSettle();
  }

  ParcelDraftController get drafts =>
      _container.read(parcelDraftProvider.notifier);
  PolygonDraft get draft => _container.read(parcelDraftProvider);
  ProviderContainer get _container => ProviderScope.containerOf(
    tester.element(find.byType(ParcelDigitizePage, skipOffstage: false)),
  );

  // Membuka Tempel ke foto untuk satu sudut dan menampilkan semua foto.
  Future<void> openSnap(int vertexId) async {
    drafts.openEditor(vertexId);
    await tester.pumpAndSettle();
    await shell.tapText('Tempel ke foto');
    if (find.bySemanticsLabel(showAll).evaluate().isNotEmpty) {
      await shell.tapLabel(showAll);
    }
  }

  // Tombol peta untuk menampilkan semua foto.
  static const showAll = 'Tampilkan semua titik foto';

  // Penanda satu foto, apa pun keadaannya.
  Finder pin(int number) =>
      find.bySemanticsLabel(RegExp('^Titik foto $number \\(nomor $number\\)'));

  // Meninjau, memberi nama, lalu menyimpan bidang.
  Future<void> save() async {
    await shell.tapText('Simpan bidang');
    await tester.enterText(find.byType(TextField), 'Kebun Uji');
    await shell.tapText('Simpan bidang');
  }

  // Tanda tombol utama bisa ditekan.
  bool isEnabled(String label) =>
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, label))
          .onPressed !=
      null;
}
