import 'dart:typed_data';

import 'package:open_auto_teleprompter/speech/teleprompter_vad_audio_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('16 kHz input passes to VAD unchanged', () {
    final adapter = TeleprompterVadAudioAdapter();
    final input = Float32List.fromList([0.25, -0.5, 0.75]);
    expect(identical(adapter.convert(input, sampleRate: 16000), input), isTrue);
  });

  test('48 kHz mono input becomes 16 kHz with three-sample averaging', () {
    final adapter = TeleprompterVadAudioAdapter();
    final samples = Float32List.fromList([
      0.25,
      0.5,
      0.75,
      -0.3,
      -0.6,
      -0.9,
      0.0,
      0.0,
      0.0,
    ]);
    final output = adapter.convert(samples, sampleRate: 48000);
    expect(output.length, 3);
    expect(output[0], closeTo(0.5, 0.000001));
    expect(output[1], closeTo(-0.6, 0.000001));
    expect(output[2], closeTo(0.0, 0.000001));
  });

  test('48 kHz sample groups continue across capture callback boundaries', () {
    final adapter = TeleprompterVadAudioAdapter();
    expect(
      adapter.convert(Float32List.fromList([0.3]), sampleRate: 48000),
      isEmpty,
    );
    final first = adapter.convert(
      Float32List.fromList([0.6, 0.9, -0.3]),
      sampleRate: 48000,
    );
    expect(first.length, 1);
    expect(first.single, closeTo(0.6, 0.000001));
    expect(
      adapter.convert(Float32List.fromList([-0.6]), sampleRate: 48000),
      isEmpty,
    );
    final second = adapter.convert(
      Float32List.fromList([-0.9]),
      sampleRate: 48000,
    );
    expect(second.length, 1);
    expect(second.single, closeTo(-0.6, 0.000001));
  });

  test('reset discards incomplete groups before the next speech session', () {
    final adapter = TeleprompterVadAudioAdapter();
    adapter.convert(Float32List.fromList([0.9, 0.9]), sampleRate: 48000);
    adapter.reset();

    expect(
      adapter.convert(Float32List.fromList([0.0, 0.0, 0.0]), sampleRate: 48000),
      orderedEquals([0.0]),
    );
  });

  test('unsupported capture rates fail explicitly', () {
    final adapter = TeleprompterVadAudioAdapter();
    expect(
      () => adapter.convert(Float32List(3), sampleRate: 44100),
      throwsUnsupportedError,
    );
  });

  test('switching to 16 kHz with a pending 48 kHz group is rejected', () {
    final adapter = TeleprompterVadAudioAdapter();
    adapter.convert(Float32List.fromList([0.5]), sampleRate: 48000);
    expect(
      () => adapter.convert(Float32List(1), sampleRate: 16000),
      throwsStateError,
    );
  });
}
