import 'dart:typed_data';

import 'package:auto_teleprompter/speech/teleprompter_voice_activity_detector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TeleprompterVadTransitionTracker', () {
    test(
      'logs only transitions with sample-based times and speech duration',
      () {
        final tracker = TeleprompterVadTransitionTracker();

        expect(
          tracker.observe(speechDetected: false, observedSamples: 512),
          isNull,
        );
        final start = tracker.observe(
          speechDetected: true,
          observedSamples: 1024,
        )!;
        expect(start.speechDetected, isTrue);
        expect(start.audioMilliseconds, 64);
        expect(start.speechDurationMilliseconds, isNull);

        expect(
          tracker.observe(speechDetected: true, observedSamples: 1536),
          isNull,
        );
        final end = tracker.observe(
          speechDetected: false,
          observedSamples: 9216,
        )!;
        expect(end.speechDetected, isFalse);
        expect(end.audioMilliseconds, 576);
        expect(end.speechDurationMilliseconds, 512);
        expect(
          tracker.observe(speechDetected: false, observedSamples: 9728),
          isNull,
        );
      },
    );

    test('reset discards previous speech interval', () {
      final tracker = TeleprompterVadTransitionTracker();
      tracker.observe(speechDetected: true, observedSamples: 512);
      tracker.reset();

      expect(
        tracker.observe(speechDetected: false, observedSamples: 512),
        isNull,
      );
      final start = tracker.observe(
        speechDetected: true,
        observedSamples: 1024,
      )!;
      expect(start.audioMilliseconds, 64);
      final end = tracker.observe(
        speechDetected: false,
        observedSamples: 1536,
      )!;
      expect(end.speechDurationMilliseconds, 32);
    });
  });

  group('TeleprompterVoiceActivityDetector', () {
    test('disabled detector never infers speech from audio samples', () {
      final detector = TeleprompterVoiceActivityDetector();

      detector.observe(
        Float32List.fromList(List<double>.filled(1600, 0.5)),
        captureSampleRate: 16000,
      );

      expect(detector.available, isFalse);
      expect(detector.speechDetected, isFalse);
      expect(detector.observedMilliseconds, 0);
      expect(detector.speechMilliseconds, 0);
      detector.dispose();
    });

    test('reset leaves disabled detector with no speech activity', () {
      final detector = TeleprompterVoiceActivityDetector();
      detector.observe(Float32List(512), captureSampleRate: 16000);
      detector.reset();

      expect(detector.available, isFalse);
      expect(detector.speechDetected, isFalse);
      expect(detector.observedMilliseconds, 0);
      expect(detector.speechMilliseconds, 0);
      detector.dispose();
    });
  });
}
