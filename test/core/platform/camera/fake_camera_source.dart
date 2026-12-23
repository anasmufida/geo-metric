import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:geo_metric/core/platform/camera/camera_failure.dart';
import 'package:geo_metric/core/platform/camera/camera_source.dart';

// Kamera tiruan, tidak pernah memakai kamera sungguhan.
class FakeCameraSource implements CameraSource {
  // Galat berikutnya. Null berarti berhasil.
  CameraFailure? openFailure;
  CameraFailure? captureFailure;

  // Jika diisi, hasil ditahan sampai gerbang dibuka.
  Completer<void>? openGate;
  Completer<void>? captureGate;

  // Waktu yang dicatat jepretan.
  DateTime Function() clock = DateTime.now;

  final sessions = <FakeCameraSession>[];
  final discarded = <String>[];
  var opens = 0;
  var captures = 0;

  // Kamera yang masih menyala.
  int get active => sessions.where((session) => !session.isClosed).length;

  @override
  Future<CameraSession> open() async {
    opens++;
    await openGate?.future;
    if (openFailure case final failure?) throw failure;
    final session = FakeCameraSession(this);
    sessions.add(session);
    return session;
  }

  @override
  Future<void> discard(CapturedImage image) async => discarded.add(image.path);
}

class FakeCameraSession implements CameraSession {
  FakeCameraSession(this._source);

  final FakeCameraSource _source;
  final _failures = StreamController<CameraFailure>.broadcast();
  var isClosed = false;

  // Tiru kamera yang direbut aplikasi lain.
  void interrupt() => _failures.add(CameraFailure.interrupted);

  @override
  Widget buildPreview() =>
      const AspectRatio(aspectRatio: 3 / 4, child: Placeholder());

  @override
  Stream<CameraFailure> get failures => _failures.stream;

  @override
  Future<CapturedImage> capture() async {
    final number = ++_source.captures;
    final requestedAt = _source.clock();
    await _source.captureGate?.future;
    if (isClosed) throw CameraFailure.capture;
    if (_source.captureFailure case final failure?) throw failure;
    return CapturedImage(
      path: 'sementara-$number.jpg',
      requestedAt: requestedAt,
      completedAt: _source.clock(),
    );
  }

  @override
  Future<void> close() async {
    isClosed = true;
    await _failures.close();
  }
}
