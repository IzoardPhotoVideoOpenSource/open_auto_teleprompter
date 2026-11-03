import 'package:auto_teleprompter/matching/teleprompter_reading_rate_estimator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TeleprompterReadingRateEstimator', () {
    test('uses a default pace before any confirmed match', () {
      final estimator = TeleprompterReadingRateEstimator();

      expect(estimator.hasLearnedRate, isFalse);
      expect(estimator.wordsPerMinute, 130);
      expect(estimator.estimatedWordsSinceMatch(6000), closeTo(13, 0.001));
      expect(estimator.estimatedWordsSinceMatch(0), 0);
      expect(estimator.estimatedWordsSinceMatch(-100), 0);
    });

    test('accepts a configurable startup rate', () {
      final estimator = TeleprompterReadingRateEstimator(
        defaultWordsPerMinute: 150,
      );

      expect(estimator.estimatedWordsSinceMatch(4000), closeTo(10, 0.001));
    });

    test('learns pace from short confirmed matching intervals', () {
      final estimator = TeleprompterReadingRateEstimator();

      estimator.observeConfirmedPosition(wordIndex: 0, elapsedMs: 1000);
      expect(estimator.hasLearnedRate, isFalse);
      estimator.observeConfirmedPosition(wordIndex: 2, elapsedMs: 2000);

      expect(estimator.hasLearnedRate, isTrue);
      expect(estimator.wordsPerMinute, closeTo(120, 0.001));
      expect(estimator.estimatedWordsSinceMatch(3000), closeTo(6, 0.001));
    });

    test('does not learn from a large recovery jump', () {
      final estimator = TeleprompterReadingRateEstimator();

      estimator.observeConfirmedPosition(wordIndex: 2, elapsedMs: 1000);
      estimator.observeConfirmedPosition(wordIndex: 28, elapsedMs: 7500);

      expect(estimator.hasLearnedRate, isFalse);
      expect(estimator.wordsPerMinute, 130);
    });

    test('bounds implausible instantaneous rates', () {
      final estimator = TeleprompterReadingRateEstimator();

      estimator.observeConfirmedPosition(wordIndex: 0, elapsedMs: 0);
      estimator.observeConfirmedPosition(wordIndex: 5, elapsedMs: 300);

      expect(estimator.wordsPerMinute, 210);
    });

    test('reset clears learned pace for a fresh recognition session', () {
      final estimator = TeleprompterReadingRateEstimator();

      estimator.observeConfirmedPosition(wordIndex: 0, elapsedMs: 1000);
      estimator.observeConfirmedPosition(wordIndex: 2, elapsedMs: 2000);
      expect(estimator.hasLearnedRate, isTrue);

      estimator.reset();

      expect(estimator.hasLearnedRate, isFalse);
      expect(estimator.wordsPerMinute, 130);
    });
  });
}
