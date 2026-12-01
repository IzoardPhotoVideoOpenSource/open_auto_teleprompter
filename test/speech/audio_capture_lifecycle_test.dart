import 'dart:async';
import 'dart:typed_data';

import 'package:open_auto_teleprompter/speech/audio_capture_lifecycle.dart';
import 'package:open_auto_teleprompter/speech/audio_input.dart';
import 'package:flutter_test/flutter_test.dart';

class _FaultInput implements AudioInput {
  int starts = 0;
  int stops = 0;
  bool failStart = false;
  bool failStop = false;
  final stopGate = Completer<void>();
  bool delayStop = false;

  @override
  Future<void> start({
    required void Function(Uint8List bytes, AudioCaptureFormat format) onAudio,
    required void Function(Object error, StackTrace stackTrace) onError,
  }) async {
    starts++;
    if (failStart) throw StateError('Injected start failure');
  }

  @override
  Future<void> stop() async {
    stops++;
    if (delayStop) await stopGate.future;
    if (failStop) throw StateError('Injected stop failure');
  }

  @override
  Future<void> dispose() async {}
}

Future<void> start(AudioCaptureLifecycle capture) =>
    capture.start(onAudio: (_, _) {}, onError: (_, _) {});

void main() {
  test('failed idle stop requires successful retry before starting', () async {
    final input = _FaultInput()..failStop = true;
    final capture = AudioCaptureLifecycle(input);
    expect(capture.releaseUnconfirmed, isFalse);
    await expectLater(capture.stop(), throwsStateError);
    expect(capture.releaseUnconfirmed, isTrue);
    await expectLater(start(capture), throwsA(isA<AudioInputException>()));
    expect(input.starts, 0);
    input.failStop = false;
    await capture.stop();
    expect(capture.releaseUnconfirmed, isFalse);
  });

  test('failed stop retains uncertainty and prevents another start', () async {
    final input = _FaultInput();
    final capture = AudioCaptureLifecycle(input);
    await start(capture);
    input.failStop = true;
    await expectLater(capture.stop(), throwsStateError);
    expect(capture.releaseUnconfirmed, isTrue);
    await expectLater(start(capture), throwsA(isA<AudioInputException>()));
    expect(input.starts, 1);
    input.failStop = false;
    await capture.stop();
    expect(capture.releaseUnconfirmed, isFalse);
    expect(input.stops, 2);
    await start(capture);
    expect(input.starts, 2);
    await capture.stop();
  });

  test('pending stop cannot acknowledge release before completion', () async {
    final input = _FaultInput()..delayStop = true;
    final capture = AudioCaptureLifecycle(input);
    await start(capture);
    var completed = false;
    final stopping = capture.stop().then((_) {
      completed = true;
    });
    await Future<void>.delayed(Duration.zero);
    expect(input.stops, 1);
    expect(completed, isFalse);
    expect(capture.releaseUnconfirmed, isTrue);
    input.stopGate.complete();
    await stopping;
    expect(completed, isTrue);
    expect(capture.releaseUnconfirmed, isFalse);
  });

  test('failed start still requires confirmed cleanup', () async {
    final input = _FaultInput()..failStart = true;
    final capture = AudioCaptureLifecycle(input);
    await expectLater(start(capture), throwsStateError);
    expect(capture.releaseUnconfirmed, isTrue);
    input.failStop = true;
    await expectLater(capture.stop(), throwsStateError);
    expect(capture.releaseUnconfirmed, isTrue);
    input.failStop = false;
    await capture.stop();
    expect(capture.releaseUnconfirmed, isFalse);
  });
}
