import 'dart:typed_data';

import 'package:open_auto_teleprompter/speech/teleprompter_audio_activity_meter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TeleprompterAudioActivityMeter', () {
    test('silence is captured but not counted as active', () {
      final meter = TeleprompterAudioActivityMeter();

      meter.observe(Float32List(1600), sampleRate: 16000);

      expect(meter.isAboveThreshold, isFalse);
      expect(meter.activeMilliseconds, 0);
      expect(meter.capturedMilliseconds, closeTo(100, 0.001));
      expect(meter.activeFraction, 0);
    });

    test('sufficiently strong signal counts toward active time', () {
      final meter = TeleprompterAudioActivityMeter();

      meter.observe(
        Float32List.fromList(List<double>.filled(1600, 0.04)),
        sampleRate: 16000,
      );
      meter.observe(Float32List(1600), sampleRate: 16000);

      expect(meter.isAboveThreshold, isFalse);
      expect(meter.activeMilliseconds, closeTo(100, 0.001));
      expect(meter.capturedMilliseconds, closeTo(200, 0.001));
      expect(meter.activeFraction, closeTo(0.5, 0.001));
    });

    test('startup without samples produces no activity', () {
      final meter = TeleprompterAudioActivityMeter();

      expect(meter.capturedMilliseconds, 0);
      expect(meter.activeMilliseconds, 0);
      expect(meter.isAboveThreshold, isFalse);
    });

    test('sample-rate changes clear incompatible counters', () {
      final meter = TeleprompterAudioActivityMeter();

      meter.observe(
        Float32List.fromList(List<double>.filled(1600, 0.04)),
        sampleRate: 16000,
      );
      meter.observe(Float32List(800), sampleRate: 8000);

      expect(meter.activeMilliseconds, 0);
      expect(meter.capturedMilliseconds, closeTo(100, 0.001));
    });

    test('reset clears accumulated measurements', () {
      final meter = TeleprompterAudioActivityMeter();

      meter.observe(
        Float32List.fromList(List<double>.filled(1600, 0.04)),
        sampleRate: 16000,
      );
      meter.reset();

      expect(meter.activeMilliseconds, 0);
      expect(meter.capturedMilliseconds, 0);
      expect(meter.isAboveThreshold, isFalse);
    });
  });
}
