import 'dart:typed_data';

import 'package:auto_teleprompter/speech/audio_input.dart';
import 'package:auto_teleprompter/speech/sherpa_speech_engine.dart';
import 'package:auto_teleprompter/speech/speech_event.dart';
import 'package:flutter_test/flutter_test.dart';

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
  test('disposing an unprepared engine releases audio exactly once', () async {
    final input = _FakeAudioInput();
    final engine = SherpaSpeechEngine(audioInput: input);

    await engine.dispose();
    await engine.dispose();

    expect(input.disposeCount, 1);
    expect(input.startCount, 0);
    expect(engine.isPrepared, isFalse);
  });

  test('unprepared engine cannot start microphone capture without VAD', () async {
    final input = _FakeAudioInput();
    final engine = SherpaSpeechEngine(audioInput: input);
    final failures = <SpeechEvent>[];
    final subscription = engine.speechEvents.listen((event) {
      if (event.type == SpeechEventType.failed) failures.add(event);
    });

    expect(engine.isPrepared, isFalse);
    await engine.startRecognition('en-GB');

    expect(input.startCount, 0);
    expect(failures, hasLength(1));
    expect(failures.single.resultCode, SpeechResultCode.internalError);
    expect(failures.single.message, contains('voice activity detector'));

    await subscription.cancel();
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

  test('stop and dispose requests are serialized', () async {
    final input = _FakeAudioInput();
    final engine = SherpaSpeechEngine(audioInput: input);

    await Future.wait([
      engine.stopRecognition(),
      engine.dispose(),
    ]);

    expect(input.disposeCount, 1);
    expect(input.startCount, 0);
  });
}
