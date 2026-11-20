import 'dart:io';

import 'package:auto_teleprompter/speech/sherpa_model_manager.dart';
import 'package:auto_teleprompter/speech/teleprompter_vad_model_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  late Directory temp;
  setUp(() async {
    temp = await Directory.systemTemp.createTemp('teleprompter-vad-test-');
  });
  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  test('unverified existing VAD file is not accepted as installed', () async {
    final file = File('${temp.path}/silero_vad.onnx');
    await file.writeAsBytes([1, 2, 3]);
    final manager = TeleprompterVadModelManager(
      supportDirectory: () async => temp,
    );
    expect(await manager.isInstalled(), isFalse);
  });

  test('rejects downloaded content with incorrect checksum', () async {
    final manager = TeleprompterVadModelManager(
      supportDirectory: () async => temp,
      clientFactory: () => MockClient((request) async {
        expect(request.url.scheme, 'https');
        return http.Response.bytes(
          List<int>.filled(TeleprompterVadModelManager.expectedSize, 0),
          200,
        );
      }),
    );
    try {
      await manager.download();
      fail('Corrupt model content must be rejected.');
    } on SherpaModelException catch (error) {
      expect(error.failure, SherpaModelFailure.integrity);
    }
    expect(await manager.isInstalled(), isFalse);
    expect(
      await File('${temp.path}/silero_vad.onnx.download').exists(),
      isFalse,
    );
  });

  test('server errors leave existing local resources untouched', () async {
    final local = File('${temp.path}/silero_vad.onnx');
    await local.writeAsBytes([1, 2, 3]);
    final manager = TeleprompterVadModelManager(
      supportDirectory: () async => temp,
      clientFactory: () =>
          MockClient((_) async => http.Response('missing', 404)),
    );
    await expectLater(manager.download(), throwsA(isA<SherpaModelException>()));
    expect(await local.readAsBytes(), [1, 2, 3]);
  });
}
