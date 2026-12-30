import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'orientation_math.dart';
import 'sensor_feed.dart';
import 'trial.dart';

// Satu layar: bidik, lihat angka, rekam, lalu bagikan hasilnya.
class LabPage extends StatefulWidget {
  const LabPage({super.key});

  @override
  State<LabPage> createState() => _LabPageState();
}

class _LabPageState extends State<LabPage> with WidgetsBindingObserver {
  // Lama satu rekaman.
  static const _duration = Duration(seconds: 10);

  // Waktu untuk menata HP setelah tombol ditekan.
  static const _delay = Duration(seconds: 5);

  // Isian dari pengguna.
  final _height = TextEditingController(text: '1.50');
  final _reference = TextEditingController();
  final _note = TextEditingController();
  var _experiment = Experiment.axes;

  // Alat yang menyala selama layar terlihat.
  StreamSubscription<Reading>? _sensors;
  StreamSubscription<Position>? _gps;
  CameraController? _camera;

  // Bacaan terbaru. Layar hanya digambar ulang lima kali per detik.
  Reading? _latest;
  Position? _position;
  double? _declination;
  double? _sampleAge;
  Timer? _refresh;

  // Rekaman yang sedang berjalan dan yang sudah selesai.
  List<Reading>? _recording;
  final _trials = <Trial>[];
  final _shots = <String>[];

  // Menunggu HP ditata. Belum ada bacaan yang disimpan.
  var _waiting = false;

  // Satu folder per sesi supaya hasil lama tidak tertimpa.
  final _session = 'sesi-${DateTime.now().millisecondsSinceEpoch}';

