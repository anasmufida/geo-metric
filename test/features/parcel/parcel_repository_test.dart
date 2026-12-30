import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/database/app_database.dart';
import 'package:geo_metric/core/geospatial/geometry/simple_polygon.dart';
import 'package:geo_metric/core/geospatial/measurement/polygon_area.dart';
import 'package:geo_metric/core/geospatial/measurement/polygon_perimeter.dart';
import 'package:geo_metric/core/geospatial/projection/tm3_transformer.dart';
import 'package:geo_metric/features/parcel/data/repositories/drift_parcel_repository.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel.dart';
import 'package:geo_metric/features/parcel/domain/models/parcel_failure.dart';

import '../../core/database/test_database.dart';
import 'saved_parcels.dart';

void main() {
  late AppDatabase database;
  late DriftParcelRepository repository;
  late DateTime now;
  setUp(() {
    now = DateTime.utc(2026, 12, 28, 7, 30);
    database = openMemoryDatabase();
    repository = DriftParcelRepository(database, clock: () => now);
  });

  Future<Parcel?> read(String id) => repository.watchById(id).first;
  Future<List<String>> names() async => [
    for (final parcel in await repository.watchSummaries().first) parcel.name,
  ];

  // Memastikan tidak ada baris yang tertinggal.
  Future<void> expectEmpty() async {
    expect(await count(database, 'parcels'), 0);
    expect(await count(database, 'parcel_vertices'), 0);
  }

  group('menyimpan dan membaca', () {
    test('semua angka kembali persis tanpa pembulatan', () async {
      final parcel = newParcel();
      await repository.save(parcel);
      final saved = (await read('a'))!;
      expect(saved.vertices, rectangle);
      final ParcelSummary(:measurement) = saved.summary;
      expect(measurement.area, parcel.measurement.area);
      expect(measurement.perimeter, parcel.measurement.perimeter);
      expect(measurement.zone, parcel.measurement.zone);
      expect(measurement.isCurrent, isTrue);
      expect(saved.summary.vertexCount, 4);
      expect(saved.summary.createdAt, now);
      expect(saved.summary.createdAt.isUtc, isTrue);
      expect(saved.summary.updatedAt, now);
    });

    test('mengukur ulang sudut tersimpan memberi hasil yang sama', () async {
      await repository.save(newParcel());
      final saved = (await read('a'))!;
      final projected = Tm3Transformer.projectVertices(saved.vertices);
      final check = SimplePolygon.check(projected.vertices) as ValidPolygon;
      expect(polygonArea(check.polygon), saved.summary.measurement.area);
      expect(
        polygonPerimeter(check.polygon),
        saved.summary.measurement.perimeter,
      );
      expect(saved.summary.measurement.area, closeTo(9600, 1e-6));
      expect(toHectares(saved.summary.measurement.area), closeTo(0.96, 1e-9));
      expect(saved.summary.measurement.perimeter, closeTo(400, 1e-8));
    });

    test('daftar dimulai dari yang terbaru, dengan urutan tetap', () async {
      await repository.save(newParcel(id: 'a', name: 'Lama'));
      now = now.add(const Duration(minutes: 1));
      await repository.save(newParcel(id: 'b', name: 'Baru B'));
      await repository.save(newParcel(id: 'c', name: 'Baru C'));
      expect(await names(), ['Baru C', 'Baru B', 'Lama']);
      final all = await repository.watchAll().first;
      expect([for (final p in all) p.summary.id], ['c', 'b', 'a']);
      expect([for (final p in all) p.vertices.length], [4, 4, 4]);
    });

    test('bidang yang tidak ada bernilai null', () async {
      expect(await read('x'), isNull);
    });

    test('percobaan ulang dengan identitas sama tidak menggandakan', () async {
      await repository.save(newParcel());
      await repository.save(newParcel());
      await Future.wait([
        repository.save(newParcel(id: 'b')),
        repository.save(newParcel(id: 'b')),
      ]);
      expect(await count(database, 'parcels'), 2);
      expect(await count(database, 'parcel_vertices'), 8);
    });

    test('data tetap ada setelah database ditutup dan dibuka', () async {
      final file = temporaryDatabaseFile();
      final first = AppDatabase(NativeDatabase(file));
      final parcel = newParcel();
      await DriftParcelRepository(first).save(parcel);
      await first.close();
      final second = AppDatabase(NativeDatabase(file));
      addTearDown(second.close);
      final saved = await DriftParcelRepository(second).watchById('a').first;
      expect(saved!.vertices, rectangle);
      expect(saved.summary.measurement.area, parcel.measurement.area);
    });
  });

  group('kegagalan di tengah penyimpanan', () {
    for (final (name, event, condition) in const [
      ('baris bidang', 'INSERT ON main.parcels', null),
      ('sudut pertama', 'INSERT ON main.parcel_vertices', 'NEW.sequence = 0'),
      ('sudut di tengah', 'INSERT ON main.parcel_vertices', 'NEW.sequence = 2'),
    ]) {
      test('$name gagal, tidak ada baris yang tertinggal', () async {
        final updates = <int>[];
        final listener = repository.watchSummaries().listen(
          (parcels) => updates.add(parcels.length),
        );
        addTearDown(listener.cancel);
        await pumpEventQueue();
        await failOn(database, event, when: condition);
        await expectLater(
          repository.save(newParcel()),
          throwsA(isA<ParcelFailure>()),
        );
        await pumpEventQueue();
        await expectEmpty();
        // Halaman tidak pernah diberi tahu tentang bidang yang gagal.
        expect(updates, everyElement(0));

        await stopFailing(database);
        await repository.save(newParcel());
        await pumpEventQueue();
        expect(updates.last, 1);
        expect((await read('a'))!.vertices, hasLength(4));
      });
    }

    test('nama gagal diganti, nama lama tetap', () async {
      await repository.save(newParcel());
      await failOn(database, 'UPDATE ON main.parcels');
      await expectLater(
        repository.rename('a', 'Baru'),
        throwsA(isA<ParcelFailure>()),
      );
      expect(await names(), ['Kebun Sleman']);
    });

    test('gagal dihapus, bidang dan sudutnya tetap', () async {
      await repository.save(newParcel());
      await failOn(database, 'DELETE ON main.parcels');
      await expectLater(repository.delete('a'), throwsA(isA<ParcelFailure>()));
      expect((await read('a'))!.vertices, hasLength(4));
    });
  });

  group('mengubah nama', () {
    test('hanya nama dan waktu ubah yang berganti', () async {
      await repository.save(newParcel());
      final before = (await read('a'))!;
      now = now.add(const Duration(hours: 1));
      await repository.rename('a', '  Kebun Utara ');
      final after = (await read('a'))!;
      expect(after.summary.name, 'Kebun Utara');
      expect(after.summary.updatedAt, now);
      expect(after.summary.createdAt, before.summary.createdAt);
      expect(after.vertices, before.vertices);
      expect(after.summary.measurement.area, before.summary.measurement.area);
      expect(
        after.summary.measurement.perimeter,
        before.summary.measurement.perimeter,
      );
    });

    test('jam HP yang mundur tidak menggagalkan perubahan', () async {
      await repository.save(newParcel());
      final created = now;
      now = now.subtract(const Duration(days: 1));
      await repository.rename('a', 'Baru');
      expect((await read('a'))!.summary.updatedAt, created);
    });

    test('nama kosong dan bidang yang hilang ditolak', () async {
      await repository.save(newParcel());
      await expectLater(
        repository.rename('a', ' '),
        throwsA(ParcelFailure.emptyName),
      );
      await expectLater(
        repository.rename('x', 'Baru'),
        throwsA(ParcelFailure.notFound),
      );
      expect(await names(), ['Kebun Sleman']);
    });
  });

  test('menghapus satu bidang memberi tahu semua pemantau', () async {
    await repository.save(newParcel());
    await repository.save(newParcel(id: 'b', name: 'Lain'));
    final detail = <Parcel?>[];
    final list = <int>[];
    final listeners = [
      repository.watchById('a').listen(detail.add),
      repository.watchSummaries().listen((p) => list.add(p.length)),
    ];
    addTearDown(() => Future.wait([for (final l in listeners) l.cancel()]));
    await pumpEventQueue();
    await repository.delete('a');
    await pumpEventQueue();
    expect(detail.first, isNotNull);
    expect(detail.last, isNull);
    expect(list, [2, 1]);
    expect(await count(database, 'parcel_vertices'), 4);
    // Bidang yang sudah tidak ada dianggap berhasil dihapus.
    await repository.delete('a');
  });

  group('data yang tidak lengkap', () {
    setUp(() => repository.save(newParcel()));

    for (final (name, sql) in const [
      (
        'sudut hilang di tengah',
        'DELETE FROM parcel_vertices WHERE sequence=1',
      ),
      ('tinggal dua sudut', 'DELETE FROM parcel_vertices WHERE sequence>1'),
      ('tanpa sudut', 'DELETE FROM parcel_vertices'),
      ('cara belum didukung', "UPDATE parcels SET method = 'photo'"),
    ]) {
      test('$name dilaporkan, bukan ditebak', () async {
        await database.customStatement(sql);
        await expectLater(read('a'), throwsA(ParcelFailure.damaged));
      });
    }

    test('versi rumus lain tetap dibaca apa adanya', () async {
      await database.customStatement(
        "UPDATE parcels SET calc_version = 'lama'",
      );
      final measurement = (await read('a'))!.summary.measurement;
      expect(measurement.isCurrent, isFalse);
      expect(measurement.version, 'lama');
      expect(measurement.area, closeTo(9600, 1e-6));
    });
  });
}
