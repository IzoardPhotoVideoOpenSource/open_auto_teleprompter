import 'dart:typed_data';

import 'package:open_auto_teleprompter/speech/audio_input.dart';
import 'package:open_auto_teleprompter/speech/sherpa_speech_engine.dart';
import 'package:open_auto_teleprompter/speech/speech_event.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _FakeAudioInput implements AudioInput {
  int startCount = 0;
  int stopCount = 0;
  int disposeCount = 0;

  @override
  Future<void> start({
    required void Function(Uint8List bytes, AudioCaptureFormat format) onAudio,
    required void Function(Object error, StackTrace stackTrace) onError,
  }) async {
    startCount++;
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }

  @override
  Future<void> dispose() async {
    disposeCount++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('disposing an unprepared engine releases audio exactly once', () async {
    final input = _FakeAudioInput();
    final engine = SherpaSpeechEngine(audioInput: input);

    await engine.dispose();
    await engine.dispose();

    expect(input.disposeCount, 1);
    expect(input.startCount, 0);
    expect(engine.isPrepared, isFalse);
  });

  test(
    'unprepared engine cannot start microphone capture without VAD',
    () async {
      final input = _FakeAudioInput();
      final engine = SherpaSpeechEngine(audioInput: input);
      // Capture the failure before starting recognition and await stream
      // delivery; broadcast events are delivered asynchronously.
      final failure = engine.speechEvents.firstWhere(
        (event) => event.type == SpeechEventType.failed,
      );

      expect(engine.isPrepared, isFalse);
      await engine.startRecognition('en-GB');
      final event = await failure;

      expect(input.startCount, 0);
      expect(event.resultCode, SpeechResultCode.internalError);
      expect(event.message, contains('voice activity detector'));

      await engine.dispose();
    },
  );

  test(
    'unsupported language is rejected before model initialization',
    () async {
      final input = _FakeAudioInput();
      final engine = SherpaSpeechEngine(audioInput: input);

      expect(await engine.isModelDownloaded('de-DE'), isFalse);
      expect(
        await engine.prepare('de-DE'),
        SpeechResultCode.unsupportedLanguage,
      );
      expect(engine.isPrepared, isFalse);
      expect(input.startCount, 0);

      await engine.dispose();
    },
  );

  test('unsupported recognition cannot start microphone capture', () async {
    final input = _FakeAudioInput();
    final engine = SherpaSpeechEngine(audioInput: input);
    final failure = engine.speechEvents.firstWhere(
      (event) => event.type == SpeechEventType.failed,
    );

    await engine.startRecognition('de-DE');
    final event = await failure;

    expect(event.resultCode, SpeechResultCode.unsupportedLanguage);
    expect(input.startCount, 0);
    await engine.dispose();
  });

  test('recognition cannot start after disposal is requested', () async {
    final input = _FakeAudioInput();
    final engine = SherpaSpeechEngine(audioInput: input);

    final disposing = engine.dispose();
    await engine.startRecognition('en-GB');
    await disposing;

    expect(input.startCount, 0);
    expect(input.disposeCount, 1);
  });

  test('preparation result is preserved by lifecycle queue', () async {
    final input = _FakeAudioInput();
    final engine = SherpaSpeechEngine(audioInput: input);

    // An unsupported language fails before native Sherpa initialization.
    // Preparation still goes through the same lifecycle queue.
    final result = await engine.prepare('unsupported');

    expect(result, SpeechResultCode.unsupportedLanguage);
    expect(engine.isPrepared, isFalse);
    await engine.dispose();
    expect(input.disposeCount, 1);
  });

  test('disposal follows an already requested preparation', () async {
    final input = _FakeAudioInput();
    final engine = SherpaSpeechEngine(audioInput: input);

    final preparing = engine.prepare('unsupported');
    final disposing = engine.dispose();

    expect(await preparing, SpeechResultCode.unsupportedLanguage);
    await disposing;
    expect(input.disposeCount, 1);
    expect(engine.isPrepared, isFalse);
  });

  test('preparation is rejected when disposal has been requested', () async {
    final input = _FakeAudioInput();
    final engine = SherpaSpeechEngine(audioInput: input);

    final disposing = engine.dispose();
    final result = await engine.prepare('en-GB');

    expect(result, SpeechResultCode.internalError);
    await disposing;
    expect(input.disposeCount, 1);
  });

  test('confirmed stop is safe before any microphone capture', () async {
    final input = _FakeAudioInput();
    final engine = SherpaSpeechEngine(audioInput: input);
    expect(await engine.stopRecognitionConfirmed(), isTrue);
    expect(input.stopCount, 0);
    await engine.dispose();
  });

  test('stop and dispose requests are serialized', () async {
    final input = _FakeAudioInput();
    final engine = SherpaSpeechEngine(audioInput: input);

    await Future.wait([engine.stopRecognition(), engine.dispose()]);

    expect(input.disposeCount, 1);
    expect(input.startCount, 0);
  });
}
