import 'package:auto_teleprompter/speech/teleprompter_model_sources.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  group('TeleprompterModelSources', () {
    test('default model URIs identify the expected resources', () {
      const sources = TeleprompterModelSources();
      expect(
        sources.asrFileUri('encoder-epoch-99-avg-1.int8.onnx').scheme,
        'https',
      );
      expect(
        sources.asrFileUri('encoder-epoch-99-avg-1.int8.onnx').path,
        endsWith('/encoder-epoch-99-avg-1.int8.onnx'),
      );
      expect(sources.vadUri.path, endsWith('/silero_vad.onnx'));
    });

    test('HTTPS mirror overrides preserve model file identity', () {
      const sources = TeleprompterModelSources(
        asrBaseUrl: 'https://mirror.example.com/models/',
        vadUrl: 'https://mirror.example.com/vad/silero_vad.onnx',
      );
      expect(
        sources.validated().asrFileUri('tokens.txt').toString(),
        'https://mirror.example.com/models/tokens.txt',
      );
      expect(
        sources.vadUri.toString(),
        'https://mirror.example.com/vad/silero_vad.onnx',
      );
    });

    test('rejects insecure, malformed and unexpected model URLs', () {
      expect(
        () => TeleprompterModelSources.validatedAsrBaseUrl(
          'http://mirror.example.com/models/',
        ),
        throwsFormatException,
      );
      expect(
        () => TeleprompterModelSources.validatedAsrBaseUrl(
          'https://mirror.example.com/models',
        ),
        throwsFormatException,
      );
      expect(
        () => TeleprompterModelSources.validatedVadUrl(
          'https://mirror.example.com/other.onnx',
        ),
        throwsFormatException,
      );
      expect(
        () => const TeleprompterModelSources().asrFileUri('../escape'),
        throwsArgumentError,
      );
    });
  });

  group('TeleprompterModelSourceSettings', () {
    test('persists model mirrors and restores defaults', () async {
      final settings = TeleprompterModelSourceSettings();
      expect(
        (await settings.load()).asrBaseUrl,
        TeleprompterModelSources.defaultAsrBaseUrl,
      );
      await settings.save(
        const TeleprompterModelSources(
          asrBaseUrl: 'https://mirror.example.com/models/',
          vadUrl: 'https://mirror.example.com/silero_vad.onnx',
        ),
      );
      expect(
        (await settings.load()).asrBaseUrl,
        'https://mirror.example.com/models/',
      );
      expect(
        (await settings.load()).vadUrl,
        'https://mirror.example.com/silero_vad.onnx',
      );
      await settings.restoreDefaults();
      expect(
        (await settings.load()).vadUrl,
        TeleprompterModelSources.defaultVadUrl,
      );
    });
  });
}
