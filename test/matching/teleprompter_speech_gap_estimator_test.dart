import 'package:open_auto_teleprompter/matching/teleprompter_speech_gap_estimator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TeleprompterSpeechGapEstimator', () {
    late TeleprompterSpeechGapEstimator estimator;

    setUp(() {
      estimator = TeleprompterSpeechGapEstimator();
      estimator.reset(confirmedWordIndex: 43);
    });

    void activity(int ms, {required bool speaking, required int run}) {
      estimator.observeActivity(
        sustainedSpeechMilliseconds: ms,
        speechDetected: speaking,
        speechRunId: run,
      );
    }

    TeleprompterSpeechGapEstimate estimate({int count = 100}) =>
        estimator.estimate(wordsPerMinute: 120, wordCount: count);

    test('never authorizes before a matching gap is observed', () {
      activity(3000, speaking: true, run: 1);
      final result = estimate();
      expect(result.proposalAuthorized, isFalse);
      expect(result.reason, 'no_gap');
      expect(result.estimatedWordIndex, 43);
    });

    test('pre-gap speech does not contribute to fallback', () {
      activity(6000, speaking: true, run: 1);
      estimator.beginGap();
      expect(estimate().speechDuringGapMs, 0);
      activity(6400, speaking: true, run: 1);
      expect(estimate().reason, 'insufficient_gap_speech');
      activity(7500, speaking: true, run: 1);
      expect(estimate().proposalAuthorized, isTrue);
      expect(estimate().estimatedWordIndex, 46);
    });

    test('silence suspends proposal and preserves confirmed position', () {
      activity(0, speaking: true, run: 1);
      estimator.beginGap();
      activity(2000, speaking: true, run: 1);
      expect(estimate().estimatedWordIndex, 47);
      expect(estimator.highestAuthorizedWordIndex, 47);

      activity(2000, speaking: false, run: 1);
      final paused = estimate();
      expect(paused.proposalAuthorized, isFalse);
      expect(paused.reason, 'not_speaking');
      expect(paused.estimatedWordIndex, 43);
      expect(estimator.highestAuthorizedWordIndex, 47);
    });

    test('new VAD run resets active prediction even if pause was missed', () {
      activity(0, speaking: true, run: 1);
      estimator.beginGap();
      activity(2500, speaking: true, run: 1);
      expect(estimate().proposalAuthorized, isTrue);

      activity(2700, speaking: true, run: 2);
      expect(estimate().reason, 'insufficient_gap_speech');
      expect(estimate().estimatedWordIndex, 43);
      activity(4000, speaking: true, run: 2);
      expect(estimate().proposalAuthorized, isTrue);
    });

    test('noise runs below the sustained threshold never authorize', () {
      activity(0, speaking: false, run: 0);
      estimator.beginGap();
      activity(0, speaking: true, run: 1);
      activity(0, speaking: false, run: 1);
      activity(0, speaking: true, run: 2);
      expect(estimate().reason, 'insufficient_gap_speech');
      expect(estimator.highestAuthorizedWordIndex, isNull);
    });

    test('confirmed recovery cancels gap and clears speculative history', () {
      activity(0, speaking: true, run: 1);
      estimator.beginGap();
      activity(3000, speaking: true, run: 1);
      expect(estimate().proposalAuthorized, isTrue);
      estimator.confirm(wordIndex: 52);
      expect(estimator.gapActive, isFalse);
      expect(estimator.highestAuthorizedWordIndex, isNull);
      expect(estimate().estimatedWordIndex, 52);
    });

    test('caps proposed distance and respects document bounds', () {
      activity(0, speaking: true, run: 1);
      estimator.beginGap();
      activity(30000, speaking: true, run: 1);
      expect(estimate().estimatedWordIndex, 55);
      estimator.confirm(wordIndex: 98);
      estimator.beginGap();
      activity(40000, speaking: true, run: 1);
      expect(estimate().estimatedWordIndex, 99);
      expect(estimate(count: 0).proposalAuthorized, isFalse);
    });

    test('reset removes stale speech run and proposal state', () {
      activity(0, speaking: true, run: 1);
      estimator.beginGap();
      activity(2000, speaking: true, run: 1);
      estimator.reset(confirmedWordIndex: 12);
      expect(estimate().reason, 'no_gap');
      expect(estimate().estimatedWordIndex, 12);
      expect(estimator.highestAuthorizedWordIndex, isNull);
    });
  });
}
