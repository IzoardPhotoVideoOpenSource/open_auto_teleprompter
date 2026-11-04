import 'package:auto_teleprompter/matching/teleprompter_speech_gap_estimator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TeleprompterSpeechGapEstimator', () {
    test('silence and isolated noise cannot create estimated progress', () {
      final estimator = TeleprompterSpeechGapEstimator();
      estimator.reset(confirmedWordIndex: 43);
      final estimate = estimator.estimate(
        sustainedSpeechMilliseconds: 0,
        wordsPerMinute: 160,
        wordCount: 100,
      );
      expect(estimate.eligible, isFalse);
      expect(estimate.estimatedWordIndex, 43);
      expect(estimate.estimatedWords, 0);
    });

    test('only sustained speech since the latest confirmation contributes', () {
      final estimator = TeleprompterSpeechGapEstimator();
      estimator.reset(
        confirmedWordIndex: 20,
        sustainedSpeechMilliseconds: 3000,
      );
      final shortGap = estimator.estimate(
        sustainedSpeechMilliseconds: 3600,
        wordsPerMinute: 120,
        wordCount: 80,
      );
      expect(shortGap.eligible, isFalse);
      expect(shortGap.estimatedWordIndex, 20);

      final speechGap = estimator.estimate(
        sustainedSpeechMilliseconds: 5500,
        wordsPerMinute: 120,
        wordCount: 80,
      );
      expect(speechGap.eligible, isTrue);
      expect(speechGap.sustainedSpeechSinceConfirmationMs, 2500);
      expect(speechGap.estimatedWords, closeTo(5, 0.001));
      expect(speechGap.estimatedWordIndex, 25);
    });

    test('confirmed match resets estimate without altering matched position', () {
      final estimator = TeleprompterSpeechGapEstimator();
      estimator.reset(confirmedWordIndex: 10);
      estimator.confirm(wordIndex: 22, sustainedSpeechMilliseconds: 4000);
      final estimate = estimator.estimate(
        sustainedSpeechMilliseconds: 4000,
        wordsPerMinute: 150,
        wordCount: 60,
      );
      expect(estimate.confirmedWordIndex, 22);
      expect(estimate.estimatedWordIndex, 22);
      expect(estimate.eligible, isFalse);
    });

    test('caps speculative distance and stays inside document bounds', () {
      final estimator = TeleprompterSpeechGapEstimator();
      estimator.reset(confirmedWordIndex: 94);
      final estimate = estimator.estimate(
        sustainedSpeechMilliseconds: 30000,
        wordsPerMinute: 210,
        wordCount: 100,
      );
      expect(estimate.estimatedWords, 12);
      expect(estimate.estimatedWordIndex, 99);
    });

    test('never projects an invalid position for an empty document', () {
      final estimator = TeleprompterSpeechGapEstimator();
      estimator.reset(confirmedWordIndex: 0);
      final estimate = estimator.estimate(
        sustainedSpeechMilliseconds: 5000,
        wordsPerMinute: 130,
        wordCount: 0,
      );
      expect(estimate.eligible, isFalse);
      expect(estimate.estimatedWordIndex, 0);
    });
  });
}
