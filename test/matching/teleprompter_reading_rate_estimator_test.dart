import 'package:open_auto_teleprompter/matching/teleprompter_reading_rate_estimator.dart';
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

      expect(estimator.hasLearnedRate, isFalse);
      expect(estimator.wordsPerMinute, 150);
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

    test('first measurement replaces custom default instead of blending', () {
      final estimator = TeleprompterReadingRateEstimator(
        defaultWordsPerMinute: 150,
      );

      estimator.observeConfirmedPosition(wordIndex: 0, elapsedMs: 0);
      expect(estimator.wordsPerMinute, 150);
      expect(estimator.hasLearnedRate, isFalse);

      estimator.observeConfirmedPosition(wordIndex: 2, elapsedMs: 1000);
      expect(estimator.wordsPerMinute, closeTo(120, 0.001));
      expect(estimator.hasLearnedRate, isTrue);

      estimator.reset();
      expect(estimator.wordsPerMinute, 150);
      expect(estimator.hasLearnedRate, isFalse);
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

    test('smooths subsequent valid observations without changing the rate contract', () {
      final estimator = TeleprompterReadingRateEstimator();

      estimator.observeConfirmedPosition(wordIndex: 0, elapsedMs: 0);
      estimator.observeConfirmedPosition(wordIndex: 2, elapsedMs: 1000);
      estimator.observeConfirmedPosition(wordIndex: 5, elapsedMs: 2000);

      // First interval: 120 WPM. Second: 180 WPM.
      // Existing weighted average: 80% previous, 20% new.
      expect(estimator.wordsPerMinute, closeTo(132, 0.001));
    });

    test('reset removes the previous observation as well as learned pace', () {
      final estimator = TeleprompterReadingRateEstimator();

      estimator.observeConfirmedPosition(wordIndex: 4, elapsedMs: 1000);
      estimator.reset();
      estimator.observeConfirmedPosition(wordIndex: 5, elapsedMs: 2000);

      // The first observation after reset must not form an interval with
      // the final observation from the previous session.
      expect(estimator.hasLearnedRate, isFalse);
      expect(estimator.wordsPerMinute, 130);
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
