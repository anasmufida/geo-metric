import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_metric/core/platform/file_handoff/file_handoff.dart';
import 'package:geo_metric/core/platform/file_handoff/native_file_handoff.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const handoff = NativeFileHandoff();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void answer(Future<Object?> Function(MethodCall call)? handler) {
    messenger.setMockMethodCallHandler(NativeFileHandoff.channel, handler);
    addTearDown(
      () => messenger.setMockMethodCallHandler(NativeFileHandoff.channel, null),
    );
  }

  test('lokasi dan jenis isi dikirim ke sistem', () async {
    MethodCall? received;
    answer((call) async {
      received = call;
      return 2;
    });
    expect(await handoff.save(['/a/x.pdf', '/a/x.kmz']), 2);
    expect(received!.method, 'save');
    expect(received!.arguments, [
      {'path': '/a/x.pdf', 'mimeType': 'application/pdf'},
      {'path': '/a/x.kmz', 'mimeType': 'application/vnd.google-earth.kmz'},
    ]);
  });

  test('galat dari sistem dan jalur yang hilang', () async {
    answer((_) async => throw PlatformException(code: 'failed'));
    await expectLater(handoff.save(['/a']), throwsA(isA<HandoffFailure>()));
    answer(null);
    await expectLater(handoff.save(['/a']), throwsA(isA<HandoffFailure>()));
  });
}
