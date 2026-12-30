import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/features/parcel/domain/models/draft_check.dart';
import 'package:geo_metric/features/parcel/domain/models/new_parcel.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_method.dart';
import 'package:geo_metric/features/parcel/domain/models/polygon_draft.dart';
import 'package:geo_metric/features/parcel/domain/models/vertex_source.dart';
import 'package:geo_metric/features/parcel/presentation/providers/parcel_draft_provider.dart';

import '../geotag/sample_photos.dart';
import 'grid_fixture.dart';

void main() {
  const manual = ManualSource();
  // Foto di C'(100, 80), dua puluh meter di barat sudut C.
  final photo = candidateAt(1, grid(100, 80));
  final source = sourceOf(1);

  late ProviderContainer container;
  setUp(() {
    container = ProviderContainer.test();
    container.listen(parcelDraftProvider, (_, _) {});
    final drafts = container.read(parcelDraftProvider.notifier);
    gridParcel.forEach(drafts.add);
  });

  PolygonDraft draft() => container.read(parcelDraftProvider);
  ParcelDraftController drafts() =>
      container.read(parcelDraftProvider.notifier);
  DraftMeasured measured() => draft().check as DraftMeasured;
  List<VertexSource> sources() => [
    for (final vertex in draft().vertices) vertex.source,
  ];

  // Menempelkan satu sudut lalu menerapkannya.
  void snap(int vertexId, {int number = 1, double east = 100}) => drafts()
    ..openEditor(vertexId)
    ..snapTo(candidateAt(number, grid(east, 80)))
    ..applyEdit();

  test('hanya sudut terpilih yang berubah, ukurannya dihitung ulang', () {
    expect(measured().area, closeTo(9600, 1e-4));
    snap(3);
    expect([for (final v in draft().vertices) v.id], [1, 2, 3, 4]);
    expect(
      [for (final v in draft().vertices) v.position],
      [gridParcel[0], gridParcel[1], photo.position, gridParcel[3]],
    );
    expect(sources(), [manual, manual, source, manual]);
    expect(measured().area, closeTo(8800, 1e-4));
    // 120 + akar 6800 + 100 + 80.
    expect(measured().perimeter, closeTo(382.462112512353, 1e-5));
  });

  test('urungkan mengembalikan letak, asal, dan ukuran', () {
    snap(3);
    drafts().undo();
    expect(draft().vertices[2].position, gridParcel[2]);
    expect(sources(), everyElement(manual));
    expect(measured().area, closeTo(9600, 1e-4));
    expect(measured().perimeter, closeTo(400, 1e-6));
  });

  test('pratinjau sudah diukur, dan batal tidak meninggalkan jejak', () {
    final before = draft();
    drafts()
      ..openEditor(3)
      ..snapTo(photo);
    expect(measured().area, closeTo(8800, 1e-4));
    expect(draft().movedDistance, closeTo(20, 1e-5));
    expect(draft().committed[2].source, manual);
    drafts().cancelEdit();
    expect(draft().committed[2].position, before.committed[2].position);
    expect(sources(), everyElement(manual));
    expect(draft().history.length, before.history.length);
  });

  test('menutup pemilihan foto mengembalikan pratinjau sebelumnya', () {
    drafts()
      ..openEditor(3)
      ..moveTo(grid(110, 80));
    final typed = draft().edit!;
    drafts()
      ..snapTo(photo)
      ..restoreEdit(typed);
    expect(draft().edit!.position, grid(110, 80));
    expect(draft().edit!.source, manual);
  });

  test('menggeser sudut foto menjadikannya manual, urungkan memulihkan', () {
    snap(3);
    drafts()
      ..startDrag(3)
      ..moveTo(grid(115, 80))
      ..endDrag();
    expect(sources()[2], manual);
    drafts().undo();
    expect(sources()[2], source);
    expect(draft().vertices[2].position, photo.position);
  });

  test('kembali ke letak semula tetap memakai asal foto', () {
    snap(3);
    final history = draft().history.length;
    drafts()
      ..openEditor(3)
      ..moveTo(grid(115, 80))
      ..moveTo(photo.position)
      ..applyEdit();
    expect(sources()[2], source);
    expect(draft().history.length, history);
  });

  test('asal berubah walaupun letaknya persis sama', () {
    drafts()
      ..openEditor(3)
      ..snapTo(candidateAt(2, gridParcel[2]))
      ..applyEdit();
    expect(sources()[2], sourceOf(2));
    expect(measured().area, closeTo(9600, 1e-4));
    drafts().undo();
    expect(sources()[2], manual);
  });

  test('dari foto ke foto lain', () {
    snap(3);
    snap(3, number: 2, east: 110);
    expect(sources()[2], sourceOf(2));
    drafts().undo();
    expect(sources()[2], source);
  });

  test('foto yang dipakai sudut lain ditolak', () {
    snap(3);
    drafts()
      ..openEditor(4)
      ..snapTo(photo);
    expect(draft().edit!.position, gridParcel[3]);
    expect(draft().edit!.source, manual);
    // Setelah sudut pertamanya dilepas, fotonya bisa dipakai lagi.
    drafts()
      ..cancelEdit()
      ..undo();
    snap(4);
    expect(sources(), [manual, manual, manual, source]);
  });

  test('tanpa sudut terpilih tidak terjadi apa-apa', () {
    final before = draft();
    drafts().snapTo(photo);
    expect(draft(), same(before));
  });

  test('bentuk yang rusak tidak diperbaiki diam-diam', () {
    drafts()
      ..openEditor(3)
      ..snapTo(candidateAt(1, grid(60, -40)))
      ..applyEdit();
    expect(draft().check, isA<DraftRejected>());
    drafts().undo();
    expect(draft().check, isA<DraftMeasured>());
    // Dua foto di letak yang sama juga ditolak pemeriksa bentuk.
    drafts()
      ..openEditor(3)
      ..snapTo(candidateAt(1, gridParcel[1]))
      ..applyEdit();
    expect(draft().check, isA<DraftRejected>());
  });

  test('foto di luar wilayah hitung tidak menghasilkan ukuran', () {
    drafts()
      ..openEditor(3)
      ..snapTo(
        candidateAt(1, deviceFix(latitude: 37, longitude: -122).position),
      )
      ..applyEdit();
    expect(draft().check, isA<DraftFailed>());
  });

  test('cara bidang tetap Gambar Manual walaupun semua sudut dari foto', () {
    for (var id = 1; id <= 4; id++) {
      drafts()
        ..openEditor(id)
        ..snapTo(candidateAt(id, gridParcel[id - 1]))
        ..applyEdit();
    }
    expect(draft().photoCount, 4);
    final parcel = NewParcel(
      id: 'a',
      name: 'Kebun',
      method: ParcelMethod.manual,
      corners: draft().corners,
    );
    expect(parcel.method, ParcelMethod.manual);
    // Asal sudut tidak otomatis menjadi dokumentasi.
    expect(parcel.documentation, isEmpty);
  });
}