  // Keterangan HP dan masalah terakhir.
  Map<Object?, Object?> _device = const {};
  String? _problem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    _height.dispose();
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  // Sensor dan kamera mati saat aplikasi tidak terlihat.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _stop();
    if (state == AppLifecycleState.resumed && _refresh == null) {
      unawaited(_start());
    }
  }

  Future<void> _start() async {
    _refresh = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => _tick(),
    );
    // Setiap alat berdiri sendiri: satu gagal, yang lain tetap jalan.
    await _try('Info HP', () async => _device = await SensorFeed.device());
    await _try('GPS', _startGps);
    _sensors = SensorFeed.watch().listen((reading) {
      _latest = reading;
      _recording?.add(reading);
    }, onError: (Object error) => _problem = 'Sensor: $error');
    await _try('Kamera', _startCamera);
  }

  Future<void> _startGps() async {
    if (await Geolocator.checkPermission() == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }
    _gps =
        Geolocator.getPositionStream(
          // Langsung dari GPS HP, tanpa dialog layanan Google.
          locationSettings: Platform.isAndroid
              ? AndroidSettings(forceLocationManager: true)
              : const LocationSettings(),
        ).listen(
          (position) => _position = position,
          onError: (Object error) => _problem = 'GPS: $error',
        );
  }

  Future<void> _startCamera() async {
    final back = (await availableCameras()).firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
    );
    // Setelan sama dengan GeoMetric, supaya titik tengahnya sama.
    final camera = CameraController(
      back,
      ResolutionPreset.max,
      enableAudio: false,
    );
    await camera.initialize();
    if (_refresh == null) return camera.dispose();
    _camera = camera;
  }

  void _stop() {
    _refresh?.cancel();
    _refresh = null;
    // Rekaman yang terputus dibuang, bukan disimpan separuh.
    _recording = null;
    _waiting = false;
    unawaited(_sensors?.cancel());
    unawaited(_gps?.cancel());
    unawaited(_camera?.dispose());
    _sensors = null;
    _gps = null;
    _camera = null;
  }

  Future<void> _try(String name, Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error) {
      _problem = '$name: $error';
    }
  }

  // Memperbarui angka turunan, lalu menggambar layar.
  Future<void> _tick() async {
    if (_position case final p?) {
      try {
        _declination = await SensorFeed.declination(
          p.latitude,
          p.longitude,
          p.altitude,
        );
      } on Exception {
        _declination = null;
      }
    }
    if (_latest case final latest?) {
      _sampleAge = (await SensorFeed.clock() - latest.nanos) / 1e6;
    }
    if (mounted) setState(() {});
  }

  // Selisih utara sebenarnya dan utara grid di posisi HP.
  double? get _gridOffset => switch (_position) {
    final p? => convergence(
      latitude: p.latitude,
      longitude: p.longitude,
      centralMeridian: centralMeridian(p.longitude),
    ),
    null => null,
  };

  // Koma dan titik sama-sama diterima.
  double? _number(TextEditingController field) =>
      double.tryParse(field.text.trim().replaceAll(',', '.'));

  Future<void> _record() async {
    final height = _number(_height);
    if (height == null || height <= 0) {
      return setState(() => _problem = 'Isi tinggi lensa dalam meter');
    }
    setState(() {
      _problem = null;
      _waiting = true;
    });
    await Future<void>.delayed(_delay);
    // Aplikasi ditinggal selama menunggu, jadi rekaman batal.
    if (!mounted || !_waiting) return;
    final readings = <Reading>[];
    setState(() {
      _waiting = false;
      _recording = readings;
    });
    await Future<void>.delayed(_duration);
    if (!mounted || !identical(_recording, readings)) return;
    setState(() {
      _recording = null;
      if (readings.length < 2) {
        _problem = 'Tidak ada data sensor';
        return;
      }
      _trials.add(
        Trial(
          number: _trials.length + 1,
          experiment: _experiment,
          readings: readings,
          height: height,
          note: _note.text,
          reference: _experiment.unit == null ? null : _number(_reference),
          declination: _declination,
          gridOffset: _gridOffset,
          gpsAccuracy: _position?.accuracy,
        ),
      );
    });
    // Tanda selesai, berguna saat layar tidak terlihat.
    await HapticFeedback.vibrate();
    await SystemSound.play(SystemSoundType.alert);
    await _try('Simpan', _save);
  }

  // Mengukur seberapa jauh bidikan bergeser selama memotret.
  Future<void> _shoot() => _try('Potret', () async {
    final camera = _camera;
    final before = _latest;
    if (camera == null || before == null) return;
    final start = await SensorFeed.clock();
    final file = await camera.takePicture();
    final end = await SensorFeed.clock();
    final after = _latest!;
    // Fotonya tidak dibutuhkan.
    await File(file.path).delete();
    final (from, to) = (before.heading, after.heading);
    _shots.add(
      [
        _shots.length + 1,
        (end - start) / 1e6,
        (start - before.nanos) / 1e6,
        after.depression - before.depression,
        if (from != null && to != null) angleGap(to, from) else '',
        switch (_position) {
          final p? => DateTime.now().difference(p.timestamp).inMilliseconds,
          null => '',
        },
      ].join(','),
    );
    await _save();
  });

  // Menulis tiga berkas di folder aplikasi. Tidak ada server.
  Future<List<String>> _save() async {
    final root = await getApplicationSupportDirectory();
    final folder = await Directory('${root.path}/$_session').create();
    final info = '# ${_device['model']}; ${_device['os']}; ${_device['frame']}';
    final files = {
      'ringkasan.csv': [
        info,
        Trial.summaryHeader,
        for (final trial in _trials) trial.summaryRow,
      ],
      'mentah.csv': [
        info,
        Trial.sampleHeader,
        for (final trial in _trials) ...trial.sampleRows,
      ],
      'potret.csv': [
        info,
        'nomor,lama_ms,umur_bacaan_ms,geser_sudut,geser_arah,umur_gps_ms',
        ..._shots,
      ],
    };
    for (final MapEntry(:key, :value) in files.entries) {
      await File('${folder.path}/$key').writeAsString(value.join('\n'));
    }
    return [for (final name in files.keys) '${folder.path}/$name'];
  }

  // Membuka lembar berbagi.
  Future<void> _share() => _try('Bagikan', () async {
    final paths = await _save();
    await SharePlus.instance.share(
      ShareParams(
        files: [for (final path in paths) XFile(path)],
        // iPad membutuhkan titik asal lembar berbagi.
        sharePositionOrigin: const Rect.fromLTWH(0, 0, 100, 100),
      ),
    );
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _preview(),
          if (_problem case final problem?)
            Text(problem, style: const TextStyle(color: Colors.orange)),
          ..._readout(),
          const Divider(),
          ..._form(),
          const Divider(),
          for (final trial in _trials.reversed) _result(trial),
          const Divider(),
          Text('${_device['model']} · ${_device['os']}'),
          Text('Acuan orientasi: ${_device['frame']}'),
          for (final sensor in _device['sensors'] as List<Object?>? ?? const [])
            Text('$sensor'),
        ],
      ),
    ),
  );

  // Gambar kamera utuh dengan tanda tepat di tengah.
  Widget _preview() => SizedBox(
    height: 300,
    child: Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_camera case final camera?)
            CameraPreview(camera)
          else
            const Text('Kamera belum menyala'),
          const Text('+', style: TextStyle(fontSize: 40, height: 1)),
        ],
      ),
    ),
  );

  // Angka langsung dari sensor.
  List<Widget> _readout() {
    final r = _latest;
    if (r == null) return const [Text('Menunggu sensor')];
    final magnetic = r.heading;
    final trueNorth = switch ((magnetic, _declination)) {
      (final h?, final d?) => normalize(h + d),
      _ => null,
    };
    final grid = switch ((trueNorth, _gridOffset)) {
      (final h?, final c?) => normalize(h - c),
      _ => null,
    };
    final height = _number(_height);
    final distance = height == null
        ? null
        : groundDistance(height: height, depression: r.depression);
    final p = _position;
    final rows = {
      'Sudut ke bawah': _show(r.depression, '°'),
      'Sudut, accelerometer saja': _show(r.forceDepression, '°'),
      'Arah magnetik': _show(magnetic, '°'),
      'Arah sebenarnya': _show(trueNorth, '°'),
      'Arah grid TM-3': _show(grid, '°'),
      'Deklinasi / konvergensi':
          '${_show(_declination, '°')} / ${_show(_gridOffset, '°')}',
      'Jarak estimasi': _show(distance, ' m'),
      'Galat arah menurut sistem': _show(r.headingAccuracy, '°'),
      'Status magnetometer': '${r.magStatus ?? '-'}',
      'Umur bacaan': _show(_sampleAge, ' ms'),
      'Sumber sudut': r.attitude == null
          ? 'accelerometer saja, tanpa arah'
          : 'orientasi gabungan',
      'Orientasi berisi nol': '${r.emptyAttitudes} bacaan',
      if (r.attitude case final a?) ...{
        'Quaternion': [
          a.x,
          a.y,
          a.z,
          a.w,
        ].map((v) => v.toStringAsFixed(3)).join('  '),
        for (final (i, row) in a.matrix.indexed)
          'Matriks ${const ['timur', 'utara', 'atas'][i]}': row
              .map((v) => v.toStringAsFixed(3))
              .join('  '),
      },
      'Accelerometer m/s²': _vector(r.force),
      'Gyroscope rad/s': _vector(r.spin),
      'Magnetometer µT': _vector(r.field),
      'GPS': p == null
          ? 'belum ada'
          : '${p.latitude.toStringAsFixed(6)}, '
                '${p.longitude.toStringAsFixed(6)} ± ${_show(p.accuracy, ' m')}',
      'Umur GPS': p == null
          ? '-'
          : '${DateTime.now().difference(p.timestamp).inMilliseconds} ms',
    };
    return [
      for (final MapEntry(:key, :value) in rows.entries)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(key)),
            Expanded(child: Text(value, textAlign: TextAlign.end)),
          ],
        ),
    ];
  }

  // Isian dan tombol.
  List<Widget> _form() => [
    Wrap(
      spacing: 8,
      children: [
        for (final experiment in Experiment.values)
          ChoiceChip(
            label: Text(experiment.label),
            showCheckmark: false,
            selected: experiment == _experiment,
            onSelected: (_) => setState(() => _experiment = experiment),
          ),
      ],
    ),
    TextField(
      controller: _height,
      decoration: const InputDecoration(labelText: 'Tinggi lensa (m)'),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
    ),
    if (_experiment.unit case final unit?)
      TextField(
        controller: _reference,
        decoration: InputDecoration(
          labelText: 'Nilai acuan dari alat lain ($unit)',
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
    TextField(
      controller: _note,
      decoration: const InputDecoration(labelText: 'Catatan kondisi'),
    ),
    const SizedBox(height: 12),
    Wrap(
      spacing: 8,
      children: [
        FilledButton(
          onPressed: _recording == null && !_waiting ? _record : null,
          child: Text(
            _waiting
                ? 'Tata HP, mulai dalam ${_delay.inSeconds} detik'
                : _recording == null
                ? 'Rekam ${_duration.inSeconds} detik'
                : 'Merekam ${_recording!.length}',
          ),
        ),
        OutlinedButton(
          onPressed: _shoot,
          child: Text('Potret (${_shots.length})'),
        ),
        OutlinedButton(
          onPressed: _trials.isEmpty && _shots.isEmpty ? null : _share,
          child: const Text('Bagikan CSV'),
        ),
      ],
    ),
  ];

  // Ringkasan satu rekaman.
  Widget _result(Trial trial) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      '#${trial.number} ${trial.experiment.label} ${trial.note}\n'
      'Sudut ${_show(trial.depression.mean, '°')} '
      'SD ${_show(trial.depression.deviation, '°')} · '
      'Arah ${_show(trial.heading?.mean, '°')} '
      'SD ${_show(trial.heading?.deviation, '°')} · '
      'Jarak ${_show(trial.distance, ' m')}\n'
      'Galat ${_show(trial.error, trial.experiment.unit ?? '')} · '
      '${trial.readings.length} bacaan · '
      'jeda ${_show(trial.interval?.median, ' ms')}, '
      '${trial.gaps} hilang',
    ),
  );

  String _vector(Vec3? v) => v == null
      ? 'tidak ada'
      : [v.x, v.y, v.z].map((n) => n.toStringAsFixed(2)).join('  ');

  String _show(double? value, String unit) =>
      value == null ? '-' : '${value.toStringAsFixed(2)}$unit';
}
