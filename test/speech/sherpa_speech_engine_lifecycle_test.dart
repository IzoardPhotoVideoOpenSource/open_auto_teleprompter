import 'dart:typed_data';

import 'package:auto_teleprompter/speech/audio_input.dart';
import 'package:auto_teleprompter/speech/sherpa_speech_engine.dart';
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

  test('recognition cannot start after disposal is requested', () async {
    final input = _FakeAudioInput();
    final engine = SherpaSpeechEngine(audioInput: input);

    final disposing = engine.dispose();
    await engine.startRecognition('en-GB');
    await disposing;

    expect(input.startCount, 0);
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
