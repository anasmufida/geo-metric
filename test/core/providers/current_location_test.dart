import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/platform/location/location_failure.dart';
import 'package:geo_metric/core/platform/location/location_source.dart';
import 'package:geo_metric/core/providers/infrastructure_providers.dart';
import 'package:geo_metric/core/providers/current_location_provider.dart';
import 'package:geo_metric/core/providers/current_location_state.dart';

import '../platform/location/fake_location_source.dart';

void main() {
  late FakeLocationSource source;
  late ProviderContainer container;
  late ProviderSubscription<CurrentLocationState> page;

  setUp(() {
    source = FakeLocationSource();
    container = ProviderContainer.test(
      overrides: [locationSourceProvider.overrideWithValue(source)],
    );
    // Tiru halaman yang sedang membaca keadaan.
    page = container.listen(currentLocationProvider, (_, _) {});
  });

  CurrentLocation notifier() =>
      container.read(currentLocationProvider.notifier);

  LocationFailure failureOf() => (page.read() as LocationFailed).failure;

  test('tidak meminta apa pun sebelum tombol ditekan', () async {
    await pumpEventQueue();
    expect(page.read(), isA<LocationIdle>());
    expect(source.calls, isEmpty);
  });

  test('izin sudah ada, dialog tidak muncul lagi', () async {
    final located = await notifier().locate();
    expect(source.calls, ['service', 'check', 'fix']);
    expect(located!.fix.latitude, -7.7);
    expect(located.fix.accuracy, 3.4);
    expect(located.isOld, isFalse);
    expect(page.read(), isA<LocationReady>());
  });

  test('izin belum ada diminta sekali lalu posisi diambil', () async {
    source.access = LocationAccess.denied;
    await notifier().locate();
    expect(source.calls, ['service', 'check', 'request', 'fix']);
    expect(page.read(), isA<LocationReady>());
  });

  test('izin ditolak tidak mengambil posisi', () async {
    source
      ..access = LocationAccess.denied
      ..answer = LocationAccess.denied;
    expect(await notifier().locate(), isNull);
    expect(failureOf(), LocationFailure.denied);
    expect(source.count('fix'), 0);
  });

  test('izin ditolak permanen tidak memunculkan dialog', () async {
    source.access = LocationAccess.deniedForever;
    await notifier().locate();
    expect(failureOf(), LocationFailure.deniedForever);
    expect(source.calls, ['service', 'check']);
  });

  test('layanan mati diperiksa sebelum izin', () async {
    source.serviceOn = false;
    await notifier().locate();
    expect(failureOf(), LocationFailure.serviceOff);
    expect(source.calls, ['service']);
  });

  for (final failure in LocationFailure.values) {
    test('galat ${failure.name} dari sumber diteruskan apa adanya', () async {
      source.result = failure;
      await notifier().locate();
      expect(failureOf(), failure);
    });
  }

  for (final (name, latitude, longitude, accuracy) in const [
    ('lintang di luar bumi', 91.0, 0.0, 3.0),
    ('bujur di luar bumi', 0.0, 181.0, 3.0),
    ('lintang bukan angka', double.nan, 0.0, 3.0),
    ('bujur tidak terhingga', 0.0, double.infinity, 3.0),
    ('akurasi negatif', 0.0, 0.0, -1.0),
    ('akurasi bukan angka', 0.0, 0.0, double.nan),
  ]) {
    test('$name ditolak', () async {
      source.result = sampleFix(
        latitude: latitude,
        longitude: longitude,
        accuracy: accuracy,
      );
      await notifier().locate();
      expect(failureOf(), LocationFailure.invalid);
      expect(page.read().last, isNull);
    });
  }

  test('akurasi yang tidak diukur tetap kosong', () async {
    source.result = sampleFix(accuracy: null);
    final located = await notifier().locate();
    expect(located!.fix.accuracy, isNull);
  });

  test('posisi lama dan lokasi perkiraan diberi tanda', () async {
    source
      ..result = sampleFix(age: const Duration(minutes: 5))
      ..approximate = true;
    final located = await notifier().locate();
    expect(located!.isOld, isTrue);
    expect(located.isApproximate, isTrue);
  });

  test('tekanan berulang hanya menjalankan satu pencarian', () async {
    source.gate = Completer();
    final first = notifier().locate();
    await pumpEventQueue();
    for (var i = 0; i < 5; i++) {
      expect(await notifier().locate(), isNull);
    }
    source.gate!.complete();
    expect(await first, isNotNull);
    expect(source.count('fix'), 1);
  });

  test('kegagalan baru mempertahankan posisi terakhir', () async {
    await notifier().locate();
    source.result = LocationFailure.timeout;
    await notifier().locate();
    expect(failureOf(), LocationFailure.timeout);
    expect(page.read().last!.fix.latitude, -7.7);
  });

  test('hasil diabaikan setelah halaman dibuang', () async {
    source.gate = Completer();
    final pending = notifier().locate();
    await pumpEventQueue();
    page.close();
    await pumpEventQueue();
    source.gate!.complete();
    expect(await pending, isNull);
    // Halaman baru mulai dari keadaan kosong.
    expect(container.read(currentLocationProvider), isA<LocationIdle>());
  });

  test('dua halaman menerima satu posisi dari satu pengambilan', () async {
    final other = container.listen(currentLocationProvider, (_, _) {});
    await notifier().locate();
    expect(identical(page.read(), other.read()), isTrue);
    expect(source.count('fix'), 1);
  });

  testWidgets('posisi baru berubah menjadi lama setelah batas umurnya', (
    tester,
  ) async {
    await notifier().locate();
    await tester.pump(CurrentLocation.oldAfter - const Duration(seconds: 5));
    expect(page.read().last!.isOld, isFalse);
    await tester.pump(const Duration(seconds: 6));
    expect(page.read(), isA<LocationReady>());
    expect(page.read().last!.isOld, isTrue);
    // Menandai umur tidak mengambil posisi lagi.
    expect(source.count('fix'), 1);
  });

  test('tulisan mutu membedakan baru, perkiraan, dan lama', () {
    LocatedFix located({bool isApproximate = false, bool isOld = false}) =>
        LocatedFix(
          fix: sampleFix(),
          isApproximate: isApproximate,
          isOld: isOld,
        );
    expect(located().describe('Lokasi saya'), 'Lokasi saya · ± 3,4 m');
    expect(
      located(isApproximate: true).describe('Lokasi saya'),
      'Lokasi perkiraan · ± 3,4 m',
    );
    expect(
      located(isOld: true).describe('Lokasi saya'),
      'Posisi lama · ± 3,4 m',
    );
    expect(located().isReliable, isTrue);
    expect(located(isOld: true).isReliable, isFalse);
  });

  group('kembali dari pengaturan', () {
    test('izin yang sudah aktif menghapus pesan tanpa mencari', () async {
      source.access = LocationAccess.deniedForever;
      await notifier().locate();
      source.calls.clear();
      source.access = LocationAccess.granted;
      await notifier().refresh();
      expect(page.read(), isA<LocationIdle>());
      expect(source.calls, ['service', 'check']);
    });

    test('izin yang belum berubah tetap menampilkan pesan', () async {
      source.access = LocationAccess.deniedForever;
      await notifier().locate();
      await notifier().refresh();
      expect(failureOf(), LocationFailure.deniedForever);
    });

    test('tidak memeriksa apa pun jika tidak ada masalah izin', () async {
      source.result = LocationFailure.timeout;
      await notifier().locate();
      source.calls.clear();
      await notifier().refresh();
      expect(source.calls, isEmpty);
    });

    test('membuka pengaturan yang sesuai', () async {
      await notifier().openSettings(LocationFailure.serviceOff);
      await notifier().openSettings(LocationFailure.deniedForever);
      expect(source.calls, ['location settings', 'app settings']);
    });

    test('pengaturan yang gagal dibuka dilaporkan', () async {
      source.settingsFailure = LocationFailure.platform;
      await notifier().openSettings(LocationFailure.deniedForever);
      expect(failureOf(), LocationFailure.platform);
    });
  });
}
