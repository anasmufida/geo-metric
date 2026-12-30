import 'dart:async';
import 'dart:isolate';

import '../domain/models/export_batch.dart';

// Menjalankan pekerjaan berat di isolate lain yang bisa dihentikan.
// Pekerjaannya hanya boleh membawa data biasa.
Future<T> runCancellable<T>(
  FutureOr<T> Function() work,
  ExportCancellation cancellation,
) async {
  cancellation.check();
  final port = ReceivePort();
  final isolate = await Isolate.spawn(
    _run<T>,
    (port.sendPort, work),
    // Galat yang tidak tertangkap dan isolate yang mati ikut dikabarkan.
    onError: port.sendPort,
    onExit: port.sendPort,
  );
  try {
    final answer = await Future.any<Object?>([
      port.first,
      cancellation.requested.then((_) => const ExportCancelled()),
    ]);
    if (answer is ExportCancelled) throw answer;
    // Hanya hasil yang dibungkus yang berarti selesai.
    if (answer is _Done<T>) return answer.value;
    throw IsolateFailure();
  } finally {
    isolate.kill(priority: Isolate.immediate);
    port.close();
  }
}

// Pekerjaan di isolate lain gagal, misalnya kehabisan memori.
class IsolateFailure implements Exception {}

// Pembungkus hasil, supaya hasil null tidak tertukar dengan isolate yang mati.
class _Done<T> {
  const _Done(this.value);

  final T value;
}

// Isi isolate: kerjakan, lalu serahkan hasilnya tanpa menyalin.
Future<void> _run<T>((SendPort, FutureOr<T> Function()) task) async {
  final (port, work) = task;
  final value = await work();
  Isolate.exit(port, _Done<T>(value));
}
