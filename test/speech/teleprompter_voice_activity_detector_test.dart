import 'dart:typed_data';

import 'package:auto_teleprompter/speech/teleprompter_voice_activity_detector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
