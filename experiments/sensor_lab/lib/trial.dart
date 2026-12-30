import 'dart:math';

import 'orientation_math.dart';
import 'sensor_feed.dart';

// Jenis percobaan beserta satuan nilai acuannya.
enum Experiment {
  axes('A Sumbu', null),
  still('B Diam', null),
  angle('C Sudut', '°'),
  distance('D Jarak', 'm'),
  heading('E Arah', '°'),
  motion('F Gerak', null);

  const Experiment(this.label, this.unit);

  // Nama di layar.
  final String label;

  // Satuan acuan. Kosong berarti tidak butuh acuan.
  final String? unit;
}

// Ringkasan satu kelompok angka.
class Stats {
  // Kelompok kosong tidak punya ringkasan.
  factory Stats(List<double> values) {
    final sorted = [...values]..sort();
    final n = sorted.length;
    final mean = sorted.reduce((a, b) => a + b) / n;
    final squares = sorted.fold(0.0, (sum, v) => sum + pow(v - mean, 2));
    return Stats._(
      mean: mean,
      median: n.isOdd
          ? sorted[n ~/ 2]
          : (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2,
      // Pembagi n - 1 karena datanya hanya contoh.
      deviation: n < 2 ? 0 : sqrt(squares / (n - 1)),
      lowest: sorted.first,
      highest: sorted.last,
    );
  }

  const Stats._({
    required this.mean,
    required this.median,
    required this.deviation,
    required this.lowest,
    required this.highest,
  });

  final double mean;
  final double median;
  final double deviation;
  final double lowest;
  final double highest;

  // Selisih nilai tertinggi dan terendah.
  double get spread => highest - lowest;
}

// Satu rekaman beberapa detik.
class Trial {
  const Trial({
    required this.number,
    required this.experiment,
    required this.readings,
    required this.height,
    required this.note,
    this.reference,
    this.declination,
    this.gridOffset,
    this.gpsAccuracy,
  });

  final int number;
  final Experiment experiment;

  // Semua bacaan, tanpa ada yang dibuang.
  final List<Reading> readings;

  // Tinggi lensa dari tanah dalam meter, diukur dengan meteran.
  final double height;

  // Keterangan bebas, misalnya "dekat mobil".
  final String note;

  // Nilai dari alat ukur lain.
  final double? reference;

  // Koreksi arah yang berlaku saat merekam.
  final double? declination;
  final double? gridOffset;

  // Akurasi GPS HP dalam meter.
  final double? gpsAccuracy;

  // Asal sudut: orientasi gabungan atau accelerometer saja.
  String get source =>
      readings.first.attitude == null ? 'accelerometer' : 'gabungan';

  Stats get depression => Stats([for (final r in readings) r.depression]);

  // Kemiringan menurut accelerometer, sebagai pembanding.
  Stats? get forceDepression {
    final values = [for (final r in readings) ?r.forceDepression];
    return values.isEmpty ? null : Stats(values);
  }

  // Arah bidik terhadap utara magnetik. Kosong jika bidikan hampir tegak.
  ({double mean, double deviation})? get heading {
    final values = [for (final r in readings) ?r.heading];
    return values.isEmpty ? null : circular(values);
  }

  // Selisih arah terjauh dari rata-ratanya.
  double? get headingReach {
    final center = heading?.mean;
    if (center == null) return null;
    return [
      for (final r in readings)
        if (r.heading case final h?) angleGap(h, center).abs(),
    ].reduce(max);
  }

  // Arah terhadap utara sebenarnya.
  double? get trueHeading => switch ((heading, declination)) {
    (final h?, final d?) => normalize(h.mean + d),
    _ => null,
  };

  // Arah terhadap utara grid TM-3.
  double? get gridHeading => switch ((trueHeading, gridOffset)) {
    (final h?, final c?) => normalize(h - c),
    _ => null,
  };

  // Jarak dihitung dari rata-rata sudut.
  double? get distance =>
      groundDistance(height: height, depression: depression.mean);

  // Jeda antar bacaan dalam milidetik.
  Stats? get interval => readings.length < 2
      ? null
      : Stats([
          for (var i = 1; i < readings.length; i++)
            (readings[i].nanos - readings[i - 1].nanos) / 1e6,
        ]);

  // Jeda yang lebih dari 1,5 kali biasanya dianggap bacaan hilang.
  int get gaps {
    final usual = interval?.median;
    if (usual == null) return 0;
    return [
      for (var i = 1; i < readings.length; i++)
        if ((readings[i].nanos - readings[i - 1].nanos) / 1e6 > usual * 1.5) i,
    ].length;
  }

  // Hasil ukur dikurangi acuan. Kosong jika tidak ada acuan.
  // Arah memakai utara sebenarnya, jadi acuannya juga harus begitu.
  double? get error {
    final reference = this.reference;
    if (reference == null) return null;
    return switch (experiment) {
      Experiment.angle => depression.mean - reference,
      Experiment.distance => switch (distance) {
        final d? => d - reference,
        null => null,
      },
      Experiment.heading => switch (trueHeading) {
        final h? => angleGap(h, reference),
        null => null,
      },
      _ => null,
    };
  }

  // Judul kolom ringkasan.
  static const summaryHeader =
      'nomor,uji,catatan,tinggi_m,acuan,galat,jumlah,sudut_rata,sudut_median,'
      'sudut_sd,sudut_min,sudut_maks,sudut_accel,arah_magnetik,arah_sd,'
      'arah_simpangan_maks,deklinasi,arah_sebenarnya,konvergensi,arah_grid,'
      'jarak_m,jeda_ms,jeda_maks_ms,bacaan_hilang,status_magnet,'
      'galat_arah_sistem,akurasi_gps_m,sumber_sudut,orientasi_nol';

  // Satu baris ringkasan. Koordinat sengaja tidak ditulis.
  String get summaryRow => [
    number,
    experiment.name,
    // Tanda petik dan baris baru dibuang supaya kolom tidak bergeser.
    '"${note.replaceAll(RegExp(r'["\r\n]'), ' ')}"',
    height,
    reference,
    error,
    readings.length,
    depression.mean,
    depression.median,
    depression.deviation,
    depression.lowest,
    depression.highest,
    forceDepression?.mean,
    heading?.mean,
    heading?.deviation,
    headingReach,
    declination,
    trueHeading,
    gridOffset,
    gridHeading,
    distance,
    interval?.median,
    interval?.highest,
    gaps,
    readings.last.magStatus,
    readings.last.headingAccuracy,
    gpsAccuracy,
    source,
    readings.last.emptyAttitudes,
  ].map((value) => value ?? '').join(',');

  // Judul kolom data mentah.
  static const sampleHeader =
      'nomor,waktu_ns,qx,qy,qz,qw,sudut,arah_magnetik,ax,ay,az,gx,gy,gz,'
      'mx,my,mz,status_magnet';

  // Data mentah satu baris per bacaan.
  Iterable<String> get sampleRows => readings.map((r) {
    final q = r.attitude;
    return [
      number,
      r.nanos,
      ...[q?.x, q?.y, q?.z, q?.w, r.depression, r.heading],
      ...[r.force?.x, r.force?.y, r.force?.z],
      ...[r.spin?.x, r.spin?.y, r.spin?.z],
      ...[r.field?.x, r.field?.y, r.field?.z],
      r.magStatus,
    ].map((value) => value ?? '').join(',');
  });
}
