import 'package:open_auto_teleprompter/teleprompter/teleprompter_velocity_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TeleprompterVelocityController', () {
    test('remains inactive until started and waits for first match', () {
      final controller = TeleprompterVelocityController();

      expect(
        controller.update(elapsedMs: 0, baseWordsPerMinute: 120).wordsPerSecond,
        0,
      );
      expect(controller.state, TeleprompterVelocityState.inactive);

      controller.start();
      final waiting = controller.update(
        elapsedMs: 100,
        baseWordsPerMinute: 120,
      );

      expect(waiting.state, TeleprompterVelocityState.waitingForAnchor);
      expect(waiting.wordsPerSecond, 0);
      expect(waiting.confirmedWordIndex, isNull);

      controller.observeConfirmedWord(wordIndex: 8, elapsedMs: 100);
      final following = controller.update(
        elapsedMs: 1100,
        baseWordsPerMinute: 120,
        displayErrorPixels: 0,
        normalPixelsPerWord: 1,
      );

      expect(following.state, TeleprompterVelocityState.following);
      expect(following.targetWordsPerSecond, closeTo(2, 0.0001));
      expect(following.wordsPerSecond, closeTo(2, 0.0001));
      expect(following.confirmedWordIndex, 8);
    });

    test('continues at base pace when a confirmed match becomes stale', () {
      final controller = TeleprompterVelocityController()..start();
      controller.observeConfirmedWord(wordIndex: 10, elapsedMs: 0);
      controller.update(elapsedMs: 0, baseWordsPerMinute: 120);

      final fresh = controller.update(
        elapsedMs: 1000,
        baseWordsPerMinute: 120,
        displayErrorPixels: 5,
        normalPixelsPerWord: 1,
      );
      expect(fresh.targetWordsPerSecond, greaterThan(2));

      final stale = controller.update(
        elapsedMs: 2000,
        baseWordsPerMinute: 120,
        displayErrorPixels: -20,
        normalPixelsPerWord: 1,
      );
      expect(stale.state, TeleprompterVelocityState.recognitionStale);
      expect(stale.appliedErrorWords, 0);
      expect(stale.targetWordsPerSecond, closeTo(2, 0.0001));
      expect(stale.wordsPerSecond, closeTo(2, 0.0001));
    });

    test('applies a deadband and bounds correction speed', () {
      final controller = TeleprompterVelocityController()..start();
      controller.observeConfirmedWord(wordIndex: 4, elapsedMs: 0);
      controller.update(elapsedMs: 0, baseWordsPerMinute: 120);

      final deadband = controller.update(
        elapsedMs: 100,
        baseWordsPerMinute: 120,
        displayErrorPixels: 0.5,
        normalPixelsPerWord: 1,
      );
      expect(deadband.targetWordsPerSecond, 2);
      expect(deadband.appliedErrorWords, 0);

      final ahead = controller.update(
        elapsedMs: 200,
        baseWordsPerMinute: 120,
        displayErrorPixels: 100,
        normalPixelsPerWord: 1,
      );
      expect(ahead.targetWordsPerSecond, closeTo(4.4, 0.0001));

      final behind = controller.update(
        elapsedMs: 300,
        baseWordsPerMinute: 120,
        displayErrorPixels: -100,
        normalPixelsPerWord: 1,
      );
      expect(behind.targetWordsPerSecond, closeTo(0.8, 0.0001));
      expect(
        (behind.wordsPerSecond - ahead.wordsPerSecond).abs(),
        lessThanOrEqualTo(0.500001),
      );
    });

    test('VAD silence starts braking immediately, even during grace', () {
      final controller = TeleprompterVelocityController()..start();
      controller.observeConfirmedWord(wordIndex: 2, elapsedMs: 0);
      controller.update(elapsedMs: 0, baseWordsPerMinute: 120);
      controller.update(elapsedMs: 1000, baseWordsPerMinute: 120);
      controller.observeSpeechActivity(speechDetected: false, elapsedMs: 1000);

      final braking = controller.update(
        elapsedMs: 1050,
        baseWordsPerMinute: 120,
        displayErrorPixels: -10,
        normalPixelsPerWord: 1,
      );

      expect(braking.state, TeleprompterVelocityState.pauseGrace);
      expect(braking.targetWordsPerSecond, 0);
      expect(braking.wordsPerSecond, lessThan(2));
      expect(braking.appliedErrorWords, 0);

      final stopped = controller.update(
        elapsedMs: 1150,
        baseWordsPerMinute: 120,
      );
      expect(stopped.wordsPerSecond, 0);
    });

    test('sustained silence stays stopped and requires speech to resume', () {
      final controller = TeleprompterVelocityController()..start();
      controller.observeConfirmedWord(wordIndex: 3, elapsedMs: 0);
      controller.update(elapsedMs: 0, baseWordsPerMinute: 120);
      controller.update(elapsedMs: 1000, baseWordsPerMinute: 120);

      controller.observeSpeechActivity(speechDetected: false, elapsedMs: 1000);
      final slowing = controller.update(
        elapsedMs: 2100,
        baseWordsPerMinute: 120,
      );
      expect(slowing.state, TeleprompterVelocityState.sustainedSilence);
      expect(slowing.targetWordsPerSecond, 0);

      final stopped = controller.update(
        elapsedMs: 3100,
        baseWordsPerMinute: 120,
      );
      expect(stopped.wordsPerSecond, 0);

      controller.observeSpeechActivity(speechDetected: true, elapsedMs: 3100);
      final briefSound = controller.update(
        elapsedMs: 3200,
        baseWordsPerMinute: 120,
      );
      expect(briefSound.state, TeleprompterVelocityState.sustainedSilence);
      expect(briefSound.wordsPerSecond, 0);

      final resumed = controller.update(
        elapsedMs: 3300,
        baseWordsPerMinute: 120,
      );
      expect(resumed.state, TeleprompterVelocityState.recognitionStale);
      expect(resumed.targetWordsPerSecond, closeTo(2, 0.0001));
      expect(resumed.wordsPerSecond, greaterThan(0));
    });

    test(
      'recovering recognition limits speed rather than jumping position',
      () {
        final controller = TeleprompterVelocityController()..start();
        controller.observeConfirmedWord(wordIndex: 5, elapsedMs: 0);
        controller.update(elapsedMs: 0, baseWordsPerMinute: 120);
        controller.update(elapsedMs: 2000, baseWordsPerMinute: 120);
        controller.observeConfirmedWord(wordIndex: 35, elapsedMs: 2100);

        final recovery = controller.update(
          elapsedMs: 2200,
          baseWordsPerMinute: 120,
          displayErrorPixels: 30,
          normalPixelsPerWord: 1,
        );
        expect(recovery.state, TeleprompterVelocityState.recovering);
        expect(recovery.confirmedWordIndex, 35);
        expect(recovery.targetWordsPerSecond, closeTo(4.4, 0.0001));
        // The previous tick was 200 ms earlier: 2.0 + (5.0 * 0.2) = 3.0.
        expect(recovery.wordsPerSecond, closeTo(3.0, 0.0001));
        expect(recovery.appliedErrorWords, greaterThan(0));
      },
    );

    test(
      'speech returns after a short quiet interval without re-anchoring',
      () {
        final controller = TeleprompterVelocityController()..start();
        controller.observeConfirmedWord(wordIndex: 7, elapsedMs: 0);
        controller.update(elapsedMs: 0, baseWordsPerMinute: 120);
        controller.update(elapsedMs: 1000, baseWordsPerMinute: 120);

        controller.observeSpeechActivity(
          speechDetected: false,
          elapsedMs: 1000,
        );
        final quiet = controller.update(
          elapsedMs: 1150,
          baseWordsPerMinute: 120,
        );
        expect(quiet.state, TeleprompterVelocityState.pauseGrace);
        expect(quiet.wordsPerSecond, 0);

        controller.observeSpeechActivity(speechDetected: true, elapsedMs: 1150);
        final speaking = controller.update(
          elapsedMs: 1350,
          baseWordsPerMinute: 120,
        );
        expect(speaking.state, TeleprompterVelocityState.following);
        expect(speaking.wordsPerSecond, greaterThan(0));
        expect(controller.confirmedWordIndex, 7);
      },
    );

    test('ignores duplicate and regressive matcher positions', () {
      final controller = TeleprompterVelocityController()..start();
      controller.observeConfirmedWord(wordIndex: 12, elapsedMs: 0);
      controller.observeConfirmedWord(wordIndex: 12, elapsedMs: 800);
      controller.observeConfirmedWord(wordIndex: 9, elapsedMs: 900);

      final output = controller.update(
        elapsedMs: 1600,
        baseWordsPerMinute: 120,
      );
      expect(output.confirmedWordIndex, 12);
      expect(output.matchAgeMs, 1600);
      expect(output.state, TeleprompterVelocityState.recognitionStale);
    });

    test('start and stop reset policy around transport repositioning', () {
      final controller = TeleprompterVelocityController()..start();
      controller.observeConfirmedWord(wordIndex: 40, elapsedMs: 0);
      controller.update(elapsedMs: 0, baseWordsPerMinute: 120);
      controller.update(elapsedMs: 1000, baseWordsPerMinute: 120);
      expect(controller.wordsPerSecond, greaterThan(0));

      controller.stop();
      expect(controller.state, TeleprompterVelocityState.inactive);
      expect(controller.wordsPerSecond, 0);

      controller.start();
      final waiting = controller.update(elapsedMs: 0, baseWordsPerMinute: 120);
      expect(waiting.confirmedWordIndex, isNull);
      expect(waiting.wordsPerSecond, 0);

      controller.observeConfirmedWord(wordIndex: 5, elapsedMs: 100);
      final newAnchor = controller.update(
        elapsedMs: 200,
        baseWordsPerMinute: 120,
      );
      expect(newAnchor.confirmedWordIndex, 5);
      expect(newAnchor.state, TeleprompterVelocityState.following);
    });

    test('rejects invalid timing, pace and display measurements', () {
      final controller = TeleprompterVelocityController()..start();
      expect(
        () => controller.update(elapsedMs: 0, baseWordsPerMinute: 0),
        throwsArgumentError,
      );
      expect(
        () => controller.update(
          elapsedMs: 0,
          baseWordsPerMinute: 120,
          displayErrorPixels: double.nan,
          normalPixelsPerWord: 1,
        ),
        throwsArgumentError,
      );
      controller.update(elapsedMs: 100, baseWordsPerMinute: 120);
      expect(
        () => controller.update(elapsedMs: 99, baseWordsPerMinute: 120),
        throwsArgumentError,
      );
    });

    test('physical centre error is scaled by normal pixel spacing', () {
      final controller = TeleprompterVelocityController()..start();
      controller.observeConfirmedWord(wordIndex: 9, elapsedMs: 0);
      controller.update(elapsedMs: 0, baseWordsPerMinute: 120);

      final low = controller.update(
        elapsedMs: 100,
        baseWordsPerMinute: 120,
        displayErrorPixels: -40,
        normalPixelsPerWord: 20,
      );
      expect(low.targetWordsPerSecond, lessThan(2));

      final high = controller.update(
        elapsedMs: 200,
        baseWordsPerMinute: 120,
        displayErrorPixels: 40,
        normalPixelsPerWord: 20,
      );
      expect(high.targetWordsPerSecond, greaterThan(2));

      final centred = controller.update(
        elapsedMs: 300,
        baseWordsPerMinute: 120,
        displayErrorPixels: 5,
        normalPixelsPerWord: 20,
      );
      expect(centred.targetWordsPerSecond, closeTo(2, 0.0001));

      expect(
        () => controller.update(
          elapsedMs: 400,
          baseWordsPerMinute: 120,
          displayErrorPixels: 1,
          normalPixelsPerWord: 0,
        ),
        throwsArgumentError,
      );
    });

    test(
      'bounded feedback contains lag over a long faster-than-base reading',
      () {
        final controller = TeleprompterVelocityController()..start();
        controller.observeConfirmedWord(wordIndex: 0, elapsedMs: 0);
        controller.update(elapsedMs: 0, baseWordsPerMinute: 120);

        // Simulate a presenter reading at 150 WPM while the estimated base
        // remains at 120 WPM. ASR confirms the latest completed word every
        // 300 ms. Visual scroll integrates only the controller's velocity.
        var visualWords = 0.0;
        var totalRecentLag = 0.0;
        var recentSamples = 0;
        for (var elapsedMs = 100; elapsedMs <= 120000; elapsedMs += 100) {
          if (elapsedMs % 300 == 0) {
            controller.observeConfirmedWord(
              wordIndex: (elapsedMs * 2.5 / 1000).floor(),
              elapsedMs: elapsedMs,
            );
          }
          final confirmed = controller.confirmedWordIndex!;
          final output = controller.update(
            elapsedMs: elapsedMs,
            baseWordsPerMinute: 120,
            displayErrorPixels: (confirmed - visualWords) * 24,
            normalPixelsPerWord: 24,
          );
          expect(output.targetWordsPerSecond, inInclusiveRange(0.8, 4.4));
          visualWords += output.wordsPerSecond * 0.1;
          if (elapsedMs >= 90000) {
            totalRecentLag += (confirmed - visualWords).abs();
            recentSamples++;
          }
        }

        // The controller must neither fall progressively behind nor teleport
        // to the confirmed position. Substantial lag should be corrected by
        // bounded velocity alone, even when the pace estimate is 20% low.
        expect(totalRecentLag / recentSamples, lessThan(2.0));
        expect(visualWords, greaterThan(295));
      },
    );

    test('a learned pace changes speed without changing confirmed index', () {
      final controller = TeleprompterVelocityController()..start();
      controller.observeConfirmedWord(wordIndex: 1, elapsedMs: 0);
      controller.update(elapsedMs: 0, baseWordsPerMinute: 120);
      controller.update(elapsedMs: 1000, baseWordsPerMinute: 120);

      final learned = controller.update(
        elapsedMs: 1200,
        baseWordsPerMinute: 150,
      );
      expect(learned.targetWordsPerSecond, 2.5);
      expect(learned.confirmedWordIndex, 1);
      expect(learned.wordsPerSecond, greaterThan(2));
    });
  });
}
